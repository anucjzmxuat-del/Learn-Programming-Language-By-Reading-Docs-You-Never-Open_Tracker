;; hello-world-plateau-detector
;; Identifies when projects stop at 'scaffold' and retire gracefully

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-project-not-found (err u101))
(define-constant err-project-exists (err u102))
(define-constant err-invalid-stage (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-name (err u105))

;; Project stages
(define-constant stage-initialized u0)
(define-constant stage-hello-world u1)
(define-constant stage-basic-features u2)
(define-constant stage-advanced-features u3)
(define-constant stage-production u4)
(define-constant stage-retired u5)

;; Data variables
(define-data-var total-projects uint u0)
(define-data-var plateaued-projects uint u0)
(define-data-var retired-projects uint u0)

;; Data maps
(define-map projects
  { project-id: uint }
  {
    name: (string-ascii 50),
    owner: principal,
    current-stage: uint,
    created-at: uint,
    last-update: uint,
    days-in-current-stage: uint,
    total-updates: uint,
    is-plateaued: bool,
    is-retired: bool
  }
)

(define-map project-names
  { name: (string-ascii 50) }
  { project-id: uint }
)

(define-map user-projects
  { owner: principal, index: uint }
  { project-id: uint }
)

(define-map user-project-count
  { owner: principal }
  { count: uint }
)

(define-map plateau-history
  { project-id: uint, entry: uint }
  {
    stage: uint,
    days-stuck: uint,
    timestamp: uint
  }
)

;; Private functions
(define-private (is-valid-stage (stage uint))
  (and (>= stage stage-initialized) (<= stage stage-retired))
)

(define-private (calculate-days-elapsed (start-block uint) (end-block uint))
  ;; Assuming ~144 blocks per day on Stacks
  (/ (- end-block start-block) u144)
)

(define-private (check-for-plateau (project-id uint) (current-stage uint) (days-in-stage uint))
  (begin
    ;; Project is considered plateaued if stuck in hello-world or scaffold stage for > 30 days
    (if (and 
          (or (is-eq current-stage stage-initialized) (is-eq current-stage stage-hello-world))
          (> days-in-stage u30))
      (begin
        (var-set plateaued-projects (+ (var-get plateaued-projects) u1))
        true)
      false)
  )
)

;; Public functions

;; Register a new project
(define-public (register-project (name (string-ascii 50)))
  (let
    (
      (project-id (+ (var-get total-projects) u1))
      (user-count (default-to u0 (get count (map-get? user-project-count { owner: tx-sender }))))
    )
    ;; Validations
    (asserts! (> (len name) u0) err-invalid-name)
    (asserts! (is-none (map-get? project-names { name: name })) err-project-exists)
    
    ;; Create project
    (map-set projects
      { project-id: project-id }
      {
        name: name,
        owner: tx-sender,
        current-stage: stage-initialized,
        created-at: stacks-block-height,
        last-update: stacks-block-height,
        days-in-current-stage: u0,
        total-updates: u0,
        is-plateaued: false,
        is-retired: false
      }
    )
    
    ;; Update mappings
    (map-set project-names { name: name } { project-id: project-id })
    (map-set user-projects { owner: tx-sender, index: user-count } { project-id: project-id })
    (map-set user-project-count { owner: tx-sender } { count: (+ user-count u1) })
    
    ;; Update counter
    (var-set total-projects project-id)
    
    (ok project-id)
  )
)

;; Update project stage
(define-public (update-project-stage (project-id uint) (new-stage uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
      (days-elapsed (calculate-days-elapsed (get last-update project) stacks-block-height))
    )
    ;; Validations
    (asserts! (is-eq tx-sender (get owner project)) err-unauthorized)
    (asserts! (is-valid-stage new-stage) err-invalid-stage)
    (asserts! (not (get is-retired project)) err-project-not-found)
    
    ;; Check for plateau before updating
    (let
      (
        (is-plateaued (check-for-plateau project-id (get current-stage project) (get days-in-current-stage project)))
      )
      ;; Update project
      (map-set projects
        { project-id: project-id }
        (merge project {
          current-stage: new-stage,
          last-update: stacks-block-height,
          days-in-current-stage: u0,
          total-updates: (+ (get total-updates project) u1),
          is-plateaued: is-plateaued
        })
      )
      
      (ok true)
    )
  )
)

;; Record plateau in history
(define-public (record-plateau (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
      (days-in-stage (calculate-days-elapsed (get last-update project) stacks-block-height))
    )
    (asserts! (is-eq tx-sender (get owner project)) err-unauthorized)
    
    (map-set plateau-history
      { project-id: project-id, entry: (get total-updates project) }
      {
        stage: (get current-stage project),
        days-stuck: days-in-stage,
        timestamp: stacks-block-height
      }
    )
    
    (ok true)
  )
)

;; Retire project gracefully
(define-public (retire-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-project-not-found))
    )
    (asserts! (is-eq tx-sender (get owner project)) err-unauthorized)
    (asserts! (not (get is-retired project)) err-project-not-found)
    
    (map-set projects
      { project-id: project-id }
      (merge project {
        current-stage: stage-retired,
        is-retired: true,
        last-update: stacks-block-height
      })
    )
    
    (var-set retired-projects (+ (var-get retired-projects) u1))
    
    (ok true)
  )
)

;; Read-only functions

(define-read-only (get-project (project-id uint))
  (ok (map-get? projects { project-id: project-id }))
)

(define-read-only (get-project-by-name (name (string-ascii 50)))
  (match (map-get? project-names { name: name })
    project-data (ok (map-get? projects { project-id: (get project-id project-data) }))
    (ok none)
  )
)

(define-read-only (get-user-project-count (owner principal))
  (ok (default-to u0 (get count (map-get? user-project-count { owner: owner }))))
)

(define-read-only (get-user-project (owner principal) (index uint))
  (match (map-get? user-projects { owner: owner, index: index })
    project-ref (ok (map-get? projects { project-id: (get project-id project-ref) }))
    (ok none)
  )
)

(define-read-only (get-plateau-entry (project-id uint) (entry uint))
  (ok (map-get? plateau-history { project-id: project-id, entry: entry }))
)

(define-read-only (get-total-projects)
  (ok (var-get total-projects))
)

(define-read-only (get-plateaued-count)
  (ok (var-get plateaued-projects))
)

(define-read-only (get-retired-count)
  (ok (var-get retired-projects))
)

(define-read-only (get-statistics)
  (ok {
    total: (var-get total-projects),
    plateaued: (var-get plateaued-projects),
    retired: (var-get retired-projects),
    active: (- (var-get total-projects) (var-get retired-projects))
  })
)

;; title: hello-world-plateau-detector
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;


# Learn-Programming-Language-By-Reading-Docs-You-Never-Open Tracker

## Overview

A satirical yet functional blockchain-based tracking system that measures developer confidence versus actual progress. This project humorously tracks the phenomenon of developers bookmarking tutorials and documentation they never actually read, while simultaneously measuring perceived expertise gained from simply having syntax highlighting enabled.

## Description

Measures confidence gained per tutorial bookmarked but not clicked. The system provides two core tracking mechanisms through smart contracts deployed on the Stacks blockchain using Clarity.

## Smart Contracts

### 1. hello-world-plateau-detector

**Purpose:** Identifies when projects stop at 'scaffold' and retire gracefully.

This contract tracks the lifecycle of development projects, specifically monitoring when a project reaches the "hello world" phase and never progresses beyond initial scaffolding. It maintains state about project milestones and can detect plateau patterns.

**Key Features:**
- Track project initialization timestamps
- Monitor progression stages
- Detect stagnation at scaffold level
- Graceful retirement detection
- Historical plateau analytics

### 2. syntax-highlighter-dunning-kruger-gauge

**Purpose:** Correlates colorized code with perceived expertise.

A unique contract that humorously measures the relationship between having syntax highlighting enabled and a developer's self-assessed skill level. Based on the Dunning-Kruger effect, this contract tracks confidence metrics.

**Key Features:**
- Measure confidence levels
- Track syntax highlighting usage
- Calculate expertise perception scores
- Generate Dunning-Kruger curve data
- Compare actual vs. perceived skill metrics

## Technology Stack

- **Blockchain:** Stacks
- **Smart Contract Language:** Clarity
- **Development Tool:** Clarinet
- **Version Control:** Git/GitHub

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/anucjzmxuat-del/Learn-Programming-Language-By-Reading-Docs-You-Never-Open_Tracker.git

# Navigate to project directory
cd Learn-Programming-Language-By-Reading-Docs-You-Never-Open_Tracker

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Start local development environment
clarinet integrate
```

## Project Structure

```
.
├── contracts/
│   ├── hello-world-plateau-detector.clar
│   └── syntax-highlighter-dunning-kruger-gauge.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Contract Interactions

### hello-world-plateau-detector

```clarity
;; Initialize a new project
(contract-call? .hello-world-plateau-detector register-project "my-project")

;; Check project status
(contract-call? .hello-world-plateau-detector get-project-status "my-project")
```

### syntax-highlighter-dunning-kruger-gauge

```clarity
;; Record confidence level
(contract-call? .syntax-highlighter-dunning-kruger-gauge record-confidence u75)

;; Check expertise gauge
(contract-call? .syntax-highlighter-dunning-kruger-gauge get-expertise-score tx-sender)
```

## Testing

The project includes comprehensive test coverage for both contracts:

```bash
npm test
```

## Deployment

### Testnet Deployment

```bash
clarinet deployments generate --testnet
clarinet deployments apply -p testnet
```

### Mainnet Deployment

```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p mainnet
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests and clarinet check
5. Submit a pull request

## Humor & Satire

This project is built with humor at its core, poking fun at common developer habits:

- 📚 Hoarding documentation bookmarks
- 🎨 Believing syntax highlighting makes you a better coder
- 🚀 Starting projects that never leave "hello world"
- 📈 Overestimating skills after reading tutorials

While satirical, the contracts are fully functional and demonstrate real Clarity smart contract patterns.

## License

MIT

## Acknowledgments

Inspired by every developer who has ever:
- Bookmarked a tutorial "for later"
- Thought they understood everything after scaffolding
- Believed prettier code = better code
- Experienced the Dunning-Kruger effect

## Contact

GitHub: [@anucjzmxuat-del](https://github.com/anucjzmxuat-del)

---

*"I don't always read documentation, but when I don't, I still gain confidence."*

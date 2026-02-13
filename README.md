# LinkedIn Learning Path Delusion Tracker

A blockchain-based reality check system for online learning accountability, built on the Stacks blockchain using Clarity smart contracts.

## Overview

The LinkedIn Learning Path Delusion Tracker is a decentralized application that bridges the gap between aspirational learning and actual skill development. It provides transparent metrics to track the relationship between course completion certificates and real-world implementation ability.

## Problem Statement

Online learning platforms have created an environment where users can:
- Save countless learning paths with minimal follow-through
- Watch content on accelerated playback without retention
- Post completion certificates without demonstrable skills
- Fall into autoplay traps that prioritize quantity over quality

This project creates an immutable record of learning patterns to promote accountability and self-awareness.

## Features

### Certificate Screenshot to Skill Ratio Contract
Tracks and compares:
- Certificate uploads and completion posts
- Actual project implementations from course material
- Skill validation through peer reviews
- Time elapsed between completion and application

### Autoplay Next Video Trap Counter Contract
Monitors and records:
- Consecutive video watching sessions
- Playback speed preferences
- Content retention markers
- Time spent vs. knowledge retained metrics

## Smart Contracts

### 1. `certificate-screenshot-to-skill-ratio.clar`
This contract manages the relationship between certifications and actual skill demonstrations:
- Register course completions with metadata
- Submit project implementations as proof of skill
- Calculate skill-to-certificate ratios
- Enable peer validation and reviews

### 2. `autoplay-next-video-trap-counter.clar`
This contract tracks learning behavior patterns:
- Record video watching sessions with duration and speed
- Monitor consecutive autoplay engagement
- Track retention through periodic checkpoints
- Generate awareness reports for users

## Architecture

The system consists of two independent smart contracts that operate without cross-contract calls:
- Each contract maintains its own state and data structures
- Users interact directly with each contract based on their needs
- Data integrity is maintained through Clarity's type system and validation logic

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet built-in test framework

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js (for running tests)
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/hauwasuleiman6424-sketch/LinkedIn-Learning-Path-Delusion-Tracker.git

# Navigate to project directory
cd LinkedIn-Learning-Path-Delusion-Tracker

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Running Tests

```bash
clarinet test
```

### Deployment

```bash
# Deploy to devnet
clarinet deploy --devnet

# Deploy to testnet
clarinet deploy --testnet
```

## Usage Examples

### Recording a Certificate
Users can register their course completion by calling the certificate contract with:
- Course identifier
- Completion date
- Certificate hash (IPFS or similar)
- Self-assessed confidence level

### Submitting Proof of Skill
After completing a project using course knowledge:
- Submit project details and repository link
- Link to the original certificate
- Describe the application of learned concepts

### Tracking Video Consumption
When engaging with online learning content:
- Start a learning session with content metadata
- System tracks duration and engagement patterns
- End session and calculate retention metrics

## Data Privacy

- All on-chain data is public by design
- Users control what information they submit
- Personal identifiers are optional
- Focus is on self-accountability, not public shaming

## Roadmap

- [ ] Phase 1: Core contract deployment
- [ ] Phase 2: Web interface for easier interaction
- [ ] Phase 3: Integration with popular learning platforms
- [ ] Phase 4: Gamification and community features
- [ ] Phase 5: Analytics dashboard for personal insights

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is open source and available under the MIT License.

## Disclaimer

This project is intended as a tool for self-reflection and accountability. It is not meant to shame or discourage online learning, but rather to promote more mindful and effective learning practices.

## Contact

- GitHub: [@hauwasuleiman6424-sketch](https://github.com/hauwasuleiman6424-sketch)
- Project Link: [https://github.com/hauwasuleiman6424-sketch/LinkedIn-Learning-Path-Delusion-Tracker](https://github.com/hauwasuleiman6424-sketch/LinkedIn-Learning-Path-Delusion-Tracker)

---

Built with ❤️ for conscious learners everywhere

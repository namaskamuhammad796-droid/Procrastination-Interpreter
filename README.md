# Procrastination-Interpreter

**Translates avoidance into actionable blockers**

## Overview

The Procrastination-Interpreter is a smart contract system built on the Stacks blockchain using Clarity. It helps users identify the root causes of task avoidance and provides targeted solutions to overcome procrastination. The system classifies avoidance behaviors into three distinct categories and generates specific antidotes for each.

## Problem Statement

Procrastination isn't just about laziness—it's often a symptom of deeper issues:
- **Ambiguous tasks**: Unclear requirements or undefined success criteria
- **Aversive tasks**: Unpleasant work that triggers emotional resistance
- **Overwhelming tasks**: Projects that feel too large or complex to start

## Solution

This system provides a two-phase approach:

### 1. Avoidance Diagnosis
The `avoidance-diagnoser` contract analyzes task characteristics and classifies avoidance patterns into one of three categories:
- **Ambiguous**: Tasks lacking clarity or direction
- **Aversive**: Tasks triggering emotional resistance
- **Overwhelming**: Tasks perceived as too large

### 2. Antidote Generation
The `antidote-generator` contract creates targeted interventions:
- **Clarify**: Break down ambiguous tasks into concrete steps
- **Shrink**: Reduce overwhelming tasks into manageable chunks
- **Swap Cue**: Replace negative associations with positive triggers for aversive tasks

## Architecture

The system consists of two independent smart contracts:

### avoidance-diagnoser
- Accepts task submissions with metadata (description, estimated difficulty, emotional resistance)
- Classifies avoidance type based on input parameters
- Maintains a registry of diagnosed tasks
- Provides query functions for task analysis

### antidote-generator
- Receives classified tasks from user input
- Generates specific, actionable antidotes based on classification
- Stores antidote strategies with implementation guidance
- Tracks effectiveness metrics

## Key Features

- **Blockchain-based accountability**: Immutable record of tasks and solutions
- **Pattern recognition**: Identifies recurring avoidance behaviors
- **Personalized interventions**: Tailored antidotes for each avoidance type
- **Progress tracking**: Monitor task completion and strategy effectiveness
- **Privacy-focused**: Users maintain control of their data

## Use Cases

1. **Personal Productivity**: Individuals tracking and overcoming their procrastination patterns
2. **Team Management**: Project managers identifying team blockers
3. **Coaching Tools**: Productivity coaches providing evidence-based interventions
4. **Research**: Behavioral scientists studying procrastination patterns

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet test suite with Vitest

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)

### Installation

```bash
git clone https://github.com/namaskamuhammad796-droid/Procrastination-Interpreter.git
cd Procrastination-Interpreter
clarinet check
```

### Running Tests

```bash
npm install
npm test
```

### Deployment

```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Contract Functions

### avoidance-diagnoser
- `submit-task`: Submit a new task for diagnosis
- `get-task-classification`: Retrieve classification for a task
- `get-user-tasks`: Get all tasks for a specific user
- `update-task-status`: Mark tasks as completed or in-progress

### antidote-generator
- `generate-antidote`: Create a personalized antidote for classified task
- `get-antidote`: Retrieve antidote details
- `mark-antidote-effective`: Record antidote success
- `get-effectiveness-stats`: View strategy success rates

## Data Privacy

All task data is associated with Stacks addresses. Users maintain sovereignty over their information and can choose to share insights publicly or keep them private.

## Future Enhancements

- Integration with calendar and task management tools
- Machine learning-based pattern detection
- Gamification and reward mechanisms
- Community sharing of successful strategies
- Cross-chain compatibility

## Contributing

Contributions are welcome! Please open issues or submit pull requests for:
- Bug fixes
- Feature enhancements
- Documentation improvements
- Test coverage expansion

## License

MIT License - See LICENSE file for details

## Contact

For questions or support, please open an issue on GitHub.

---

**Built with Clarity on Stacks**

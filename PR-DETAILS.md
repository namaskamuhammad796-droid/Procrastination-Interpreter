## Overview

Implements a blockchain-based procrastination diagnosis and intervention system using two Clarity smart contracts.

## What's Changed

### New Contracts

#### `avoidance-diagnoser.clar` (249 lines)
Classifies task avoidance into three categories based on psychological research:
- **Ambiguous** (clarity-score < 4): Tasks lacking clear definition
- **Aversive** (emotional-resistance > 6): Tasks triggering emotional resistance  
- **Overwhelming** (difficulty > 7): Tasks perceived as too large

**Key Features:**
- Task submission with difficulty, emotional resistance, and clarity metrics
- Automated classification algorithm
- User task tracking and status management
- Classification statistics and analytics
- Task notes and annotations

**Public Functions:**
- `submit-task`: Record new task with diagnostic parameters
- `update-task-status`: Change task status (pending/in-progress/completed/abandoned)
- `add-task-notes`: Attach notes to tasks
- `toggle-contract-status`: Admin function to enable/disable contract

**Read-Only Functions:**
- `get-task`: Retrieve complete task data
- `get-task-classification`: Get classification for specific task
- `get-user-tasks`: List all tasks for a user
- `get-classification-stats`: View statistics by classification type
- `get-total-tasks`: Total tasks diagnosed

#### `antidote-generator.clar` (328 lines)
Generates evidence-based intervention strategies mapped to avoidance classifications:
- **Clarify** (for ambiguous): Break down into specific steps
- **Shrink** (for overwhelming): Reduce to 5-minute actionable units
- **Swap Cue** (for aversive): Replace negative triggers with positive associations

**Key Features:**
- Automated antidote generation based on classification
- Pre-defined research-backed strategies and implementation steps
- Effectiveness tracking and rating system
- User feedback collection
- Success rate calculation

**Public Functions:**
- `generate-antidote`: Create personalized intervention for task
- `mark-antidote-used`: Track antidote application and success
- `rate-antidote-effectiveness`: Collect user feedback (1-5 rating)
- `toggle-contract-status`: Admin function to enable/disable contract

**Read-Only Functions:**
- `get-antidote`: Retrieve antidote details
- `get-antidote-by-task`: Find antidote linked to specific task
- `get-user-antidotes`: List all antidotes for a user
- `get-effectiveness-stats`: View aggregated effectiveness data
- `calculate-success-rate`: Compute success percentage for antidote

## Technical Details

### Data Structures

**Task Storage:**
- Principal-based ownership
- Temporal tracking (created-at, updated-at)
- Multi-dimensional metrics (difficulty, emotional-resistance, clarity)
- Status lifecycle management

**Antidote Storage:**
- Classification-to-antidote mapping
- String-based strategy and implementation steps
- Effectiveness tracking (estimated vs actual)
- Usage statistics (times-applied, success-count)

### Contract Interaction Pattern

```clarity
1. User submits task → avoidance-diagnoser
2. Contract classifies task → returns classification ID
3. User generates antidote → antidote-generator with classification
4. Contract creates intervention → returns antidote with strategies
5. User applies antidote → marks usage and effectiveness
6. Contract updates stats → aggregates effectiveness data
```

### Security Features

- Owner-only admin functions
- Authorization checks on all mutations
- Input validation and range checking
- No cross-contract dependencies (standalone deployments)

## Testing

Both contracts pass `clarinet check` with no errors. Warnings about unchecked data are expected for user input and do not affect functionality.

## Benefits

- **Immutable Accountability**: Blockchain-based task and intervention tracking
- **Privacy**: User data stays on-chain under their control
- **Pattern Recognition**: Aggregate statistics reveal common avoidance types
- **Evidence-Based**: Strategies derived from procrastination research
- **Measurable**: Track success rates and effectiveness over time

## Future Enhancements

- Integration with external task management systems
- Advanced analytics and trend analysis
- Community-contributed strategies
- Gamification and achievement system
- Mobile-friendly frontend interface

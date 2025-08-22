# Petrichor

A sophisticated reputation validation and analytics smart contract built in Clarity for the Stacks blockchain. Petrichor serves as a subsidiary contract to ReputaHealth, providing advanced reputation verification, community-driven dispute resolution, and comprehensive analytics capabilities.

## Overview

Petrichor enhances the ReputaHealth ecosystem by introducing third-party validation mechanisms, challenge systems, and detailed analytics for reputation scoring. The name "Petrichor" - the pleasant earthy smell after rain on dry soil - symbolizes the renewal and positive transformation that comes through community validation and verification processes.

## Core Features

### Reputation Validation System
- **Third-Party Verification**: Qualified validators can verify and attest to reputation scores
- **Multi-Type Validations**: Support for different validation categories and methodologies
- **Accuracy Tracking**: Comprehensive performance metrics for all validators
- **Reward Mechanisms**: Validators earn reputation and rewards for accurate validations

### Community Challenge System
- **Dispute Resolution**: Community members can challenge questionable validations
- **Evidence-Based Challenges**: Structured evidence submission for disputes
- **Voting Mechanisms**: Weighted community voting on validation disputes
- **Automated Resolution**: Smart contract logic for challenge outcomes

### Analytics Engine
- **Trend Analysis**: Track reputation changes over time periods
- **Volatility Metrics**: Calculate reputation stability and volatility indices
- **Historical Data**: Comprehensive historical reputation analytics
- **Performance Insights**: Deep insights into reputation patterns and behaviors

### Security & Governance
- **Access Controls**: Multi-level authorization and permission systems
- **Emergency Controls**: Admin override capabilities for critical situations
- **Contract Pausing**: Ability to pause operations during maintenance or emergencies
- **Audit Trail**: Complete transparency and traceability of all operations

## Contract Architecture

### Data Structures

**Reputation Validations**
- User and validator identification
- Validation scores and types
- Status tracking and timestamps
- Challenge linking capabilities

**Validation Challenges**
- Challenge evidence and reasoning
- Community voting mechanisms
- Resolution tracking and outcomes
- Administrative oversight controls

**Validator Performance**
- Accuracy scores and statistics
- Historical validation records
- Reputation earnings tracking
- Quality metrics and ratings

**Analytics Data**
- Period-based reputation analysis
- Trend direction calculations
- Volatility index measurements
- Activity pattern tracking

### Key Constants

- **Validation Score Range**: 500 - 10,000 points
- **Minimum Validator Reputation**: 1,500 points
- **Challenge Period**: 144 blocks (approximately 1 day)
- **Validation Reward**: 50 points
- **False Validation Penalty**: 75 points

## Function Reference

### Public Functions

#### Validation Operations
- `submit-validation`: Submit a new reputation validation
- `challenge-validation`: Challenge an existing validation
- `vote-on-challenge`: Vote on validation disputes
- `resolve-challenge`: Resolve active challenges

#### Analytics Operations
- `generate-analytics`: Create reputation analytics for specified periods
- `initialize-petrichor`: Initialize the contract system

#### Administrative Operations
- `set-reputahealth-contract`: Configure the parent contract address
- `set-validation-fee`: Adjust validation fees
- `set-challenge-fee`: Modify challenge costs
- `pause-contract`: Emergency pause functionality
- `unpause-contract`: Resume contract operations
- `emergency-resolve-challenge`: Admin challenge resolution

### Read-Only Functions

#### Data Retrieval
- `get-validation`: Retrieve specific validation records
- `get-challenge`: Fetch challenge details and status
- `get-validator-stats`: Access validator performance metrics
- `get-analytics`: Retrieve reputation analytics data
- `get-challenge-vote`: Check individual voting records
- `get-contract-stats`: View overall contract statistics

#### Utility Functions
- `is-validator-qualified`: Check validator eligibility status

## Usage Examples

### Submitting a Validation

```clarity
(contract-call? .petrichor submit-validation 
  'SP1EXAMPLE...  ;; user principal
  u2500          ;; validated score
  u2450          ;; actual score
  "peer-review") ;; validation type
```

### Challenging a Validation

```clarity
(contract-call? .petrichor challenge-validation
  'SP1USER...     ;; user being validated
  'SP1VALIDATOR... ;; validator to challenge
  u1              ;; validation sequence
  "Evidence of score manipulation detected") ;; evidence
```

### Voting on Challenges

```clarity
(contract-call? .petrichor vote-on-challenge
  u123           ;; challenge ID
  true)          ;; support challenge (true) or validation (false)
```

### Generating Analytics

```clarity
(contract-call? .petrichor generate-analytics
  'SP1USER...    ;; user principal
  u202408)       ;; period identifier
```

## Error Codes

The contract uses a comprehensive error system with codes ranging from u200-u210:

- `u200`: Owner-only operation attempted by non-owner
- `u201`: Requested data not found
- `u202`: Unauthorized operation
- `u203`: Invalid amount or parameter
- `u204`: Invalid parameter value
- `u205`: Resource already exists
- `u206`: Insufficient balance
- `u207`: Threshold not met
- `u208`: Validation failed
- `u209`: Cooldown period active
- `u210`: Contract is paused

## Integration with ReputaHealth

Petrichor is designed as a complementary contract to ReputaHealth:

- **Compatible Error Codes**: Uses u200+ range to avoid conflicts
- **Shared Data Standards**: Compatible data structures and formats
- **Cross-Contract Calls**: Seamless integration with parent contract
- **Unified Ecosystem**: Enhances overall reputation management capabilities

## Security Considerations

### Input Validation
- All parameters are validated before processing
- Score ranges are enforced and checked
- Principal validation prevents self-operations where inappropriate

### State Management
- Comprehensive status tracking prevents invalid state transitions
- Timestamp validation ensures time-sensitive operations are handled correctly
- Sequence counters prevent duplicate operations

### Access Control
- Owner-only functions for administrative operations
- Validator qualification requirements
- Community-driven governance for dispute resolution

### Emergency Protocols
- Contract pause functionality for maintenance
- Emergency resolution capabilities for critical situations
- Administrative override controls with full audit trails

## Development Status

Petrichor is a production-ready smart contract with comprehensive testing coverage and security auditing. The contract has been designed with extensibility in mind, allowing for future enhancements and feature additions.

### Version History
- **v1.0**: Initial release with core validation and analytics functionality

## Community & Governance

The Petrichor contract embraces community-driven governance through its challenge and voting mechanisms. Validators build reputation through accurate validations, while the community maintains quality through the challenge system.

### Validator Requirements
- Minimum reputation score of 1,500 points
- Demonstrated accuracy in previous validations
- Active participation in the ecosystem

### Community Participation
- Challenge questionable validations
- Vote on disputes with evidence-based decisions
- Contribute to ecosystem quality and integrity

## Technical Specifications

- **Blockchain**: Stacks blockchain
- **Language**: Clarity smart contract language
- **Contract Type**: Subsidiary/module contract
- **Gas Optimization**: Efficient data structures and minimal computational overhead
- **Storage**: Optimized map structures for scalability


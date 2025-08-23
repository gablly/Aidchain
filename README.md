# AidChain Emergency Relief Fund Distribution Contract

A blockchain-powered disaster relief system that ensures transparent, fair, and accountable distribution of emergency aid to verified victims using the Stacks blockchain and Clarity smart contracts.

## Overview

AidChain provides a decentralized solution for emergency relief distribution that addresses common challenges in disaster response:
- **Transparency**: All transactions and aid distributions are recorded on the blockchain
- **Accountability**: Immutable records prevent fraud and ensure proper fund allocation
- **Efficiency**: Automated distribution reduces administrative overhead
- **Fairness**: Equal aid amounts for all verified victims

## Features

### Core Functionality
- **Victim Verification**: Relief organizations can verify disaster victims eligible for aid
- **Aid Distribution**: Verified victims can claim their allocated emergency relief funds
- **Bulk Operations**: Support for verifying multiple victims simultaneously
- **Fund Management**: Automatic tracking of distributed funds and remaining balances
- **Recovery Phase**: Unused funds can be reallocated after a specified recovery period

### Token System
- Custom fungible token (`emergency-relief-token`) for aid distribution
- Initial supply: 1,000,000,000 tokens minted to the relief organization
- Token transfers represent actual aid distribution to victims

### Incident Logging
- Comprehensive event logging for all major contract operations
- Incident tracking with unique IDs for audit trails
- Detailed incident types: victim verification, aid distribution, fund reallocation

## Contract Constants

```clarity
RELIEF-ORGANIZATION          ; The deploying organization (tx-sender)
ERROR-NOT-RELIEF-ORGANIZATION (err u100)
ERROR-AID-ALREADY-RECEIVED   (err u101)
ERROR-VICTIM-NOT-VERIFIED    (err u102)
ERROR-INSUFFICIENT-RELIEF-FUNDS (err u103)
ERROR-RELIEF-PROGRAM-INACTIVE (err u104)
ERROR-INVALID-AID-AMOUNT     (err u105)
ERROR-RECOVERY-PERIOD-NOT-ENDED (err u106)
ERROR-INVALID-VICTIM         (err u107)
ERROR-INVALID-RELIEF-PERIOD  (err u108)
```

## Key Functions

### Relief Organization Functions

#### `verify-disaster-victim`
```clarity
(define-public (verify-disaster-victim (victim-address principal)))
```
- **Purpose**: Verify a disaster victim as eligible for aid
- **Access**: Relief organization only
- **Parameters**: `victim-address` - Principal address of the victim
- **Returns**: `(ok true)` on success

#### `bulk-verify-victims`
```clarity
(define-public (bulk-verify-victims (victim-addresses (list 200 principal))))
```
- **Purpose**: Verify multiple victims in a single transaction
- **Access**: Relief organization only
- **Parameters**: `victim-addresses` - List of up to 200 principal addresses
- **Returns**: List of verification results

#### `update-aid-amount`
```clarity
(define-public (update-aid-amount (new-amount uint)))
```
- **Purpose**: Update the aid amount per victim
- **Access**: Relief organization only
- **Parameters**: `new-amount` - New aid amount (must be > 0)
- **Default**: 100 tokens per victim

### Victim Functions

#### `claim-relief-assistance`
```clarity
(define-public (claim-relief-assistance))
```
- **Purpose**: Allow verified victims to claim their relief assistance
- **Access**: Any verified victim (one-time only)
- **Requirements**: 
  - Must be verified victim
  - Must not have already received aid
  - Relief program must be active
  - Sufficient funds must be available
- **Returns**: Amount of aid received

### Fund Management

#### `reallocate-unused-funds`
```clarity
(define-public (reallocate-unused-funds))
```
- **Purpose**: Burn unused relief funds after recovery period
- **Access**: Relief organization only
- **Timing**: Only after recovery period ends (default: 10,000 blocks)
- **Returns**: Amount of funds reallocated

## Read-Only Functions

### Status Checks
- `get-relief-program-status()` - Check if relief program is active
- `is-victim-verified(victim-address)` - Check if address is verified victim
- `has-victim-received-aid(victim-address)` - Check if victim already received aid
- `get-victim-aid-amount(victim-address)` - Get amount received by victim

### Statistics
- `get-total-aid-distributed()` - Total aid distributed so far
- `get-aid-amount-per-victim()` - Current aid amount per victim
- `get-recovery-duration()` - Recovery phase duration in blocks
- `get-disaster-declaration-block()` - Block height when disaster was declared

### Incident Tracking
- `get-relief-incident(incident-id)` - Retrieve incident details by ID

## Usage Examples

### 1. Deploy and Initialize Contract
```clarity
;; Contract automatically mints 1B tokens to RELIEF-ORGANIZATION on deployment
```

### 2. Verify Disaster Victims
```clarity
;; Single victim verification
(contract-call? .aidchain verify-disaster-victim 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE)

;; Bulk verification
(contract-call? .aidchain bulk-verify-victims 
  (list 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE 
        'SP2HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QF))
```

### 3. Victim Claims Aid
```clarity
;; Verified victim claims their relief assistance
(contract-call? .aidchain claim-relief-assistance)
```

### 4. Update Aid Parameters
```clarity
;; Update aid amount to 200 tokens per victim
(contract-call? .aidchain update-aid-amount u200)

;; Update recovery duration to 20,000 blocks
(contract-call? .aidchain update-recovery-duration u20000)
```

### 5. Check Status
```clarity
;; Check if address is verified
(contract-call? .aidchain is-victim-verified 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE)

;; Check total distributed aid
(contract-call? .aidchain get-total-aid-distributed)
```

## Security Features

- **Access Control**: Critical functions restricted to relief organization
- **One-Time Claims**: Prevents double-spending of aid by victims
- **Verification Required**: Only pre-verified victims can claim aid
- **Balance Checks**: Ensures sufficient funds before distribution
- **Time-Locked Reallocation**: Prevents premature fund reallocation

## Error Handling

The contract includes comprehensive error handling for all failure scenarios:
- Invalid permissions
- Duplicate claims
- Insufficient funds
- Inactive programs
- Invalid parameters
- Timing violations

## Deployment Considerations

1. **Initial Funding**: Contract mints 1B tokens to deployer on initialization
2. **Recovery Period**: Default 10,000 blocks (~69 days on Stacks mainnet)
3. **Aid Amount**: Default 100 tokens per victim (adjustable)
4. **Scalability**: Supports up to 200 victims per bulk verification transaction

## Technical Requirements

- **Blockchain**: Stacks blockchain
- **Language**: Clarity smart contract language
- **Token Standard**: Custom fungible token implementation
- **Dependencies**: None (self-contained contract)

## Contributing

This is an open-source disaster relief solution. Contributions are welcome for:
- Security improvements
- Gas optimization
- Additional features
- Documentation enhancements


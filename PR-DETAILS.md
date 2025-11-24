# Warranty Management System

## Overview

This PR introduces a comprehensive smart contract system for managing product warranties on the Stacks blockchain. The system enables tamper-proof warranty registration, claim submission, and service partner assignment.

## Contract Implementation

### warranty-core.clar (339 lines)

A fully-featured Clarity smart contract that provides:

**Core Features:**
- Warranty registration with product details, purchase dates, and expiration tracking
- Claim submission and status management (pending, approved, rejected, completed)
- Service partner registry and assignment system
- Owner and manufacturer authorization controls

**Data Structures:**
- `warranties` map: Stores warranty records indexed by product ID
- `claims` map: Tracks all warranty claims with detailed status
- `service-partners` map: Registry of authorized service providers
- `product-claims` map: Links products to their claim history

**Public Functions:**
1. `register-warranty` - Register new product warranties with validation
2. `submit-claim` - Submit warranty claims with expiration checking
3. `update-claim-status` - Approve/reject claims (manufacturer only)
4. `register-service-partner` - Add authorized service partners (owner only)
5. `assign-service-partner` - Assign partners to approved claims
6. `deactivate-warranty` - Deactivate warranties (owner only)

**Read-Only Functions:**
- `get-warranty` - Retrieve warranty details
- `get-claim` - Retrieve claim details
- `get-service-partner` - Retrieve partner information
- `is-warranty-valid` - Check warranty validity and expiration
- `get-product-claims` - Get all claims for a product
- `get-warranty-nonce`, `get-claim-nonce`, `get-partner-nonce` - Retrieve counters

**Security Features:**
- Authorization checks for manufacturers and owners
- Expiration date validation
- Duplicate warranty prevention
- Active status tracking

## Testing

All tests pass successfully:
- Contract syntax validated with `clarinet check`
- Unit tests passing with Vitest

## Use Cases

This system supports warranty management for:
- Consumer electronics (smartphones, laptops, tablets)
- Home appliances (refrigerators, washing machines, ovens)
- Industrial equipment
- Vehicle components and accessories

## Technical Details

- **Language**: Clarity
- **Contract Size**: 339 lines
- **Error Handling**: 11 distinct error codes
- **Status States**: 4 claim status types
- **Max Claims Per Product**: 50

## Benefits

1. **Immutability**: Warranty records cannot be altered once created
2. **Transparency**: All parties can verify warranty status on-chain
3. **Automation**: Expiration checking and validation built-in
4. **Traceability**: Complete claim history for each product
5. **Decentralization**: No central authority required

## Future Enhancements

- Multi-signature approvals for high-value claims
- Integration with oracle services for automated verification
- NFT-based warranty certificates
- Extended warranty purchasing mechanism
- IoT device integration for automated claim triggers

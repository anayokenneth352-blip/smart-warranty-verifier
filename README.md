# Smart Warranty Verifier

A tamper-proof warranty registration and claim system for electronics and appliances built on the Stacks blockchain using Clarity smart contracts.

## Overview

The Smart Warranty Verifier system provides a decentralized solution for managing product warranties, enabling manufacturers, consumers, and service partners to interact transparently and securely.

## Features

### Warranty Registration
- Register new product warranties with purchase date verification
- Store immutable warranty records on-chain
- Track warranty duration and expiration dates
- Support for various product categories

### Claim Management
- Submit warranty claims with validation
- Track claim status (pending, approved, rejected)
- Prevent duplicate claims for the same issue
- Automatic expiration checking

### Service Partner Assignment
- Register authorized service partners
- Assign partners to approved claims
- Track service partner performance
- Manage partner credentials

### Query Functions
- Check warranty validity
- View claim history
- Verify service partner authorization
- Get warranty details by product ID

## Smart Contracts

### warranty-core
The core contract that handles all warranty operations including registration, claim processing, and service partner management.

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest

## Getting Started

### Prerequisites
- Clarinet installed
- Node.js and npm

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd smart-warranty-verifier

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Contract Architecture

The warranty system uses a single comprehensive contract that manages:

1. **Warranty Data Storage**: Maps storing warranty information indexed by product ID
2. **Claim Records**: Tracking all warranty claims with their status
3. **Service Partners**: Registry of authorized service providers
4. **Ownership Validation**: Ensuring only authorized parties can perform actions

## Use Cases

- **Consumer Electronics**: Register warranties for smartphones, laptops, tablets
- **Home Appliances**: Track warranties for refrigerators, washing machines, ovens
- **Industrial Equipment**: Manage warranties for commercial machinery
- **Vehicle Components**: Monitor warranties for auto parts and accessories

## Security Features

- Immutable warranty records
- Owner-only claim submission
- Service partner verification
- Expiration date enforcement
- Duplicate claim prevention

## Future Enhancements

- Multi-signature approvals
- NFT-based warranty certificates
- Integration with IoT devices
- Automated claim processing with oracles
- Extended warranty purchasing

## License

MIT License

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

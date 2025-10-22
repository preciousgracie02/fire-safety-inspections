# Fire Safety Inspections System

A blockchain-based fire safety inspection system built on the Stacks blockchain using Clarity smart contracts. This system enables fire departments to manage building inspections, code compliance tracking, and certification issuance in a transparent and immutable manner.

## Overview

The Fire Safety Inspections System provides a decentralized solution for managing fire safety inspections and compliance throughout a jurisdiction. By leveraging blockchain technology, this system ensures transparency, immutability, and real-time compliance tracking for both fire departments and building owners.

## Real-World Application

Fire departments conduct safety inspections for code compliance - this system schedules inspections and tracks certification status. Building owners can verify their compliance status at any time, while fire departments maintain an immutable record of all inspection activities and violations.

## Features

- **Building Registration**: Register buildings with owner and property information
- **Inspection Scheduling**: Schedule and manage fire safety inspections
- **Code Compliance Tracking**: Track compliance with fire safety codes and regulations
- **Violation Management**: Record and track fire code violations
- **Certification Issuance**: Issue and manage fire safety certificates
- **Immutable Records**: Blockchain-based audit trail for all inspection activities
- **Real-time Status**: Query current compliance status and inspection history
- **Authorization Controls**: Role-based access for fire inspectors and administrators

## Smart Contracts

### fire-inspector

The main contract managing fire safety inspection operations:

- Building registration and property tracking
- Inspection scheduling and management
- Compliance status updates and tracking
- Violation recording and resolution
- Certificate issuance and renewal
- Query functions for inspection information

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest

## Project Structure

```
fire-safety-inspections/
├── contracts/
│   └── fire-inspector.clar
├── tests/
│   └── fire-inspector.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js 16+ for running tests
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository:
```bash
git clone https://github.com/preciousgracie02/fire-safety-inspections.git
cd fire-safety-inspections
```

2. Install dependencies:
```bash
npm install
```

### Development

Check contract syntax:
```bash
clarinet check
```

Run tests:
```bash
npm test
```

Open Clarinet console:
```bash
clarinet console
```

## Usage

### Registering a Building

```clarity
(contract-call? .fire-inspector register-building
    u"BLD12345"
    owner-principal
    u"123 Main St"
    u"commercial"
)
```

### Scheduling an Inspection

```clarity
(contract-call? .fire-inspector schedule-inspection
    u"BLD12345"
    u1234567890
    u"Annual fire safety inspection"
)
```

### Recording a Violation

```clarity
(contract-call? .fire-inspector record-violation
    u"INS12345"
    u"Fire extinguisher expired"
    u"critical"
)
```

### Issuing a Certificate

```clarity
(contract-call? .fire-inspector issue-certificate
    u"BLD12345"
    u365
)
```

## Contract Functions

### Public Functions

- `register-building`: Register a new building in the system
- `schedule-inspection`: Schedule fire safety inspection
- `conduct-inspection`: Record inspection results
- `record-violation`: Document fire code violations
- `resolve-violation`: Mark violations as resolved
- `issue-certificate`: Issue fire safety certificate
- `authorize-inspector`: Grant inspector permissions
- `revoke-inspector`: Remove inspector permissions

### Read-Only Functions

- `get-building-info`: Retrieve building information
- `get-inspection-details`: Get inspection information
- `get-compliance-status`: Check current compliance status
- `get-violation-info`: Get violation details
- `is-inspector-authorized`: Check inspector authorization
- `get-certificate-status`: Get certificate information

## Security Considerations

- Only authorized inspectors can conduct inspections
- Contract owner controls inspector authorization
- Certificate issuance requires passed inspection
- All state changes are recorded on-chain
- Input validation prevents malformed data

## Testing

Run the test suite:
```bash
clarinet test
```

Run specific test file:
```bash
npm test fire-inspector.test.ts
```

## Deployment

### Testnet Deployment

```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

## License

MIT License - see LICENSE file for details

## Support

For issues and questions:
- Open an issue on GitHub
- Contact: preciousgracie02@gmail.com

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.


## Overview

This smart contract platform provides a decentralized solution for managing procurement processes in NGOs. It ensures transparency, accountability, and fair competition among suppliers through on-chain verification and automated bidding mechanisms.

## Core Features

### Supplier Management
- Register suppliers with comprehensive profiles and credentials
- Track supplier reputation scores based on past performance
- Maintain verification status and compliance records
- Store supplier capabilities and service categories

### Procurement Request System
- NGO administrators create detailed procurement requests
- Define specifications, quantities, and budget constraints
- Set bidding periods with clear start and end times
- Categorize requests by type and urgency

### Transparent Bidding Process
- Suppliers submit competitive bids for active requests
- All bids are recorded immutably on-chain
- Support for bid revisions within the bidding window
- Automatic tracking of bid submission timestamps

### Selection and Award
- Evaluate bids based on price, reputation, and compliance
- Award contracts to winning suppliers
- Record decision rationale on-chain
- Maintain audit trail of selection process

### Performance Tracking
- Monitor contract fulfillment status
- Record delivery milestones and completion
- Update supplier reputation based on performance
- Generate historical performance reports

## Data Structures

### Suppliers
- Unique supplier ID
- Contact and business information
- Verification status
- Reputation score
- Service categories
- Registration timestamp

### Procurement Requests
- Request ID and description
- Budget allocation
- Specifications and requirements
- Bidding timeline
- Request status
- NGO issuer information

### Bids
- Bid ID and associated request
- Supplier information
- Quoted price and timeline
- Technical proposal details
- Submission timestamp
- Bid status

### Contracts
- Contract ID
- Awarded supplier
- Procurement request reference
- Terms and conditions
- Performance metrics
- Completion status

## Access Control

- **NGO Administrators**: Create procurement requests, evaluate bids, award contracts
- **Suppliers**: Register profiles, submit bids, fulfill contracts
- **Contract Owner**: System configuration and emergency controls

## Security Features

- Principal-based authentication
- Role-based permissions
- Input validation for all operations
- State consistency checks
- Protected administrative functions

## Usage

### For NGO Organizations
1. Deploy contract and set administrator principals
2. Create procurement requests with detailed specifications
3. Review submitted bids during evaluation period
4. Select winning supplier and award contract
5. Monitor performance and update contract status

### For Suppliers
1. Register supplier profile with credentials
2. Browse active procurement opportunities
3. Submit competitive bids with technical proposals
4. Fulfill awarded contracts
5. Build reputation through successful deliveries

## Smart Contract Functions

### Public Functions
- `register-supplier`: Register as a verified supplier
- `create-procurement-request`: Post new procurement opportunity
- `submit-bid`: Submit competitive bid for request
- `award-contract`: Select winner and create contract
- `update-contract-status`: Track fulfillment progress
- `rate-supplier-performance`: Update reputation after completion

### Read-Only Functions
- `get-supplier-details`: Retrieve supplier information
- `get-procurement-request`: View request details
- `get-bid-details`: Access bid information
- `get-contract-details`: Review contract terms
- `get-supplier-reputation`: Check supplier score
- `list-active-requests`: View open procurement opportunities

## Technical Specifications

- **Language**: Clarity
- **Blockchain**: Stacks
- **Token**: STX for bid deposits and payments
- **Storage**: On-chain data maps

## Benefits

- **Transparency**: All transactions visible on blockchain
- **Accountability**: Immutable audit trail
- **Fair Competition**: Equal access to opportunities
- **Reduced Corruption**: Automated selection criteria
- **Efficiency**: Streamlined procurement workflow
- **Trust**: Cryptographic verification of all actions

## Development

Built with Clarinet for local development and testing.

### Testing
```bash
clarinet check
clarinet test
```

### Deployment
```bash
clarinet deploy
```

## License

MIT

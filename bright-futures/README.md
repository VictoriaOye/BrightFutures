# Bright Futures

A decentralized community scholarship fund built on the Stacks blockchain using Clarity smart contracts.

## Overview

Bright Futures enables communities to collectively fund scholarships through a transparent, democratic process. Community members contribute funds, students submit applications, and contributors vote on which scholarships to approve based on their contribution weight.

## How It Works

### For Contributors
1. Contribute STX tokens to the scholarship pool
2. Receive voting power proportional to your contribution
3. Vote on scholarship applications
4. Track total contributions and fund balance

### For Scholarship Applicants
1. Submit an application with requested amount and description
2. Community members vote on your application
3. If approved with majority votes, receive scholarship funds directly

### For Fund Administrators
1. Monitor pending applications
2. Disburse approved scholarships to recipients
3. Ensure applications meet voting requirements

## Key Features

- **Transparent Fund Management**: All contributions and disbursements are recorded on-chain
- **Weighted Voting System**: Voting power is proportional to contribution amount
- **Democratic Decision Making**: Community decides which scholarships to fund
- **Vote Protection**: One vote per contributor per application
- **Status Tracking**: Applications progress from pending to approved
- **Secure Disbursement**: Only approved scholarships can be paid out

## Smart Contract Functions

### Public Functions

**contribute(amount: uint)**
- Add STX tokens to the scholarship fund
- Increases your voting power
- Increments total contributor count for first-time contributors

**submit-application(amount: uint, description: string-ascii)**
- Apply for a scholarship with requested amount
- Provide description of need or purpose
- Returns application ID for tracking

**vote-on-application(application-id: uint, vote-for: bool)**
- Vote to approve or reject a scholarship application
- Voting power based on your total contributions
- Can only vote once per application

**disburse-scholarship(application-id: uint)**
- Contract owner function to release approved funds
- Requires majority approval (votes-for >= votes-against)
- Transfers STX directly to applicant

### Read-Only Functions

**get-fund-balance()**
- Returns total STX available in the fund

**get-contributor-amount(contributor: principal)**
- Returns total contribution amount for a specific address

**get-application-details(application-id: uint)**
- Returns full details of a scholarship application

**get-total-contributors()**
- Returns count of unique contributors

**get-total-scholarships()**
- Returns number of scholarships awarded

**has-voted(application-id: uint, voter: principal)**
- Checks if an address has voted on a specific application

## Use Cases

- University or school community funds
- Non-profit scholarship programs
- Corporate social responsibility initiatives
- Decentralized autonomous organization (DAO) education funding
- Community-driven educational support

## Technical Details

- **Language**: Clarity
- **Blockchain**: Stacks
- **Token**: STX
- **Contract Size**: ~100 lines
- **Security Features**: Owner-only disbursement, vote protection, balance checks

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing

### Installation
```bash
git clone https://github.com/owolabenjade/bright-futures
cd bright-futures
clarinet check
```

### Testing
```bash
clarinet test
```

### Deployment
```bash
clarinet deploy
```

## Security Considerations

- Contract owner has exclusive rights to disburse funds
- All voting is transparent and immutable
- Scholarship amounts cannot exceed available fund balance
- Contributors cannot vote multiple times on same application
- Applications cannot be modified after submission

## Future Enhancements

- Time-limited voting periods
- Quorum requirements for valid votes
- Multi-signature disbursement approval
- Reputation system for applicants
- Recurring scholarship support
- Milestone-based fund releases

## License

MIT License

## Contributing

Contributions are welcome. Please open an issue or submit a pull request for any improvements or bug fixes.
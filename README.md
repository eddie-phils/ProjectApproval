# ProjectApproval

A transparent voting system for municipal construction and public works initiatives built on the Stacks blockchain using Clarity smart contracts.

## Description

ProjectApproval is a decentralized governance platform that enables transparent decision-making for municipal projects. The system allows authorized council members to propose construction and public works initiatives, while citizens and council members can vote on these proposals. All voting activity is recorded on-chain, ensuring complete transparency and immutability in the decision-making process.

## Features

- **Role-based Access Control**: Three distinct user roles (Admin, Council Member, Citizen) with different permissions
- **Project Proposal System**: Council members can propose new municipal projects with title, description, and budget
- **Transparent Voting**: Citizens and council members can vote on proposed projects
- **Deadline Management**: Each project has a configurable voting deadline
- **Vote Tracking**: Complete audit trail of all votes cast on each project
- **Project Lifecycle**: Projects progress through defined states (Proposed, Voting, Approved/Rejected, Completed)
- **Duplicate Vote Prevention**: Users cannot vote multiple times on the same project
- **Real-time Results**: Live vote tallies and project status updates

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (version 2)
- **Epoch**: 2.5
- **Contract Name**: ProjectApproval
- **Version**: 1.0.0

### Project Status Constants
- `STATUS-PROPOSED` (0): Initial state when project is created
- `STATUS-VOTING` (1): Active voting period
- `STATUS-APPROVED` (2): Project approved by majority vote
- `STATUS-REJECTED` (3): Project rejected by majority vote
- `STATUS-COMPLETED` (4): Approved project has been completed

### User Roles
- `ROLE-ADMIN` (0): Full administrative privileges
- `ROLE-COUNCIL-MEMBER` (1): Can propose projects and vote
- `ROLE-CITIZEN` (2): Can vote on projects

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-wallet-quickstart) for deployment
- Node.js and npm (for development tools)

### Setup
1. Clone the repository:
```bash
git clone <repository-url>
cd ProjectApproval
```

2. Navigate to the contract directory:
```bash
cd ProjectApproval_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### 1. Assign User Roles (Admin Only)
```clarity
;; Assign council member role
(contract-call? .ProjectApproval assign-role 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1)

;; Assign citizen role
(contract-call? .ProjectApproval assign-role 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG u2)
```

### 2. Propose a New Project
```clarity
;; Propose a new park construction project
(contract-call? .ProjectApproval propose-project
  "Central Park Renovation"
  "Complete renovation of Central Park including new playground equipment and walking paths"
  u1000000
  u144) ;; 144 blocks voting duration (approximately 24 hours)
```

### 3. Vote on a Project
```clarity
;; Vote in favor of project ID 1
(contract-call? .ProjectApproval vote-on-project u1 true)

;; Vote against project ID 1
(contract-call? .ProjectApproval vote-on-project u1 false)
```

### 4. Finalize Project Voting (Admin Only)
```clarity
;; Finalize voting for project ID 1 after deadline
(contract-call? .ProjectApproval finalize-project u1)
```

### 5. Mark Project as Completed (Admin Only)
```clarity
;; Mark approved project as completed
(contract-call? .ProjectApproval complete-project u1)
```

## Contract Functions Documentation

### Public Functions

#### `assign-role`
- **Purpose**: Assign roles to users (Admin only)
- **Parameters**: `user` (principal), `role` (uint)
- **Returns**: `(response bool uint)`
- **Access**: Admin only

#### `propose-project`
- **Purpose**: Create a new project proposal
- **Parameters**: `title` (string-ascii 100), `description` (string-ascii 500), `budget` (uint), `voting-duration` (uint)
- **Returns**: `(response uint uint)` - Returns project ID on success
- **Access**: Council members and above

#### `vote-on-project`
- **Purpose**: Cast a vote on an active project
- **Parameters**: `project-id` (uint), `vote-for` (bool)
- **Returns**: `(response bool uint)`
- **Access**: Citizens and above
- **Restrictions**: Cannot vote twice, must be within voting deadline

#### `finalize-project`
- **Purpose**: Close voting and determine project outcome
- **Parameters**: `project-id` (uint)
- **Returns**: `(response uint uint)` - Returns final status
- **Access**: Admin only
- **Restrictions**: Can only be called after voting deadline

#### `complete-project`
- **Purpose**: Mark an approved project as completed
- **Parameters**: `project-id` (uint)
- **Returns**: `(response bool uint)`
- **Access**: Admin only
- **Restrictions**: Project must be approved

### Read-Only Functions

#### `get-user-role`
- **Purpose**: Get the role of a specific user
- **Parameters**: `user` (principal)
- **Returns**: `uint` - Role constant or 999 if not assigned

#### `get-project`
- **Purpose**: Retrieve complete project details
- **Parameters**: `project-id` (uint)
- **Returns**: `(optional project-data)`

#### `get-vote`
- **Purpose**: Get vote details for a specific user and project
- **Parameters**: `project-id` (uint), `voter` (principal)
- **Returns**: `(optional vote-data)`

#### `has-voted`
- **Purpose**: Check if a user has voted on a project
- **Parameters**: `project-id` (uint), `voter` (principal)
- **Returns**: `bool`

#### `get-next-project-id`
- **Purpose**: Get the next available project ID
- **Returns**: `uint`

#### `get-voting-results`
- **Purpose**: Get vote tallies and status for a project
- **Parameters**: `project-id` (uint)
- **Returns**: `(optional voting-results)`

#### `is-voting-active`
- **Purpose**: Check if voting is currently active for a project
- **Parameters**: `project-id` (uint)
- **Returns**: `bool`

## Deployment Guide

### Testnet Deployment
1. Configure your Stacks CLI with testnet settings
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment
1. Update `settings/Mainnet.toml` with production settings
2. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

### Post-Deployment Setup
1. The contract deployer automatically becomes the admin
2. Assign roles to council members and register citizens
3. Configure any additional administrative settings

## Security Notes

### Access Control
- **Admin Role**: Has complete control over the system. Should be assigned to a trusted municipal authority or multi-sig wallet
- **Role Assignment**: Only admins can assign roles. Carefully vet all council members before granting privileges
- **Vote Integrity**: Each user can only vote once per project, preventing vote manipulation

### Best Practices
- **Voting Duration**: Set appropriate voting periods to allow adequate participation while maintaining efficiency
- **Budget Validation**: Consider implementing budget limits or approval thresholds for large projects
- **Multi-sig Admin**: For production use, consider using a multi-signature wallet for admin functions
- **Regular Audits**: Periodically review assigned roles and active projects

### Known Limitations
- **No Vote Delegation**: Users cannot delegate their voting power to others
- **Fixed Majority Rule**: Projects are approved by simple majority; no support for supermajority requirements
- **No Budget Enforcement**: The contract tracks budgets but doesn't enforce spending limits
- **Role Immutability**: User roles can be changed by admins at any time

## Error Codes

- `ERR-NOT-AUTHORIZED` (100): User lacks necessary permissions
- `ERR-PROJECT-NOT-FOUND` (101): Specified project does not exist
- `ERR-ALREADY-VOTED` (102): User has already voted on this project
- `ERR-VOTING-CLOSED` (103): Voting period has ended
- `ERR-INVALID-PROJECT-STATUS` (104): Operation not valid for current project status
- `ERR-UNAUTHORIZED-ROLE` (105): Invalid role assignment or insufficient privileges

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add appropriate tests
5. Submit a pull request

## License

This project is open source and available under the MIT License.
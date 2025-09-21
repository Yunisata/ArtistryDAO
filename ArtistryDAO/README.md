# ArtistryDAO

A decentralized creative project funding platform built on Stacks blockchain that enables milestone-based releases and patron consensus-driven funding decisions.

## Overview

ArtistryDAO revolutionizes creative project funding by implementing a decentralized autonomous organization (DAO) structure where:
- **Artists** submit creative projects with detailed concepts and milestone-based budgets
- **Patrons** contribute STX tokens and express appreciation or criticism
- **Gallery Curator** manages milestone releases and final funding decisions
- **Community consensus** (75% appreciation threshold) determines project sponsorship

## Key Features

### 🎨 Creative Project Submission
- Artists can submit projects with concept titles and artistic visions
- Milestone-based project planning (up to 8 milestones)
- Budget validation (up to 12,000 STX maximum)
- 15-day critique period for community review

### 💰 Patron Support System
- Minimum contribution: 0.025 STX
- Weight-based voting system proportional to contribution
- Binary feedback: appreciation or criticism
- Transparent funding decisions based on community consensus

### 🏛️ Gallery Curation
- Curator-managed milestone releases
- Artwork showcase submissions
- Sponsored project progression tracking
- Final masterpiece completion status

### 📊 Consensus Mechanism
- 75% appreciation threshold for project approval
- Weight-proportional patron voting
- Time-limited critique periods
- Transparent decision tracking

## Smart Contract Architecture

### Constants

| Constant | Value | Description |
|----------|-------|-------------|
| `MIN_PATRON_CONTRIBUTION` | 25,000 µSTX (0.025 STX) | Minimum contribution amount |
| `CRITIQUE_PERIOD` | 1,440 blocks (~15 days) | Time for community review |
| `PATRON_CONSENSUS` | 750/1000 (75%) | Required appreciation threshold |
| `MAX_PROJECT_BUDGET` | 1.2B µSTX (12,000 STX) | Maximum project budget |
| `MIN_CONCEPT_LENGTH` | 15 characters | Minimum concept title length |
| `MIN_VISION_LENGTH` | 40 characters | Minimum artistic vision length |

### Data Structures

#### CreativeProjects Map
Stores comprehensive project information including artist details, funding status, and community feedback tallies.

#### ArtisticMilestones Map
Tracks individual milestone progress, budgets, creative roadmaps, and artwork showcases.

#### PatronSupport Map
Records patron contributions, appreciation status, and pledged amounts per project.

## Usage Guide

### For Artists

#### 1. Submit a Creative Project
```clarity
(submit-creative-project 
    "Digital Art Collection"           ;; concept-title
    "A series exploring digital consciousness through AI-generated visuals" ;; artistic-vision
    u5000000000                        ;; 5,000 STX total sponsorship
    u4)                               ;; 4 milestones
```

#### 2. Design Project Milestones
```clarity
(design-artistic-milestone 
    u1                                ;; project-id
    u0                               ;; milestone-id (0-indexed)
    u1250000000                      ;; 1,250 STX milestone budget
    "Complete initial concept sketches and digital prototypes")
```

#### 3. Showcase Milestone Artwork
```clarity
(showcase-milestone-artwork 
    u1                               ;; project-id
    u0                              ;; milestone-id
    "https://ipfs.io/ipfs/QmArtworkHash") ;; artwork-showcase URL
```

### For Patrons

#### Support a Creative Project
```clarity
(express-patron-support 
    u1           ;; project-id
    true         ;; appreciate-art (true = support, false = criticism)
    u100000000)  ;; 100 STX contribution
```

### For Gallery Curator

#### Release Milestone Funding
```clarity
(release-milestone-sponsorship 
    u1  ;; project-id
    u0) ;; milestone-id
```

## Project Lifecycle

1. **Submission Phase**
   - Artist submits project with concept and budget
   - 15-day critique period begins
   - Project status: `CRITIQUE_OPEN`

2. **Community Review**
   - Patrons contribute and express appreciation/criticism
   - Weighted consensus calculated in real-time
   - Milestone planning by artist

3. **Funding Decision**
   - After critique period ends
   - Automatic evaluation based on 75% appreciation threshold
   - Status updates to `SPONSORED` or `DECLINED`

4. **Creation Phase** (if sponsored)
   - Artist showcases milestone artwork
   - Curator reviews and releases funding
   - Status progresses: `IN_CREATION` → `MASTERPIECE`

## Read-Only Functions

### Query Project Information
- `get-creative-project(project-id)` - Retrieve complete project data
- `get-artistic-milestone(project-id, milestone-id)` - Get milestone details
- `get-patron-support(project-id, patron)` - Check patron's support status

### Check Funding Status
- `get-sponsorship-decision(project-id)` - Get current funding decision
- `get-total-projects()` - Get total number of submitted projects
- `get-patron-pledges(patron)` - Get patron's total pledged amount

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 700 | `ERR_CURATOR_ONLY` | Action restricted to gallery curator |
| 701 | `ERR_INVALID_PROJECT` | Project ID doesn't exist |
| 702 | `ERR_DUPLICATE_PATRONAGE` | Patron already supported this project |
| 703 | `ERR_INSUFFICIENT_CONTRIBUTION` | Below minimum contribution amount |
| 704 | `ERR_CRITIQUE_PERIOD_ENDED` | Can't support after deadline |
| 705 | `ERR_INVALID_MILESTONE` | Invalid milestone ID or state |
| 706 | `ERR_PROJECT_NOT_SPONSORED` | Project not approved for funding |
| 707 | `ERR_INVALID_BUDGET_RANGE` | Budget outside valid range |
| 708 | `ERR_INVALID_MILESTONE_COUNT` | Too many milestones (max 8) |
| 709 | `ERR_INVALID_CONCEPT` | Concept title too short |
| 710 | `ERR_INVALID_VISION` | Artistic vision too short |

## Security Features

### Access Control
- **Artist-only functions**: milestone design, artwork showcase
- **Curator-only functions**: milestone funding release
- **Public functions**: project submission, patron support

### Validation
- Input sanitization for all text fields
- Budget range validation
- Duplicate prevention for patron support
- Time-based access control for critique periods

### Economic Safeguards
- Minimum contribution requirements
- Maximum project budget limits
- Consensus-based funding decisions
- Milestone-based fund releases

## Deployment

### Prerequisites
- Stacks blockchain testnet/mainnet access
- Clarity development environment
- Sufficient STX for contract deployment

### Contract Address
Deploy using your preferred Stacks deployment tool and update this section with the contract address.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write comprehensive tests
4. Submit a pull request with detailed description

## License

This project is open source. Please refer to the LICENSE file for details.

## Roadmap

### Phase 1: Core Platform ✅
- Basic project submission and funding
- Patron support system
- Milestone management

### Phase 2: Enhanced Features 🚧
- Reputation system for artists and patrons
- Advanced milestone tracking
- Integration with NFT marketplaces

### Phase 3: DAO Governance 📋
- Decentralized curator selection
- Parameter adjustment voting
- Treasury management

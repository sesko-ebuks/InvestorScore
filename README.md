# InvestorScore

A comprehensive investor reputation oracle built on the Stacks blockchain using Clarity smart contracts. This system measures portfolio performance, deal sourcing quality, and fund management history with compound scoring and benchmarking capabilities.

## Overview

InvestorScore provides a decentralized, transparent mechanism for tracking and evaluating investor reputation across multiple dimensions. The contract aggregates performance data from authorized oracles and calculates weighted composite scores that can be used for due diligence, partner evaluation, and investment decision-making.

## Features

### Multi-Dimensional Scoring System
- **Portfolio Performance Scoring**: Tracks returns performance, portfolio diversification quality, and risk-adjusted returns (Sharpe-like metrics)
- **Deal Sourcing Quality**: Evaluates sourcing quality, due diligence thoroughness, and deal success rates
- **Fund Management History**: Assesses fund performance, investor relations quality, and regulatory compliance track record

### Compound Score Calculation
- Weighted aggregation of all scoring components
- Configurable weights (default: Portfolio 40%, Deal Quality 35%, Management 25%)
- Automatic tier classification: Platinum (85%+), Gold (70%+), Silver (50%+), Bronze (<50%)
- Percentile ranking against global benchmarks

### Oracle-Based Architecture
- Multi-oracle support for decentralized data submission
- Owner-controlled oracle authorization
- Secure permission system for score submissions

### Deal Tracking
- Individual deal recording with investment amounts and outcomes
- Deal type categorization
- Per-investor deal history (up to 100 deals per investor)
- Exit tracking for portfolio completeness

### Benchmarking System
- Global benchmark for market-wide comparison
- Category-specific benchmarks with top quartile tracking
- Real-time comparison against benchmarks

## Technical Specifications

| Attribute | Value |
|-----------|-------|
| Blockchain | Stacks |
| Language | Clarity |
| Version | 1.0.0 |
| Score Range | 0-10000 (representing 0.00% - 100.00%) |
| Max Deals Per Investor | 100 |

### Default Scoring Weights
| Component | Weight |
|-----------|--------|
| Portfolio Performance | 40% (4000) |
| Deal Quality | 35% (3500) |
| Fund Management | 25% (2500) |

### Tier Thresholds
| Tier | Minimum Score |
|------|---------------|
| Platinum | 8500 (85.00%) |
| Gold | 7000 (70.00%) |
| Silver | 5000 (50.00%) |
| Bronze | Below 5000 |

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js (for running tests)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd InvestorScore
```

2. Install dependencies:
```bash
cd InvestorScore_contract
npm install
```

3. Verify the installation:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
# or
npm test
```

## Usage Examples

### Registering an Investor

```clarity
;; As contract owner or authorized oracle
(contract-call? .InvestorScore register-investor 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Submitting Portfolio Scores

```clarity
;; Submit portfolio performance scores (values in 0-10000 range)
(contract-call? .InvestorScore submit-portfolio-score
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u7500  ;; returns-score (75.00%)
    u8000  ;; diversification-score (80.00%)
    u7200) ;; risk-adjusted-score (72.00%)
```

### Submitting Deal Quality Scores

```clarity
;; Submit deal sourcing quality scores
(contract-call? .InvestorScore submit-deal-score
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u8500  ;; sourcing-quality
    u9000  ;; due-diligence-score
    u7800) ;; success-rate
```

### Submitting Management Scores

```clarity
;; Submit fund management history scores
(contract-call? .InvestorScore submit-management-score
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u8200  ;; fund-performance
    u8800  ;; investor-relations
    u9500  ;; compliance-score
    u15)   ;; years-experience
```

### Recording a Deal

```clarity
;; Record a new deal for an investor
(contract-call? .InvestorScore record-deal
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    u1000000000  ;; investment-amount (in microSTX)
    u8500        ;; outcome-score
    "series-a")  ;; deal-type
```

### Calculating Compound Score

```clarity
;; Trigger compound score calculation for an investor
(contract-call? .InvestorScore calculate-compound-score 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Reading Investor Data

```clarity
;; Get comprehensive investor report
(contract-call? .InvestorScore get-investor-report 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get compound score only
(contract-call? .InvestorScore get-compound-score 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Compare investor to benchmark
(contract-call? .InvestorScore compare-to-benchmark 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get portfolio health assessment
(contract-call? .InvestorScore get-portfolio-health 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Admin Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `add-oracle` | `oracle: principal` | Add an authorized oracle address |
| `remove-oracle` | `oracle: principal` | Remove an authorized oracle |
| `update-weights` | `new-portfolio-weight: uint, new-deal-weight: uint, new-management-weight: uint` | Update scoring weights (must sum to 10000) |
| `update-global-benchmark` | `new-benchmark: uint` | Set the global benchmark score |
| `update-category-benchmark` | `category: string-ascii, avg-score: uint, top-quartile: uint` | Update category-specific benchmarks |

### Investor Management Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `register-investor` | `investor: principal` | Register a new investor with default scores |
| `deactivate-investor` | `investor: principal` | Deactivate an investor profile |
| `reactivate-investor` | `investor: principal` | Reactivate a previously deactivated investor |

### Score Submission Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `submit-portfolio-score` | `investor: principal, returns-score: uint, diversification-score: uint, risk-adjusted-score: uint` | Submit portfolio performance metrics |
| `submit-deal-score` | `investor: principal, sourcing-quality: uint, due-diligence-score: uint, success-rate: uint` | Submit deal sourcing quality metrics |
| `submit-management-score` | `investor: principal, fund-performance: uint, investor-relations: uint, compliance-score: uint, years-experience: uint` | Submit fund management history metrics |
| `calculate-compound-score` | `investor: principal` | Calculate and store the weighted compound score |

### Deal Recording Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `record-deal` | `investor: principal, investment-amount: uint, outcome-score: uint, deal-type: string-ascii` | Record a new investment deal |
| `record-exit` | `investor: principal` | Record a portfolio exit |

### Read-Only Functions

| Function | Parameters | Returns |
|----------|------------|---------|
| `get-investor-profile` | `investor: principal` | Investor profile data |
| `get-portfolio-scores` | `investor: principal` | Portfolio performance scores |
| `get-deal-scores` | `investor: principal` | Deal sourcing quality scores |
| `get-management-scores` | `investor: principal` | Fund management scores |
| `get-compound-score` | `investor: principal` | Compound score with tier and percentile |
| `get-investor-deals` | `investor: principal` | List of deal IDs for the investor |
| `get-deal` | `deal-id: uint` | Specific deal details |
| `get-scoring-weights` | None | Current scoring weight configuration |
| `get-global-benchmark` | None | Current global benchmark value |
| `get-category-benchmark` | `category: string-ascii` | Category-specific benchmark data |
| `get-total-investors` | None | Total count of registered investors |
| `get-total-deals` | None | Total count of recorded deals |
| `is-oracle` | `address: principal` | Check if address is an authorized oracle |
| `get-investor-report` | `investor: principal` | Comprehensive investor data report |
| `compare-to-benchmark` | `investor: principal` | Comparison of investor score to benchmark |
| `get-portfolio-health` | `investor: principal` | Quick portfolio health assessment |

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `ERR-NOT-AUTHORIZED` | Caller is not authorized to perform this action |
| u101 | `ERR-INVESTOR-NOT-FOUND` | Investor does not exist |
| u102 | `ERR-INVESTOR-EXISTS` | Investor already registered |
| u103 | `ERR-INVALID-SCORE` | Score value out of valid range (0-10000) |
| u104 | `ERR-INVALID-WEIGHT` | Weights do not sum to 10000 |
| u105 | `ERR-ORACLE-NOT-FOUND` | Oracle address not found |
| u106 | `ERR-ORACLE-EXISTS` | Oracle already authorized |
| u107 | `ERR-BENCHMARK-NOT-FOUND` | Benchmark category not found |
| u108 | `ERR-INVALID-PERFORMANCE` | Invalid performance data or deal list overflow |
| u109 | `ERR-DEAL-NOT-FOUND` | Deal ID not found |

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
cd InvestorScore_contract
clarinet console
```

2. Deploy and test in the REPL environment.

### Testnet Deployment

1. Configure your testnet account in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet
2. Configure mainnet settings in `settings/Mainnet.toml`
3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

## Security Notes

### Access Control
- The contract owner (deployer) has exclusive rights to add/remove oracles and update weights
- Only the contract owner and authorized oracles can submit scores and register investors
- Score submission functions validate that the caller has appropriate permissions

### Data Validation
- All score values are validated to be within the 0-10000 range
- Weight updates must sum to exactly 10000 (100%)
- Investor existence is verified before any score submission

### Considerations
- The contract owner address is set at deployment and cannot be changed
- Oracle authorization is binary (authorized or not) with no granular permissions
- Deal lists are capped at 100 entries per investor to prevent unbounded storage growth
- Percentile calculations use a simplified benchmark comparison; for precise rankings, off-chain computation is recommended

### Best Practices
- Regularly audit authorized oracle addresses
- Monitor for unusual scoring patterns
- Consider implementing time-based score decay for long-term accuracy
- Back up investor data off-chain for disaster recovery

## Project Structure

```
InvestorScore/
├── README.md
├── .gitignore
└── InvestorScore_contract/
    ├── Clarinet.toml
    ├── contracts/
    │   └── InvestorScore.clar
    ├── tests/
    ├── settings/
    ├── package.json
    ├── tsconfig.json
    └── vitest.config.js
```

## License

This project is provided as-is for educational and development purposes. Please review and customize the licensing terms according to your specific use case before production deployment.

## Contributing

Contributions are welcome. Please ensure all changes include appropriate test coverage and follow Clarity best practices.

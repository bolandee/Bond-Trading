# BondForge 🏦⚡

**Where Trust Bonds with Capital**

A decentralized bond issuance and trading platform built on Stacks blockchain, enabling peer-to-peer bond transactions without traditional intermediaries.

## 🌟 Overview

BondForge revolutionizes the bond market by creating a trustless, transparent platform where bond issuers can directly connect with investors. Built with Clarity smart contracts, it provides a secure and efficient way to issue, subscribe to, and redeem bonds on the blockchain.

## ✨ Features

### Core Functionality
- **Bond Issuance**: Create custom bond offerings with flexible terms
- **Peer-to-Peer Subscription**: Direct investor-to-issuer bond purchases
- **Automated Redemption**: Smart contract-managed maturity payouts
- **Transparent Treasury**: On-chain fund management and tracking

### Key Benefits
- ⚡ **No Intermediaries**: Direct issuer-investor relationships
- 🔒 **Trustless**: Smart contract automation eliminates counterparty risk
- 💎 **Transparent**: All transactions and balances are publicly verifiable
- 🌍 **Accessible**: Global participation without geographical restrictions

## 🏗️ Architecture

### Smart Contract Components

#### Data Structures
- **bondforge-instruments**: Core bond data storage
- **bondforge-treasury**: Participant fund management

#### Bond Lifecycle States
1. `OPEN_FOR_SUBSCRIPTION` - Available for investor purchase
2. `ACTIVE` - Subscribed and running
3. `MATURED` - Completed and redeemed

#### Core Functions
- `issue-bond-offering` - Create new bond offerings
- `subscribe-to-bond` - Purchase available bonds
- `redeem-at-maturity` - Process maturity payments

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- [Node.js](https://nodejs.org/) (v16 or later)
- [Stacks CLI](https://docs.stacks.co/stacks-cli) (optional, for deployment)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/bondforge.git
   cd bondforge
   ```

2. **Initialize Clarinet project**
   ```bash
   clarinet new bondforge
   cd bondforge
   ```

3. **Add the contract**
   ```bash
   # Copy the bond.clar file to contracts/ directory
   cp path/to/bond.clar contracts/
   ```

4. **Verify contract**
   ```bash
   clarinet check
   ```

## 🎯 Usage Guide

### For Bond Issuers

#### Issue a Bond
```clarity
(contract-call? .bond issue-bond-offering u10000 u500 u144)
;; Issues a bond with:
;; - Principal amount: 10,000 STX
;; - Coupon rate: 5% (500 basis points)
;; - Maturity period: 144 blocks (~24 hours)
```

#### Redeem at Maturity
```clarity
(contract-call? .bond redeem-at-maturity u1)
;; Redeems bond #1 at maturity (issuer only)
```

### For Investors

#### Subscribe to a Bond
```clarity
(contract-call? .bond subscribe-to-bond u1)
;; Subscribes to bond #1 (requires sufficient treasury balance)
```

#### Check Bond Details
```clarity
(contract-call? .bond get-bond-details u1)
;; Returns complete bond information
```

### Treasury Management

#### Check Balance
```clarity
(contract-call? .bond get-treasury-balance 'SP1EXAMPLE...)
;; Returns treasury balance for specified principal
```

## 📊 Bond Parameters

| Parameter | Description | Example |
|-----------|-------------|---------|
| `principal-amount` | Face value of the bond in microSTX | `u10000` (10,000 µSTX) |
| `coupon-rate` | Annual interest rate in basis points | `u500` (5.00%) |
| `maturity-period` | Duration in blocks until maturity | `u144` (~1 day) |

### Interest Calculation
```
Maturity Value = Principal + (Principal × Coupon Rate ÷ 100)
```

## 🔧 Development

### Testing
```bash
# Run contract checks
clarinet check

# Run tests (when available)
clarinet test

# Start local development environment
clarinet integrate
```

### Contract Deployment
```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet (production)
clarinet deploy --mainnet
```

## 🛡️ Security Features

### Access Controls
- Only bond issuers can redeem their bonds
- Investors must have sufficient treasury balance
- Bonds can only be subscribed once

### Error Handling
- `ERR-NOT-BOND-ISSUER` (100): Unauthorized issuer access
- `ERR-BOND-SUBSCRIBED` (101): Bond already has investor
- `ERR-INSUFFICIENT-FUNDS` (102): Inadequate treasury balance
- `ERR-BOND-INACTIVE` (103): Bond not found or inactive
- `ERR-BOND-NOT-MATURED` (104): Redemption before maturity

### Validation Checks
- Maturity period validation
- Fund availability verification
- Bond state management
- Principal authentication

## 🧪 Testing Scenarios

### Test Case 1: Basic Bond Lifecycle
1. Issue a bond with standard parameters
2. Subscribe as investor with sufficient funds
3. Wait for maturity period
4. Redeem bond and verify payouts

### Test Case 2: Error Conditions
1. Attempt subscription without funds
2. Try redeeming before maturity
3. Test unauthorized redemption attempts

## 📈 Roadmap

### Phase 1 (Current)
- ✅ Core bond issuance and subscription
- ✅ Basic treasury management
- ✅ Maturity redemption

### Phase 2 (Planned)
- 🔄 Secondary market trading
- 🔄 Partial bond subscriptions
- 🔄 Yield calculations with compounding

### Phase 3 (Future)
- 🔄 Multi-currency support
- 🔄 Advanced bond types (zero-coupon, callable)
- 🔄 Integration with DeFi protocols

## 🤝 Contributing

We welcome contributions! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines
- Follow Clarity best practices
- Include comprehensive tests
- Update documentation
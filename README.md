# 🌍 Decentralized Carbon Offset Marketplace

A blockchain-based carbon credit marketplace enabling oil companies and other emission producers to offset their carbon footprint by purchasing verified on-chain carbon tokens from green projects.

## 🎯 Overview

This smart contract provides a transparent, decentralized platform where:
- 🌱 Green projects can register and mint carbon credits
- 🏭 Oil companies can purchase verified carbon offsets
- ✅ Verifiers ensure project legitimacy
- 💰 A marketplace facilitates peer-to-peer credit trading

## ✨ Features

- **Project Registration**: Green projects register on-chain
- **Verification System**: Authorized verifiers validate projects
- **Credit Minting**: Verified projects mint carbon credits as fungible tokens
- **Marketplace Listings**: Sellers create listings with custom pricing
- **Credit Purchases**: Buyers purchase credits with STX
- **Platform Fees**: Configurable fee structure (default 2%)
- **Purchase Tracking**: Complete audit trail of company purchases
- **Credit Transfers**: Peer-to-peer credit transfers

## 📋 Contract Functions

### 🔐 Admin Functions

**`add-verifier`** - Add authorized project verifiers
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace add-verifier 'ST1VERIFIER...)
```

**`remove-verifier`** - Remove verifier authorization
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace remove-verifier 'ST1VERIFIER...)
```

**`update-platform-fee`** - Update platform fee (max 10%)
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace update-platform-fee u3)
```

### 🌱 Project Functions

**`register-project`** - Register a new green project
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace register-project "Solar Farm Texas")
```

**`verify-project`** - Verify a project (verifiers only)
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace verify-project u1)
```

**`mint-credits`** - Mint carbon credits (verified projects only)
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace mint-credits u1 u1000)
```

### 💹 Marketplace Functions

**`create-listing`** - List credits for sale
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace create-listing u1 u500 u100)
```

**`purchase-credits`** - Purchase credits from a listing
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace purchase-credits u1 u100)
```

**`cancel-listing`** - Cancel an active listing
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace cancel-listing u1)
```

**`transfer-credits`** - Transfer credits peer-to-peer
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace transfer-credits u50 'ST1RECIPIENT...)
```

### 📊 Read-Only Functions

**`get-project`** - Retrieve project details
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace get-project u1)
```

**`get-listing`** - Retrieve listing details
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace get-listing u1)
```

**`get-credit-balance`** - Check credit balance
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace get-credit-balance 'ST1ACCOUNT...)
```

**`get-company-purchase-history`** - View purchase history
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace get-company-purchase-history 'ST1COMPANY... u1)
```

**`is-verifier`** - Check verifier status
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace is-verifier 'ST1VERIFIER...)
```

**`get-total-supply`** - Get total carbon credits minted
```clarity
(contract-call? .Decentralized-Carbon-Offset-Marketplace get-total-supply)
```

## 🚀 Usage Workflow

### For Green Projects:
1. Register your project using `register-project`
2. Wait for verification by an authorized verifier
3. Once verified, mint carbon credits with `mint-credits`
4. Create listings with `create-listing` to sell credits

### For Oil Companies/Buyers:
1. Browse available listings using `get-listing`
2. Purchase credits with `purchase-credits`
3. Track your offsets via `get-company-purchase-history`
4. Transfer credits to subsidiaries if needed

### For Verifiers:
1. Review project documentation off-chain
2. Verify legitimate projects using `verify-project`

## 🔒 Error Codes

| Code | Description |
|------|-------------|
| `u100` | Owner only operation |
| `u101` | Resource not found |
| `u102` | Insufficient balance |
| `u103` | Invalid amount |
| `u104` | Project not verified |
| `u105` | Resource already exists |
| `u106` | Not authorized |
| `u107` | Invalid price |
| `u108` | Listing not active |

## 🛠️ Development

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed

### Testing
```bash
clarinet check
clarinet test
```

### Deployment
```bash
clarinet deploy
```

## 📄 License

MIT License

## 🤝 Contributing

Contributions welcome! Please open an issue or submit a PR.

---

**Built with ❤️ for a greener planet 🌎**

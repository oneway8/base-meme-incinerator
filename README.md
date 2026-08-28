# Base Meme Incinerator 🔥🗑️

An onchain garbage incinerator for **Base Network (Chain ID: 8453)** that lets users purge worthless spam, rugpulled tokens, and dead memecoins from their wallets, earning **100% onchain dynamic SVG Cleaner Badge NFTs**!

---

## 🌟 Key Features

1. **Dead Address Burn**: Sends junk tokens permanently to `0x000000000000000000000000000000000000dEaD`.
2. **Batch Burn Support**: Burn multiple junk tokens in a single transaction to save massive gas.
3. **Unique Token Tracking**: Tracks the count of *distinct* token contracts burned per user to prevent duplicate spam farming.
4. **Dynamic Onchain SVG Badge NFT**: Mint/upgrade tier badges with 100% onchain SVG rendering.

---

## 🏆 Cleaner Tier Thresholds

| Tier | Unique Meme Tokens Burned | Badge Name | Visual Theme |
|---|---|---|---|
| 🥉 **BRONZE** | **100+ unique tokens** | `BRONZE SWEEPER` | Bronze & Rust |
| 🥈 **SILVER** | **300+ unique tokens** | `SILVER JANITOR` | Silver & Steel |
| 🥇 **GOLD** | **1,000+ unique tokens** | `GOLD INCINERATOR` | Gold & Amber |
| 💎 **DIAMOND** | **10,000+ unique tokens** | `DIAMOND ECO GOD` | Base Blue & Cyan |

---

## 📦 Project Structure

```
base-meme-incinerator/
├── contracts/
│   ├── MemeIncinerator.sol       # Core burn & unique token tracking logic
│   ├── IncineratorBadgeNFT.sol   # Dynamic onchain SVG ERC-721 Badge NFT
│   └── mocks/
│       └── MockERC20.sol         # Mock meme tokens for test suite
├── scripts/
│   └── deploy.js                 # Hardhat deployment script for Base Mainnet
├── test/
│   └── MemeIncinerator.test.js   # Complete automated test suite
├── hardhat.config.js             # Base network configuration
└── package.json
```

---

## 🚀 Getting Started

### 1. Install Dependencies
```bash
npm install
```

### 2. Run Automated Unit Tests
```bash
npx hardhat test
```

### 3. Deploy to Base Mainnet
1. Copy `.env.example` to `.env` and set your deployer private key:
   ```bash
   cp .env.example .env
   ```
2. Run the deployment script:
   ```bash
   npm run deploy:base
   ```

---

## 📄 License
MIT

# Architecture Overview | المعمارية العامة

## Layers
1. **Smart Contract Layer (`contracts/`):** Deployed on Ethereum, BNB Smart Chain, Polygon, or private Hyperledger Besu QBFT. All privileged roles (`DEFAULT_ADMIN_ROLE`, `MINTER_ROLE`, `PAUSER_ROLE`, `TREASURY_ROLE`, `MANAGER_ROLE`) must be assigned to `ASTMultiSig`.
2. **Oracle & Reserve Layer:** `GoldPriceOracle.sol` reads XAU/USD from Chainlink with staleness validation (`maxStaleness = 3600s`) and admin-controlled fallback. `ASTGoldTreasury.sol` stores auditable reserve attestations linking gold troy ounces to off-chain proof-of-reserve reports.
3. **Market Aggregation API (`backend/`):** Server-side Express API aggregating USD prices from Binance, CoinMarketCap Pro, CoinGecko, and CoinCap v2, computing a median consensus price and flagging deviations above `3.0%`. API keys remain strictly server-side in `.env`.
4. **Cross-Platform App Layer (`frontend/`):** Responsive bilingual (AR/EN, RTL/LTR) Progressive Web App (`manifest.json` + `sw.js`) connecting to the backend API and EIP-1193 wallets (`MetaMask`, etc.).

## Security Boundaries
- Zero private keys or `.env` files are stored in Git.
- CORS allowlist + Helmet security headers + rate limiting protect `/api/*`.
- CI pipeline rejects any commit containing a `.env` file.

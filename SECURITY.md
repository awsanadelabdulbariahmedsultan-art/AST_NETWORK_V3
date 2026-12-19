# Security Policy | سياسة الأمان

## Reporting a Vulnerability
If you discover a security vulnerability in AST Network V3, please do **not** open a public GitHub issue. Contact the repository maintainers privately before disclosing any details.

## Pre-Mainnet Security Checklist
- [ ] All private keys rotated if migrating from legacy `AST_NETWORK` V1.
- [ ] No `.env` files, private keys, or API secrets exist in Git history.
- [ ] `DEPLOYER_PRIVATE_KEY` replaced with a hardware wallet / MultiSig governance signer for Mainnet.
- [ ] Independent third-party smart contract audit completed before handling real funds.
- [ ] Chainlink price feed addresses verified on target network (`Sepolia`, `Ethereum`, `BNB Chain`, `Polygon`).
- [ ] All `ADMIN_ROLE`, `MINTER_ROLE`, and `PAUSER_ROLE` permissions transferred to `ASTMultiSig`.
- [ ] CoinMarketCap / CoinGecko API keys stored strictly on the backend server (`.env`), never exposed in `frontend/`.

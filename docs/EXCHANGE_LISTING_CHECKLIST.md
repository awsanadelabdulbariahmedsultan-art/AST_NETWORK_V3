# Exchange & Aggregator Listing Checklist

> **Important Note:** Official listings on Binance, CoinMarketCap, CoinGecko, and CoinCap cannot be granted by repository code alone. Each platform performs independent compliance, liquidity, volume, and security reviews.

## 1. Ready in This Repository
- [x] Plain-text Total Supply endpoint: `GET /api/v1/supply/total`
- [x] Plain-text Circulating Supply endpoint: `GET /api/v1/supply/circulating`
- [x] Metadata endpoint & template: `GET /api/v1/metadata` & `metadata/token-metadata.json`
- [x] Multi-source price aggregator (Binance, CMC, CoinGecko, CoinCap)
- [x] Standard ERC-20 (`ASTToken.sol`) with hard cap and Permit

## 2. Required Before Submitting Listing Applications
- [ ] Deploy verified smart contracts on target mainnet (`BscScan` / `Etherscan` / `PolygonScan` source verification).
- [ ] Complete an independent third-party smart contract audit and publish the PDF report URL.
- [ ] Host backend API on HTTPS with a public domain so CMC/CoinGecko can poll `/api/v1/supply/*`.
- [ ] Provide active DEX/CEX liquidity pairs and organic trading volume.
- [ ] Upload official logo PNG (200x200 / 256x256 transparent) and update `metadata/token-metadata.json`.
- [ ] Publish official website, whitepaper, social channels, and legal/compliance disclosures.

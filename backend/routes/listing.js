const express = require("express");
const config = require("../config");
const { aggregateMarketPrice } = require("../adapters/aggregator");
const { fetchFearAndGreed, fetchDexPairs } = require("../adapters/coinmarketcap");

const router = express.Router();

const SUPPORTED_NETWORKS = [
  { chainId: 1, hexId: "0x1", name: "Ethereum Mainnet", symbol: "ETH", rpc: "https://cloudflare-eth.com", explorer: "https://etherscan.io" },
  { chainId: 56, hexId: "0x38", name: "BNB Smart Chain", symbol: "BNB", rpc: "https://bsc-dataseed.binance.org/", explorer: "https://bscscan.com" },
  { chainId: 137, hexId: "0x89", name: "Polygon", symbol: "POL", rpc: "https://polygon-rpc.com", explorer: "https://polygonscan.com" },
  { chainId: 42161, hexId: "0xa4b1", name: "Arbitrum One", symbol: "ETH", rpc: "https://arb1.arbitrum.io/rpc", explorer: "https://arbiscan.io" },
  { chainId: 8453, hexId: "0x2105", name: "Base", symbol: "ETH", rpc: "https://mainnet.base.org", explorer: "https://basescan.org" },
  { chainId: 11155111, hexId: "0xaa36a7", name: "Sepolia Testnet", symbol: "ETH", rpc: "https://rpc.sepolia.org", explorer: "https://sepolia.etherscan.io" },
  { chainId: 97, hexId: "0x61", name: "BSC Testnet", symbol: "tBNB", rpc: "https://data-seed-prebsc-1-s1.binance.org:8545", explorer: "https://testnet.bscscan.com" },
  { chainId: 80002, hexId: "0x13882", name: "Polygon Amoy", symbol: "POL", rpc: "https://rpc-amoy.polygon.technology", explorer: "https://amoy.polygonscan.com" },
  { chainId: 9041993, hexId: "0x89f849", name: "AST Network (Private QBFT)", symbol: "AST", rpc: "http://127.0.0.1:8545", explorer: "" }
];

// Standard CoinMarketCap / CoinGecko supply endpoints (plain numeric string)
router.get("/supply/total", (_req, res) => {
  res.type("text/plain").send(String(config.token.maxSupply));
});

router.get("/supply/circulating", (_req, res) => {
  res.type("text/plain").send(String(config.token.circulatingSupply));
});

// Supported EVM networks for multi-chain wallet switching
router.get("/networks", (_req, res) => {
  res.json({ networks: SUPPORTED_NETWORKS });
});

// Standard project metadata endpoint
router.get("/metadata", (_req, res) => {
  res.json({
    name: config.token.name,
    symbol: config.token.symbol,
    contractAddress: config.token.contractAddress || null,
    maxSupply: config.token.maxSupply,
    circulatingSupply: config.token.circulatingSupply,
    goldReserveOunces: config.token.goldReserveOunces,
    supportedNetworks: SUPPORTED_NETWORKS.map((n) => n.name),
    integrations: ["coinmarketcap", "coingecko", "kraken", "coinbase", "chainlink", "binance-optional"]
  });
});

// CoinMarketCap v3 Fear & Greed Index
router.get("/market/fear-greed", async (_req, res) => {
  try {
    const data = await fetchFearAndGreed();
    res.json(data);
  } catch (err) {
    res.status(502).json({ available: false, error: err.message });
  }
});

// CoinMarketCap v4 DEX Spot Pairs
router.get("/market/dex-pairs", async (req, res) => {
  try {
    const data = await fetchDexPairs(req.query.limit || 5);
    res.json(data);
  } catch (err) {
    res.status(502).json({ available: false, pairs: [], error: err.message });
  }
});

// Aggregated live market feed endpoint
router.get("/market/price/:symbol", async (req, res) => {
  try {
    const symbol = String(req.params.symbol || "PAXG").toUpperCase();
    const data = await aggregateMarketPrice(symbol);
    res.json(data);
  } catch (err) {
    res.status(500).json({ error: "Failed to aggregate market price", detail: err.message });
  }
});

// Dashboard summary endpoint
router.get("/market/summary", async (_req, res) => {
  const symbols = ["PAXG", "BTC", "ETH", "BNB"];
  const results = await Promise.all(symbols.map((s) => aggregateMarketPrice(s)));
  const gold = results.find((r) => r.symbol === "PAXG");
  const reserveUsd =
    gold?.consensusPriceUsd && config.token.goldReserveOunces > 0
      ? Number((gold.consensusPriceUsd * config.token.goldReserveOunces).toFixed(2))
      : 0;

  res.json({
    version: "3.1.0",
    token: config.token,
    estimatedReserveValueUsd: reserveUsd,
    feeds: results,
    timestamp: new Date().toISOString()
  });
});

router.get("/health", (_req, res) => {
  res.json({ status: "ok", version: "3.1.0", timestamp: new Date().toISOString() });
});

module.exports = router;

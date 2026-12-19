const express = require("express");
const config = require("../config");
const { aggregateMarketPrice } = require("../adapters/aggregator");

const router = express.Router();

// Standard CoinMarketCap / CoinGecko supply endpoints (plain numeric string)
router.get("/supply/total", (_req, res) => {
  res.type("text/plain").send(String(config.token.maxSupply));
});

router.get("/supply/circulating", (_req, res) => {
  res.type("text/plain").send(String(config.token.circulatingSupply));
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
    supportedNetworks: ["ethereum", "bnb-smart-chain", "polygon", "besu-qbft"],
    integrations: ["binance", "coinmarketcap", "coingecko", "coincap", "chainlink"]
  });
});

// Aggregated live market feed endpoint (Binance + CMC + CoinGecko + CoinCap)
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
    token: config.token,
    estimatedReserveValueUsd: reserveUsd,
    feeds: results,
    timestamp: new Date().toISOString()
  });
});

router.get("/health", (_req, res) => {
  res.json({ status: "ok", version: "3.0.0", timestamp: new Date().toISOString() });
});

module.exports = router;

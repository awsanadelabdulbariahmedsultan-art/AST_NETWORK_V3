const { fetchCoinMarketCapQuote } = require("./coinmarketcap");
const { fetchCoinGeckoQuote } = require("./coingecko");
const { fetchKrakenTicker } = require("./kraken");
const { fetchCoinbaseSpot } = require("./coinbase");
const { fetchBinanceTicker } = require("./binance");
const { fetchCoinCapQuote } = require("./coincap");

function computeMedian(values) {
  const sorted = [...values].sort((a, b) => a - b);
  const mid = Math.floor(sorted.length / 2);
  if (sorted.length % 2 === 0) {
    return (sorted[mid - 1] + sorted[mid]) / 2;
  }
  return sorted[mid];
}

/**
 * Aggregates USD quotes across reliable cloud-friendly sources:
 * CoinMarketCap, CoinGecko, Kraken, and Coinbase.
 * Binance & CoinCap remain opt-in via ENABLE_BINANCE=true / ENABLE_COINCAP=true
 * to avoid HTTP 418 shared-IP noise on free cloud hosts like Render.
 */
async function aggregateMarketPrice(baseSymbol = "PAXG", maxDeviationPct = 3.0) {
  const sym = String(baseSymbol).toUpperCase().replace(/[^A-Z0-9]/g, "");
  const binancePair = sym.endsWith("USDT") ? sym : `${sym}USDT`;

  const tasks = [
    fetchCoinMarketCapQuote(sym),
    fetchCoinGeckoQuote(sym),
    fetchKrakenTicker(sym),
    fetchCoinbaseSpot(sym)
  ];

  if (process.env.ENABLE_BINANCE === "true") {
    tasks.push(fetchBinanceTicker(binancePair));
  }
  if (process.env.ENABLE_COINCAP === "true") {
    tasks.push(fetchCoinCapQuote(sym));
  }

  const settled = await Promise.allSettled(tasks);

  const quotes = [];
  const errors = [];

  for (const r of settled) {
    if (r.status === "fulfilled" && r.value && Number.isFinite(r.value.priceUsd) && r.value.priceUsd > 0) {
      quotes.push(r.value);
    } else if (r.status === "rejected") {
      errors.push(r.reason?.message || "adapter_error");
    }
  }

  if (quotes.length === 0) {
    return {
      symbol: sym,
      consensusPriceUsd: null,
      deviationPct: null,
      anomalyDetected: false,
      sourcesUsed: [],
      quotes: [],
      errors,
      timestamp: new Date().toISOString()
    };
  }

  const prices = quotes.map((q) => q.priceUsd);
  const median = computeMedian(prices);
  const maxDev = Math.max(...prices.map((p) => (Math.abs(p - median) / median) * 100));

  return {
    symbol: sym,
    consensusPriceUsd: Number(median.toFixed(6)),
    deviationPct: Number(maxDev.toFixed(4)),
    anomalyDetected: maxDev > maxDeviationPct,
    sourcesUsed: quotes.map((q) => q.source),
    quotes,
    errors,
    timestamp: new Date().toISOString()
  };
}

module.exports = { aggregateMarketPrice, computeMedian };

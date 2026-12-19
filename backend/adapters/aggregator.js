const { fetchBinanceTicker } = require("./binance");
const { fetchCoinMarketCapQuote } = require("./coinmarketcap");
const { fetchCoinGeckoQuote } = require("./coingecko");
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
 * Aggregates USD quotes across Binance, CoinMarketCap, CoinGecko, and CoinCap,
 * computes median consensus price, and flags anomalies exceeding maxDeviationPct.
 */
async function aggregateMarketPrice(baseSymbol = "PAXG", maxDeviationPct = 3.0) {
  const sym = String(baseSymbol).toUpperCase().replace(/[^A-Z0-9]/g, "");
  const binancePair = sym.endsWith("USDT") ? sym : `${sym}USDT`;

  const settled = await Promise.allSettled([
    fetchBinanceTicker(binancePair),
    fetchCoinMarketCapQuote(sym),
    fetchCoinGeckoQuote(sym),
    fetchCoinCapQuote(sym)
  ]);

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

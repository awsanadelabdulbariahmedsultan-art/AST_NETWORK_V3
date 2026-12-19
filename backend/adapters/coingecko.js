const config = require("../config");

const SYMBOL_TO_ID = {
  BTC: "bitcoin",
  ETH: "ethereum",
  BNB: "binancecoin",
  POL: "matic-network",
  MATIC: "matic-network",
  PAXG: "pax-gold"
};

/**
 * Fetches latest USD quote from CoinGecko API.
 */
async function fetchCoinGeckoQuote(symbol) {
  const cleanSymbol = String(symbol || "BTC").toUpperCase().replace(/[^A-Z0-9]/g, "");
  const id = SYMBOL_TO_ID[cleanSymbol] || cleanSymbol.toLowerCase();
  const url = `https://api.coingecko.com/api/v3/simple/price?ids=${encodeURIComponent(id)}&vs_currencies=usd&include_24hr_vol=true&include_24hr_change=true&include_market_cap=true`;
  const headers = { Accept: "application/json" };
  if (config.apis.coingeckoApiKey) {
    headers["x-cg-demo-api-key"] = config.apis.coingeckoApiKey;
  }
  const res = await fetch(url, { headers, signal: AbortSignal.timeout(5000) });
  if (!res.ok) {
    throw new Error(`CoinGecko API error ${res.status} for ${id}`);
  }
  const data = await res.json();
  const item = data?.[id];
  if (!item) {
    throw new Error(`CoinGecko missing asset ${id}`);
  }
  return {
    source: "coingecko",
    symbol: cleanSymbol,
    priceUsd: Number(item.usd),
    change24hPct: Number(item.usd_24h_change || 0),
    volume24hUsd: Number(item.usd_24h_vol || 0),
    marketCapUsd: Number(item.usd_market_cap || 0),
    timestamp: new Date().toISOString()
  };
}

module.exports = { fetchCoinGeckoQuote };

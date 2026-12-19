const config = require("../config");

const SYMBOL_TO_COINCAP_ID = {
  BTC: "bitcoin",
  ETH: "ethereum",
  BNB: "binance-coin",
  MATIC: "polygon",
  POL: "polygon",
  PAXG: "pax-gold"
};

/**
 * Fetches latest USD asset data from CoinCap v2 public API.
 */
async function fetchCoinCapQuote(symbol) {
  const cleanSymbol = String(symbol || "BTC").toUpperCase().replace(/[^A-Z0-9]/g, "");
  const id = SYMBOL_TO_COINCAP_ID[cleanSymbol] || cleanSymbol.toLowerCase();
  const url = `${config.apis.coincapBaseUrl}/assets/${encodeURIComponent(id)}`;
  const res = await fetch(url, { signal: AbortSignal.timeout(5000) });
  if (!res.ok) {
    throw new Error(`CoinCap API error ${res.status} for ${id}`);
  }
  const json = await res.json();
  const asset = json?.data;
  if (!asset) {
    throw new Error(`CoinCap missing asset ${id}`);
  }
  return {
    source: "coincap",
    symbol: cleanSymbol,
    priceUsd: Number(asset.priceUsd),
    change24hPct: Number(asset.changePercent24Hr || 0),
    volume24hUsd: Number(asset.volumeUsd24Hr || 0),
    marketCapUsd: Number(asset.marketCapUsd || 0),
    timestamp: new Date().toISOString()
  };
}

module.exports = { fetchCoinCapQuote };

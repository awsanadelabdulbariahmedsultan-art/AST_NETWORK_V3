const config = require("../config");

/**
 * Fetches 24hr ticker price from Binance Public REST API (no API key required).
 * Example symbols: "PAXGUSDT", "BTCUSDT", "ETHUSDT", "BNBUSDT"
 */
async function fetchBinanceTicker(symbol) {
  const cleanSymbol = String(symbol || "BTCUSDT").toUpperCase().replace(/[^A-Z0-9]/g, "");
  const url = `${config.apis.binanceBaseUrl}/api/v3/ticker/24hr?symbol=${encodeURIComponent(cleanSymbol)}`;
  const res = await fetch(url, { signal: AbortSignal.timeout(5000) });
  if (!res.ok) {
    throw new Error(`Binance API error ${res.status} for ${cleanSymbol}`);
  }
  const data = await res.json();
  return {
    source: "binance",
    symbol: cleanSymbol,
    priceUsd: Number(data.lastPrice),
    change24hPct: Number(data.priceChangePercent),
    volume24hUsd: Number(data.quoteVolume),
    high24h: Number(data.highPrice),
    low24h: Number(data.lowPrice),
    timestamp: new Date().toISOString()
  };
}

module.exports = { fetchBinanceTicker };

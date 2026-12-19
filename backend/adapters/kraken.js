/**
 * Fetches latest ticker from Kraken Public REST API (no API key required, works cleanly on cloud IPs).
 */
const SYMBOL_MAP = {
  BTC: "XBTUSD",
  ETH: "ETHUSD",
  PAXG: "PAXGUSD"
};

async function fetchKrakenTicker(symbol) {
  const clean = String(symbol || "BTC").toUpperCase().replace(/[^A-Z0-9]/g, "");
  const pair = SYMBOL_MAP[clean];
  if (!pair) return null;

  const url = `https://api.kraken.com/0/public/Ticker?pair=${encodeURIComponent(pair)}`;
  const res = await fetch(url, { signal: AbortSignal.timeout(5000) });
  if (!res.ok) {
    throw new Error(`Kraken API error ${res.status} for ${pair}`);
  }
  const json = await res.json();
  if (json.error && json.error.length > 0) {
    throw new Error(`Kraken API error: ${json.error.join(", ")}`);
  }
  const resultObj = json.result || {};
  const firstKey = Object.keys(resultObj)[0];
  const item = resultObj[firstKey];
  if (!item || !item.c) return null;

  const lastPrice = Number(item.c[0]);
  const openPrice = Number(item.o || lastPrice);
  const change24hPct = openPrice > 0 ? ((lastPrice - openPrice) / openPrice) * 100 : 0;

  return {
    source: "kraken",
    symbol: clean,
    priceUsd: lastPrice,
    change24hPct: Number(change24hPct.toFixed(4)),
    volume24hUsd: Number(item.v ? Number(item.v[1]) * lastPrice : 0),
    timestamp: new Date().toISOString()
  };
}

module.exports = { fetchKrakenTicker };

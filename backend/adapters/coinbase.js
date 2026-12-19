/**
 * Fetches latest spot price from Coinbase Public REST API (no API key required, works cleanly on cloud IPs).
 */
async function fetchCoinbaseSpot(symbol) {
  const clean = String(symbol || "BTC").toUpperCase().replace(/[^A-Z0-9]/g, "");
  const supported = new Set(["BTC", "ETH", "PAXG"]);
  if (!supported.has(clean)) return null;

  const url = `https://api.coinbase.com/v2/prices/${encodeURIComponent(clean)}-USD/spot`;
  const res = await fetch(url, { signal: AbortSignal.timeout(5000) });
  if (!res.ok) {
    throw new Error(`Coinbase API error ${res.status} for ${clean}-USD`);
  }
  const json = await res.json();
  const amount = Number(json?.data?.amount);
  if (!Number.isFinite(amount) || amount <= 0) return null;

  return {
    source: "coinbase",
    symbol: clean,
    priceUsd: amount,
    timestamp: new Date().toISOString()
  };
}

module.exports = { fetchCoinbaseSpot };

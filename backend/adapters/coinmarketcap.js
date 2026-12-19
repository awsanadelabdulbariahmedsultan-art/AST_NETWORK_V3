const config = require("../config");

/**
 * Fetches latest USD quote from CoinMarketCap Pro API (server-side API key required).
 */
async function fetchCoinMarketCapQuote(symbol) {
  if (!config.apis.cmcApiKey) {
    return null; // Gracefully skip if API key not configured
  }
  const cleanSymbol = String(symbol || "BTC").toUpperCase().replace(/[^A-Z0-9]/g, "");
  const url = `https://pro-api.coinmarketcap.com/v1/cryptocurrency/quotes/latest?symbol=${encodeURIComponent(cleanSymbol)}&convert=USD`;
  const res = await fetch(url, {
    headers: {
      "X-CMC_PRO_API_KEY": config.apis.cmcApiKey,
      Accept: "application/json"
    },
    signal: AbortSignal.timeout(5000)
  });
  if (!res.ok) {
    throw new Error(`CoinMarketCap API error ${res.status} for ${cleanSymbol}`);
  }
  const json = await res.json();
  const asset = json?.data?.[cleanSymbol];
  const quote = asset?.quote?.USD;
  if (!quote) {
    throw new Error(`CoinMarketCap missing USD quote for ${cleanSymbol}`);
  }
  return {
    source: "coinmarketcap",
    symbol: cleanSymbol,
    priceUsd: Number(quote.price),
    change24hPct: Number(quote.percent_change_24h),
    volume24hUsd: Number(quote.volume_24h),
    marketCapUsd: Number(quote.market_cap),
    timestamp: quote.last_updated || new Date().toISOString()
  };
}

module.exports = { fetchCoinMarketCapQuote };

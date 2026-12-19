const config = require("../config");

function cmcHeaders() {
  return {
    "X-CMC_PRO_API_KEY": config.apis.cmcApiKey,
    Accept: "application/json"
  };
}

/**
 * Fetches latest USD quote from CoinMarketCap Pro API (server-side API key required).
 */
async function fetchCoinMarketCapQuote(symbol) {
  if (!config.apis.cmcApiKey) {
    return null;
  }
  const cleanSymbol = String(symbol || "BTC").toUpperCase().replace(/[^A-Z0-9]/g, "");
  const url = `https://pro-api.coinmarketcap.com/v1/cryptocurrency/quotes/latest?symbol=${encodeURIComponent(cleanSymbol)}&convert=USD`;
  const res = await fetch(url, {
    headers: cmcHeaders(),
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

/**
 * Fetches latest Crypto Fear & Greed Index from CoinMarketCap v3 API.
 */
async function fetchFearAndGreed() {
  if (!config.apis.cmcApiKey) {
    return { available: false, reason: "CMC_API_KEY not configured" };
  }
  const url = "https://pro-api.coinmarketcap.com/v3/fear-and-greed/latest";
  const res = await fetch(url, {
    headers: cmcHeaders(),
    signal: AbortSignal.timeout(5000)
  });
  if (!res.ok) {
    throw new Error(`CoinMarketCap Fear & Greed error ${res.status}`);
  }
  const json = await res.json();
  const data = json?.data;
  if (!data) {
    return { available: false, reason: "No data returned" };
  }
  return {
    available: true,
    value: Number(data.value),
    classification: data.value_classification,
    updatedAt: data.update_time || new Date().toISOString()
  };
}

/**
 * Fetches latest DEX spot pairs from CoinMarketCap v4 API.
 */
async function fetchDexPairs(limit = 5) {
  if (!config.apis.cmcApiKey) {
    return { available: false, pairs: [], reason: "CMC_API_KEY not configured" };
  }
  const safeLimit = Math.min(Math.max(Number(limit) || 5, 1), 20);
  const url = `https://pro-api.coinmarketcap.com/v4/dex/spot-pairs/latest?limit=${safeLimit}&sort=volume_24h`;
  const res = await fetch(url, {
    headers: cmcHeaders(),
    signal: AbortSignal.timeout(6000)
  });
  if (!res.ok) {
    throw new Error(`CoinMarketCap DEX Pairs error ${res.status}`);
  }
  const json = await res.json();
  const list = Array.isArray(json?.data) ? json.data : [];
  return {
    available: true,
    pairs: list.map((p) => ({
      name: p.name || `${p.base_asset_symbol || "?"}/${p.quote_asset_symbol || "?"}`,
      dex: p.dex_slug || p.dex_id || "dex",
      network: p.network_slug || p.network_id || "unknown",
      priceUsd: Number(p?.quote?.[0]?.price || 0),
      volume24hUsd: Number(p?.quote?.[0]?.volume_24h || 0),
      liquidityUsd: Number(p?.quote?.[0]?.liquidity || 0)
    })),
    timestamp: new Date().toISOString()
  };
}

module.exports = {
  fetchCoinMarketCapQuote,
  fetchFearAndGreed,
  fetchDexPairs
};

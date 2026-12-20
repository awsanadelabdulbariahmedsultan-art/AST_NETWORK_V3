require("dotenv").config();

const config = {
  port: Number(process.env.PORT || 4000),
  nodeEnv: process.env.NODE_ENV || "development",
  corsAllowedOrigins: (process.env.CORS_ALLOWED_ORIGINS || "http://localhost:3000,http://127.0.0.1:3000")
    .split(",")
    .map((s) => s.trim())
    .filter(Boolean),
  rateLimit: {
    windowMs: Number(process.env.RATE_LIMIT_WINDOW_MS || 60000),
    maxRequests: Number(process.env.RATE_LIMIT_MAX_REQUESTS || 60)
  },
  apis: {
    binanceBaseUrl: process.env.BINANCE_BASE_URL || "https://api.binance.com",
    cmcApiKey: process.env.CMC_API_KEY || "",
    coingeckoApiKey: process.env.COINGECKO_API_KEY || "",
    coincapBaseUrl: process.env.COINCAP_BASE_URL || "https://api.coincap.io/v2"
  },
  supabase: {
    url: (process.env.SUPABASE_URL || "").replace(/\/+$/, ""),
    anonKey: process.env.SUPABASE_ANON_KEY || ""
  },
  token: {
    symbol: process.env.AST_TOKEN_SYMBOL || "AST",
    name: process.env.AST_TOKEN_NAME || "AST Network Token",
    maxSupply: process.env.AST_MAX_SUPPLY || "1000000000",
    circulatingSupply: process.env.AST_CIRCULATING_SUPPLY || "250000000",
    contractAddress: process.env.AST_TOKEN_CONTRACT_ADDRESS || "",
    goldReserveOunces: Number(process.env.AST_GOLD_RESERVE_OUNCES || 0)
  }
};

module.exports = config;

# AST Markets Proxy

Multi-provider backend adapter (`alpaca`, `ibkr`, `rwa`) with `KYC_REQUIRED` gate.

## Endpoints
- `GET /api/markets/health`
- `GET /api/markets/quote?symbol=SPY&provider=alpaca`
- `GET /api/markets/positions?provider=alpaca`
- `POST /api/markets/order` (requires `X-Wallet-Address` in `KYC_APPROVED_WALLETS` when `KYC_REQUIRED=true`)

## UAE Cloud Hosting Options
Build with `docker build -t ast-markets-proxy ./markets-proxy` and deploy with environment variables from `.env.example` (never commit real secrets) on:
- AWS `me-central-1` (UAE)
- Azure `UAE North` (Dubai)
- Google Cloud `me-central1`

Then point `VITE_MARKETS_API_URL` on `ast-network-connect` to the deployed HTTPS URL.

# Market Data Backend (Node.js + TypeScript)

## Improvements in this version
- Zod-based environment validation for safer configuration.
- API key protection for `/refresh` and `/metrics` (via `API_KEY` env var). Send `X-API-Key` or `Authorization: Bearer <key>`.
- Request timeouts for Yahoo and CoinGecko (`YF_TIMEOUT_MS`, `CG_TIMEOUT_MS`) + retries/backoff.
- Symbols externalized to `config/symbols.json` (hot-edit without code changes); defaults used if file missing.
- History retention cleanup after each refresh (TTL by days and/or max files).

## Quick start (local)

1. Install:
   ```bash
   npm ci || npm install
   ```
2. dev mode:
   ```bash
   npm run dev
   ```
3. Build & run:
   ```bash
   npm run build
   npm start
   ```
4. Docker:
   ```bash
   docker build -t market-data .
   docker run -p 8080:8080 -v $(pwd)/data:/data --env-file .env market-data
   ```

## Configuration (.env)
See `.env.example` for a full set. Key options:

- PORT: default 8080  
- REFRESH_CRON: scheduler cron expression (e.g., `*/5 * * * *`)  
- OUTPUT_DIR, SNAPSHOT_FILENAME: storage paths  
- CONCURRENCY, RETRY_RETRIES, RETRY_FACTOR: fetch controls  
- YF_TIMEOUT_MS, CG_TIMEOUT_MS: per-request timeouts  
- API_KEY: protect `/refresh` and `/metrics` (unset/empty = no protection)  
- SYMBOLS_PATH: path to `config/symbols.json`  
- HISTORY_RETENTION_DAYS, HISTORY_MAX_FILES: history cleanup policy  

## Endpoints
- GET /health       — liveness check
- GET /metrics      — Prometheus metrics (protected if API_KEY set)
- GET /prices       — latest saved snapshot
- GET /symbols      — list of tracked symbols (from file or defaults)
- GET /refresh      — trigger immediate refresh (protected if API_KEY set)

## Notes
- Tickers are defined in `config/symbols.json`. If the file is missing or invalid, built-in defaults are used.
- Snapshot saved to `./data/prices.json`. Historical snapshots saved to `./data/history/`.
- Cleanup runs after each refresh. Tune retention with `HISTORY_RETENTION_DAYS` and/or `HISTORY_MAX_FILES`.
- Protect `/refresh` and `/metrics` in production by setting `API_KEY`, or place behind network ACLs.

## Roadmap (optional)
- Add per-endpoint rate limiting (Fastify plugin) if exposing publicly.
- Batch Yahoo symbol queries where possible to reduce request count.
- Pluggable persistence (Timescale/ClickHouse) for long-term time series.
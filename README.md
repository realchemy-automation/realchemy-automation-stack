# Realchemy Automation Stack

Local automation infrastructure running on Mac mini (M4 Pro, 24GB).
Employer work only. Personal projects go in a separate stack.

## Stack

- **N8N** — workflow engine
- **Postgres 16 + pgvector** — shared DB, 4 databases (n8n, leads, mls_mapping, lookups)
- **Qdrant** — vector store (idle until Phase 3/4)
- **OpenWebUI** — prompt-testing UI for native Ollama
- **Ollama** (native, not in Docker) — local LLM runtime with Metal GPU
- **Cloudflared** — tunnel to `n8n.nitinksaini.com`, gated behind `tunnel` profile

## First-time setup

1. `cp .env.example .env` and fill in secrets:
   - `POSTGRES_PASSWORD`: `openssl rand -base64 24`
   - `N8N_ENCRYPTION_KEY`: `openssl rand -hex 32` (**back up in password manager**)
   - `OPENWEBUI_SECRET_KEY`: `openssl rand -hex 32`
   - `CLOUDFLARE_TUNNEL_TOKEN`: from Cloudflare Zero Trust dashboard
   - `ANTHROPIC_API_KEY`: from console.anthropic.com

2. Start stack (without tunnel first, for verification):
   ```
   docker compose up -d
   docker compose ps
   ```

3. Verify Postgres DBs:
   ```
   docker exec -it postgres psql -U automation -d postgres -c "\l"
   ```

4. After tunnel is configured in Cloudflare, start with tunnel:
   ```
   docker compose --profile tunnel up -d
   ```

## Daily operations

```
docker compose ps                         # status
docker compose --profile tunnel up -d     # start (with tunnel)
docker compose --profile tunnel down      # stop everything
docker logs <service> --tail 50           # troubleshoot
```

## What lives where

- `docker-compose.yml` — stack definition (committed)
- `.env` — secrets (gitignored)
- `config/` — code-like config (committed)
- `data/` — runtime state (gitignored, lives on disk only)
- `backups/` — nightly dumps (gitignored)
- `scripts/` — operational scripts

## Known costs of current setup

- Moving `n8n.nitinksaini.com` to an employer-owned domain later requires
  updating every OAuth callback URL and every external webhook registration.
  Track integrations as they're added to minimize that pain.

## Integration registry

As we add external integrations, log them here with their callback URLs:

| Integration | Callback URL | Date added |
|---|---|---|
| _(none yet)_ | | |

#!/bin/bash
# ============================================================================
# Nightly backup for realchemy-automation-stack
#
# What it backs up:
#   1. All Postgres databases (pg_dumpall → single SQL file)
#   2. N8N data volume (workflows, credentials, execution history)
#   3. Qdrant data volume (vector storage — small until Phase 3/4)
#   4. OpenWebUI data volume (chat history, tiny)
#
# What it does NOT back up:
#   - Ollama models (re-downloadable, too large to back up nightly)
#   - Docker images (can be re-pulled)
#   - The .env file (that lives in your password manager, not here)
#
# Retention: keeps last 14 days, deletes older.
#
# Runs nightly via LaunchAgent. Logs to backups/backup.log.
# ============================================================================

set -euo pipefail

STACK_DIR="$HOME/realchemy-automation-stack"
BACKUP_DIR="$STACK_DIR/backups"
LOG_FILE="$BACKUP_DIR/backup.log"
DATE=$(date +%Y-%m-%d_%H%M%S)
KEEP_DAYS=14

# Make sure backup dir exists
mkdir -p "$BACKUP_DIR"

# Log everything (append). All stdout/stderr from here on goes to the log too.
exec >> "$LOG_FILE" 2>&1

echo ""
echo "=========================================="
echo "Backup started: $(date)"
echo "=========================================="

cd "$STACK_DIR"

# ---- 1. Postgres dump ----
# pg_dumpall grabs every database in one shot, including the n8n DB.
# We exec it inside the postgres container so we don't need psql locally.
echo "[1/4] Dumping Postgres..."
if docker exec postgres pg_dumpall -U automation > "$BACKUP_DIR/postgres_${DATE}.sql"; then
  gzip "$BACKUP_DIR/postgres_${DATE}.sql"
  echo "      ✓ postgres_${DATE}.sql.gz"
else
  echo "      ✗ Postgres dump FAILED"
  exit 1
fi

# ---- 2. N8N data volume ----
# N8N's volume contains the encryption key (encrypted_credentials.json is
# encrypted with N8N_ENCRYPTION_KEY from .env). Backup is useless without
# that key — make sure .env's N8N_ENCRYPTION_KEY is in your password manager.
echo "[2/4] Archiving N8N data volume..."
tar -czf "$BACKUP_DIR/n8n_${DATE}.tar.gz" -C "$STACK_DIR/data" n8n
echo "      ✓ n8n_${DATE}.tar.gz"

# ---- 3. Qdrant data volume ----
echo "[3/4] Archiving Qdrant data volume..."
tar -czf "$BACKUP_DIR/qdrant_${DATE}.tar.gz" -C "$STACK_DIR/data" qdrant
echo "      ✓ qdrant_${DATE}.tar.gz"

# ---- 4. OpenWebUI data volume ----
echo "[4/4] Archiving OpenWebUI data volume..."
tar -czf "$BACKUP_DIR/openwebui_${DATE}.tar.gz" -C "$STACK_DIR/data" openwebui
echo "      ✓ openwebui_${DATE}.tar.gz"

# ---- Prune old backups ----
echo "Pruning backups older than $KEEP_DAYS days..."
find "$BACKUP_DIR" -name "postgres_*.sql.gz"  -type f -mtime +$KEEP_DAYS -delete -print || true
find "$BACKUP_DIR" -name "n8n_*.tar.gz"       -type f -mtime +$KEEP_DAYS -delete -print || true
find "$BACKUP_DIR" -name "qdrant_*.tar.gz"    -type f -mtime +$KEEP_DAYS -delete -print || true
find "$BACKUP_DIR" -name "openwebui_*.tar.gz" -type f -mtime +$KEEP_DAYS -delete -print || true

echo "Backup complete: $(date)"
echo "Current backup size: $(du -sh "$BACKUP_DIR" | cut -f1)"

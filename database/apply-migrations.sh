#!/usr/bin/env bash
# VastuSetu — Apply all DDL + seed files against local MySQL.
#
# Usage: ./apply-migrations.sh [environment]
#   environment defaults to "local" (uses docker-compose mysql on localhost:3306)
#
# In production, gateways apply their own migrations via Flyway on startup —
# this script is for local dev convenience only.

set -euo pipefail

ENV="${1:-local}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DDL_DIR="${SCRIPT_DIR}/ddl"
SEED_DIR="${SCRIPT_DIR}/seed"

case "$ENV" in
  local)
    DB_HOST="${DB_HOST:-localhost}"
    DB_PORT="${DB_PORT:-3306}"
    DB_USER="${DB_USER:-root}"
    DB_PASSWORD="${DB_PASSWORD:-vastusetu_root_dev}"
    ;;
  *)
    echo "Unknown environment: $ENV" >&2
    echo "Set DB_HOST, DB_PORT, DB_USER, DB_PASSWORD env vars and re-run with 'local'." >&2
    exit 1
    ;;
esac

if ! command -v mysql >/dev/null 2>&1; then
  echo "ERROR: mysql CLI not found in PATH." >&2
  echo "Install via: brew install mysql-client  (macOS)" >&2
  exit 1
fi

echo "→ Target: ${DB_HOST}:${DB_PORT} as ${DB_USER}"

# Wait for MySQL to be ready (handy when called right after docker compose up)
for i in {1..30}; do
  if mysqladmin ping -h"${DB_HOST}" -P"${DB_PORT}" -u"${DB_USER}" -p"${DB_PASSWORD}" --silent >/dev/null 2>&1; then
    break
  fi
  echo "  waiting for MySQL... ($i/30)"
  sleep 2
done

run_sql() {
  local file="$1"
  echo "→ Applying $(basename "$(dirname "$file")")/$(basename "$file")"
  mysql -h"${DB_HOST}" -P"${DB_PORT}" -u"${DB_USER}" -p"${DB_PASSWORD}" < "$file"
}

# 1. Schemas
run_sql "${DDL_DIR}/00-schemas.sql"

# 2. Per-schema DDL (alphabetical order; cross-schema FKs are forbidden so order doesn't matter)
for schema_dir in "${DDL_DIR}"/vs_*; do
  if [[ -d "$schema_dir" ]]; then
    init_file="${schema_dir}/V1__init.sql"
    if [[ -f "$init_file" ]]; then
      run_sql "$init_file"
    fi
  fi
done

# 3. Seed data
for seed in "${SEED_DIR}"/*.sql; do
  if [[ -f "$seed" ]]; then
    run_sql "$seed"
  fi
done

echo
echo "✓ All migrations + seed applied to ${DB_HOST}:${DB_PORT}"
echo
echo "Verify table counts:"
mysql -h"${DB_HOST}" -P"${DB_PORT}" -u"${DB_USER}" -p"${DB_PASSWORD}" -e \
  "SELECT TABLE_SCHEMA, COUNT(*) AS tables \
   FROM information_schema.TABLES \
   WHERE TABLE_SCHEMA LIKE 'vs\_%' \
   GROUP BY TABLE_SCHEMA \
   ORDER BY TABLE_SCHEMA;"

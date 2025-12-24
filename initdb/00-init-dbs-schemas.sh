#!/usr/bin/env bash
set -euo pipefail

# This script runs ONLY on first initialization (when /var/lib/postgresql/data is empty).
# It can create extra databases, starter schemas, and extensions.
#
# Inputs (all optional except POSTGRES_USER/POSTGRES_DB which are provided by the image):
# - INIT_SCHEMAS:     comma-separated schema names to create in the default database (e.g. "app,audit")
# - INIT_EXTENSIONS:  comma-separated extensions to create in the default database (e.g. "pgcrypto,uuid-ossp")

log() {
  printf '%s\n' "[initdb] $*"
}

trim() {
  # shellcheck disable=SC2001
  echo "$1" | sed -e 's/^ *//' -e 's/ *$//'
}

is_valid_ident() {
  # Postgres unquoted identifier rules (simplified): start with letter/_ then letters/digits/_
  # We enforce this to avoid SQL injection via env vars.
  [[ "$1" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]
}

csv_to_list() {
  local csv="${1:-}"
  csv="$(trim "$csv")"
  if [[ -z "$csv" ]]; then
    return 0
  fi
  # split on comma
  echo "$csv" | tr ',' '\n' | while IFS= read -r item; do
    item="$(trim "$item")"
    [[ -n "$item" ]] && echo "$item"
  done
}

create_schema_if_missing() {
  local db="$1"
  local schema="$2"

  if ! is_valid_ident "$schema"; then
    log "Skipping invalid schema name: '$schema' (db=$db)"
    return 0
  fi

  log "Ensuring schema exists: $db.$schema"
  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$db" <<SQL
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = '${schema}') THEN
    EXECUTE format('CREATE SCHEMA %I AUTHORIZATION %I', '${schema}', current_user);
  END IF;
END
$$;
SQL
}

create_extension_if_missing() {
  local db="$1"
  local ext="$2"

  # Extension names are identifiers too.
  if ! is_valid_ident "$ext"; then
    log "Skipping invalid extension name: '$ext' (db=$db)"
    return 0
  fi

  log "Ensuring extension exists: $db.$ext"
  psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$db" -c "CREATE EXTENSION IF NOT EXISTS \"$ext\";" >/dev/null
}

main() {
  local default_db="${POSTGRES_DB:-}"
  if [[ -z "$default_db" ]]; then
    log "POSTGRES_DB is empty; nothing to initialize."
    return 0
  fi

  log "Default DB: $default_db"
  log "Init schemas: ${INIT_SCHEMAS:-<none>}"
  log "Init extensions: ${INIT_EXTENSIONS:-<none>}"

  # Apply schemas + extensions to the default database only.
  local schema
  local ext
  while IFS= read -r schema; do
    create_schema_if_missing "$default_db" "$schema"
  done < <(csv_to_list "${INIT_SCHEMAS:-}")

  while IFS= read -r ext; do
    create_extension_if_missing "$default_db" "$ext"
  done < <(csv_to_list "${INIT_EXTENSIONS:-}")

  log "Initialization complete."
}

main "$@"

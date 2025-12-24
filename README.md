# PostgreSQL (15–18) via Docker Compose

This repo spins up multiple PostgreSQL versions (15–18) plus pgAdmin for quick local testing.

## Quick start

1. Copy environment template:

- Copy `.env.example` to `.env` and change the passwords.

1. Start containers:

- `docker compose up -d`

1. pgAdmin:

- URL: `http://localhost:8084` (default in `.env.example`)

## Initialization (schemas/extensions)

On **first boot only** (fresh volume), each Postgres container will:

- Create schemas listed in `PGxx_SCHEMAS` (comma-separated)
- Create extensions listed in `PGxx_EXTENSIONS` (comma-separated)

This is implemented in `initdb/00-init-dbs-schemas.sh` mounted to `/docker-entrypoint-initdb.d`.

> Note: init scripts do **not** run again if the database volume already exists.

## Security notes (important for public repos)

- Do **not** commit `.env` (it contains passwords). This repo includes a `.gitignore` for that.
- If you accidentally committed secrets, rotate passwords and consider rewriting git history.
- pgAdmin default credentials in `.env.example` are placeholders; change them.

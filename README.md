> [!WARNING]
> **This repository is archived.** It has been merged into `krizad/docker-compose-pack`. Please use the new repository for updates and issues.

# PostgreSQL (15–18) via Docker Compose

[![Docker](https://img.shields.io/badge/Docker-20.10+-2496ED?logo=docker&logoColor=white)](https://www.docker.com/)
[![Docker Compose](https://img.shields.io/badge/Docker%20Compose-V2-2496ED?logo=docker&logoColor=white)](https://docs.docker.com/compose/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15_16_17_18-336791?logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![pgAdmin](https://img.shields.io/badge/pgAdmin-Latest-4A90E2?logo=postgresql&logoColor=white)](https://www.pgadmin.org/)

A production-ready Docker Compose setup for multiple PostgreSQL versions (15–18) with pgAdmin for database administration.

## ✨ Features

- 🚀 Quick setup with Docker Compose
- 📦 Multiple PostgreSQL versions (15, 16, 17, 18) running simultaneously
- 🗄️ pgAdmin for easy database management
- 📊 Persistent data volumes for each instance
- ⚙️ Automatic restart policies
- 🏥 Health checks for all services
- 📝 Comprehensive documentation
- 🔐 Security best practices
- 🔧 Automatic schema and extension initialization

## 📋 Prerequisites

- Docker Engine 20.10+
- Docker Compose V2
- At least 2GB RAM available for containers
- At least 1 CPU core

## 🚀 Quick Start

### Manual Setup

1. **Clone the repository**

   ```bash
   git clone <your-repository-url>
   cd docker-compose-postgres
   ```

2. **Copy environment template**

   ```bash
   cp .env.example .env
   ```

3. **Edit environment variables** (optional)

   ```bash
   nano .env
   ```

   > Default credentials are safe for local development. Change them for production use.

4. **Start services**

   ```bash
   docker compose up -d
   ```

5. **Access pgAdmin**

   - URL: `http://localhost:8084` (default in `.env.example`)
   - Default credentials (change these):
     - Email: `admin@example.com`
     - Password: `admin`

## 🛠️ Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `PG15_VERSION` | PostgreSQL 15 image tag | `15-alpine` |
| `PG15_PORT` | PostgreSQL 15 port | `5415` |
| `PG15_USER` | PostgreSQL 15 username | `postgres` |
| `PG15_PASS` | PostgreSQL 15 password | `postgres` |
| `PG15_DB` | PostgreSQL 15 initial database | `mydb` |
| `PG15_SCHEMAS` | Comma-separated schemas to create | `` |
| `PG15_EXTENSIONS` | Comma-separated extensions to install | `` |
| `PG16_VERSION` | PostgreSQL 16 image tag | `16-alpine` |
| `PG16_PORT` | PostgreSQL 16 port | `5416` |
| `PG16_USER` | PostgreSQL 16 username | `postgres` |
| `PG16_PASS` | PostgreSQL 16 password | `postgres` |
| `PG16_DB` | PostgreSQL 16 initial database | `mydb` |
| `PG16_SCHEMAS` | Comma-separated schemas to create | `` |
| `PG16_EXTENSIONS` | Comma-separated extensions to install | `` |
| `PG17_VERSION` | PostgreSQL 17 image tag | `17-alpine` |
| `PG17_PORT` | PostgreSQL 17 port | `5417` |
| `PG17_USER` | PostgreSQL 17 username | `postgres` |
| `PG17_PASS` | PostgreSQL 17 password | `postgres` |
| `PG17_DB` | PostgreSQL 17 initial database | `mydb` |
| `PG17_SCHEMAS` | Comma-separated schemas to create | `` |
| `PG17_EXTENSIONS` | Comma-separated extensions to install | `` |
| `PG18_VERSION` | PostgreSQL 18 image tag | `18-alpine` |
| `PG18_PORT` | PostgreSQL 18 port | `5418` |
| `PG18_USER` | PostgreSQL 18 username | `postgres` |
| `PG18_PASS` | PostgreSQL 18 password | `postgres` |
| `PG18_DB` | PostgreSQL 18 initial database | `mydb` |
| `PG18_SCHEMAS` | Comma-separated schemas to create | `` |
| `PG18_EXTENSIONS` | Comma-separated extensions to install | `` |
| `PGADMIN_DEFAULT_EMAIL` | pgAdmin login email | `admin@example.com` |
| `PGADMIN_DEFAULT_PASSWORD` | pgAdmin login password | `admin` |
| `PGADMIN_PORT` | pgAdmin port | `8084` |

### Schema and Extension Initialization

On **first boot only** (fresh volume), each PostgreSQL container will:

- Create schemas listed in `PGxx_SCHEMAS` (comma-separated list)
- Create extensions listed in `PGxx_EXTENSIONS` (comma-separated list)

This is implemented in [initdb/00-init-dbs-schemas.sh](initdb/00-init-dbs-schemas.sh) mounted to `/docker-entrypoint-initdb.d`.

**Example:**
```env
PG15_SCHEMAS=public,analytics,logs
PG15_EXTENSIONS=uuid-ossp,pg_trgm,json
```

> **Note:** Initialization scripts do **not** run again if the database volume already exists. To reinitialize, remove the volume and restart.

## 🔧 Management Commands

### Start services
```bash
docker compose up -d
```

### Stop services
```bash
docker compose down
```

### View logs
```bash
docker compose logs -f                    # All services
docker compose logs -f db_v15             # PostgreSQL 15 only
docker compose logs -f pgadmin            # pgAdmin only
```

### Check service status
```bash
docker compose ps
```

### Restart services
```bash
docker compose restart
```

### Remove all data (⚠️ destructive)
```bash
docker compose down -v
```

## 📊 System Requirements

### Minimum
- 1 CPU core
- 2GB RAM
- 5GB disk space

### Recommended
- 2+ CPU cores
- 4GB+ RAM
- 20GB+ disk space (for large databases)

## 🐳 Persistent Volumes

The setup creates isolated data volumes for each PostgreSQL version:

| Volume | Purpose |
|--------|---------|
| `pg15_data` | PostgreSQL 15 database data |
| `pg16_data` | PostgreSQL 16 database data |
| `pg17_data` | PostgreSQL 17 database data |
| `pg18_data` | PostgreSQL 18 database data |
| `pgadmin_data` | pgAdmin configuration and settings |

Volumes are preserved when using `docker compose down` (only containers are removed).

## 🔐 Security Best Practices

1. **Change default credentials** immediately in `.env`
2. **Use strong passwords** in production environments
3. **Keep credentials in `.env`** (never commit to git)
   - This repo includes `.gitignore` to prevent accidental commits
4. **Use SSL connections** when accessing databases remotely
5. **Restrict network access** in production (use firewall rules)
6. **Regularly update** Docker images:
   ```bash
   docker compose pull
   docker compose up -d
   ```
7. **Limit resource access** by configuring container resource limits
8. **Enable authentication** and use role-based access control

### If you accidentally committed secrets:
1. Rotate all passwords immediately
2. Consider rewriting git history with `git-filter-repo`
3. Review git logs for when credentials were exposed

## 📁 Project Structure

```
docker-compose-postgres/
├── docker-compose.yml          # Main configuration
├── .env.example                # Environment template
├── .env                        # Environment variables (git-ignored)
├── .gitignore                  # Git ignore configuration
├── README.md                   # This file
└── initdb/
    └── 00-init-dbs-schemas.sh  # Database initialization script
```

## 🐛 Troubleshooting

### Services won't start

1. Check logs:
   ```bash
   docker compose logs
   ```

2. Verify system requirements (especially Docker installation)

3. Check if ports are already in use:
   ```bash
   docker compose ps
   ```

### Database connection issues

1. Verify database is healthy:
   ```bash
   docker compose exec db_v15 pg_isready -U postgres
   ```

2. Check environment variables are correctly set:
   ```bash
   docker compose config
   ```

3. Verify network connectivity between containers:
   ```bash
   docker compose exec db_v15 ping pgadmin
   ```

### pgAdmin can't connect to PostgreSQL

1. Ensure all services are healthy:
   ```bash
   docker compose ps
   ```

2. In pgAdmin, register server with:
   - Hostname: `db_v15` (container name, not localhost)
   - Port: `5432` (internal port, not the host port)
   - Username: Value from `PG15_USER` in `.env`
   - Password: Value from `PG15_PASS` in `.env`

3. Double-check environment variables:
   ```bash
   docker compose exec pgadmin env | grep POSTGRES
   ```

### Initialization script didn't run

- Check if volume already exists:
  ```bash
  docker volume ls | grep pg
  ```
- Remove volume and restart:
  ```bash
  docker compose down -v
  docker compose up -d
  ```

### Performance issues

- Monitor resource usage:
  ```bash
  docker stats
  ```

- Increase Docker resource limits in system preferences or `docker-compose.yml`

## 📚 References

- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [pgAdmin Documentation](https://www.pgadmin.org/docs/)

## 🤝 Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## 📝 License

This project is provided as-is for development and testing purposes.

## 🙏 Acknowledgments

- [PostgreSQL](https://www.postgresql.org/) - Powerful open-source database
- [pgAdmin](https://www.pgadmin.org/) - PostgreSQL administration and development platform
- [Docker](https://www.docker.com/) - Containerization platform

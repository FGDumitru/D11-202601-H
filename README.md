# Drupal 11 Docker Blueprint

[![Drupal](https://img.shields.io/badge/Drupal-11-blue)](https://www.drupal.org)
[![PHP](https://img.shields.io/badge/PHP-8.3-purple)](https://php.net)
[![Docker](https://img.shields.io/badge/Docker-Compose-blue)](https://www.docker.com)

A production-ready Docker development environment blueprint for Drupal 11. This setup provides automatic installation, clean git workflow, and everything you need to start building Drupal sites.

## Features

- ✨ **Drupal 11** with PHP 8.3 and Apache
- 🗄️ **MariaDB 11.5** for database
- 🎼 **Composer** managed dependencies with automatic scaffolding
- 📦 **Drush** included for CLI management
- 🔧 **Auto-installation** on first container start
- 📂 **Clean git workflow** - custom code outside Drupal installation
- 🎯 **Shell aliases** for convenient development
- 📚 **Comprehensive documentation**

## Quick Start

```bash
# Clone the repository
git clone https://github.com/FGDumitru/D11-202601-H.git
cd D11-202601-H

# Copy environment file
cp .env.example .env

# Start containers
docker compose up -d

# Wait for installation (~60 seconds), then visit:
# http://localhost:8901
```

That's it! Drupal core is automatically installed. Complete the installation through the web interface.

## Project Structure

```
.
├── composer.json          # Tracked - Root composer configuration
├── composer.lock          # Tracked - Pinned dependency versions
├── docker-compose.yml     # Tracked - Container orchestration
├── docker-entrypoint.sh   # Tracked - Auto-installation script
├── .aliases               # Tracked - Shell aliases
├── modules/custom/        # Tracked - Your custom modules
├── themes/custom/         # Tracked - Your custom themes
├── profiles/custom/       # Tracked - Your custom profiles
├── drupal/                # Gitignored - Generated Drupal installation
└── db_data/               # Gitignored - Database persistence
```

## Usage

### Shell Aliases

Source the aliases for convenient commands:

```bash
source .aliases
```

| Alias | Description |
|-------|-------------|
| `dcup` | Start containers |
| `dcdown` | Stop containers |
| `dclogs` | Follow logs |
| `dcps` | Check status |
| `drush` | Run Drush commands |
| `composer` | Run Composer commands |
| `drushcr` | Clear cache |
| `drupal-shell` | Access container shell |
| `db-shell` | Access database shell |
| `clean-project` | Full reset |

### Adding Modules

```bash
# Contrib module
composer require drupal/module_name
drush en module_name -y
drush cr

# Custom module - create in ./modules/custom/
```

### Drush Commands

```bash
# Site installation
drush site:install standard --yes

# Cache clear
drush cr

# Database updates
drush updb

# Run cron
drush cron
```

## Configuration

### Environment Variables

Copy `.env.example` to `.env` and configure:

| Variable | Default | Description |
|----------|---------|-------------|
| `DRUPAL_DATABASE_HOST` | `db` | Database host |
| `DRUPAL_DATABASE_PORT` | `3306` | Database port |
| `DRUPAL_DATABASE_NAME` | `drupal` | Database name |
| `DRUPAL_DATABASE_USER` | `drupal` | Database user |
| `DRUPAL_DATABASE_PASSWORD` | `drupal_password` | Database password |
| `MYSQL_ROOT_PASSWORD` | `root_password` | MariaDB root password |
| `PHP_MEMORY_LIMIT` | `256M` | PHP memory limit |
| `PHP_UPLOAD_MAX_FILESIZE` | `100M` | Max upload size |

### Ports

- **Drupal**: http://localhost:8901

## Documentation

- **[Architecture Documentation](docs/ARCHITECTURE.md)** - Complete technical details
- **[CLAUDE.md](CLAUDE.md)** - Quick reference guide

## Requirements

- Docker 20.10+
- Docker Compose 2.0+
- 4GB RAM minimum
- 10GB disk space

## Troubleshooting

### Full Reset

```bash
docker compose down
docker run --rm -v "$(pwd)/drupal:/data" alpine sh -c "rm -rf /data/*"
docker run --rm -v "$(pwd)/db_data:/data" alpine sh -c "rm -rf /data/*"
docker compose up -d
```

Or use: `source .aliases` then `clean-project`

### Check Logs

```bash
docker compose logs -f drupal
```

### Check Container Status

```bash
docker compose ps
```

## Development Workflow

1. **Start**: `docker compose up -d`
2. **Develop**: Edit code in `modules/custom/`, `themes/custom/`, etc.
3. **Test**: http://localhost:8901
4. **Commit**: Only custom code is tracked in git
5. **Stop**: `docker compose down`

## What's Tracked in Git

✅ `composer.json` - Dependency declarations
✅ `composer.lock` - Pinned versions
✅ `docker-compose.yml` - Container configuration
✅ `docker-entrypoint.sh` - Auto-installation script
✅ `.aliases` - Shell aliases
✅ `modules/custom/` - Custom modules
✅ `themes/custom/` - Custom themes
✅ `profiles/custom/` - Custom profiles

❌ `drupal/` - Generated Drupal installation
❌ `db_data/` - Database data
❌ `.env` - Environment secrets

## License

GPL-2.0-or-later

## Author

**Florin Dumitru** - [GitHub](https://github.com/FGDumitru)

---

Built with ❤️ for the Drupal community

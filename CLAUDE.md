# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Docker Compose-based Drupal 11 development environment with MariaDB 11.5. The setup features automatic Drupal installation via a custom entrypoint script, with custom code (modules, themes, profiles) managed outside the Drupal installation directory for clean git workflow.

## 📋 Architecture Documentation

**IMPORTANT:** Detailed architecture documentation is maintained in **[`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)**.

**ALWAYS UPDATE `docs/ARCHITECTURE.md` WHEN MAKING ARCHITECTURAL CHANGES.**

The architecture doc contains:
- Complete project structure
- Container configuration details
- Volume mount mappings
- Composer configuration
- Entrypoint logic
- Development workflow
- Troubleshooting guide

## Quick Reference

### Starting the Environment
```bash
docker compose up -d
```

### Stopping the Environment
```bash
docker compose down
```

### Viewing Logs
```bash
docker compose logs -f drupal    # Follow Drupal container logs
docker compose ps                 # Check container status
```

### Accessing Drupal
- URL: http://localhost:8901

### Shell Aliases

Source `.aliases` for convenient commands:
```bash
source .aliases
```

Available aliases:
- `dcup` - Start containers
- `dcdown` - Stop containers
- `dclogs` - Follow logs
- `dcps` - Check status
- `drush` - Run Drush commands inside container
- `composer` - Run Composer inside container
- `drushcr` - Quick cache clear
- `drushupdb` - Run database updates
- `drupal-shell` - Access container shell
- `db-shell` - Access MariaDB shell
- `clean-project` - Full reset (destructive!)

### Running Commands Manually

```bash
# Drush
docker exec drupal11 vendor/bin/drush [command]
docker exec drupal11 vendor/bin/drush cr     # Clear cache
docker exec drupal11 vendor/bin/drush updb   # Run database updates

# Composer
docker exec drupal11 composer require drupal/module_name
```

### Environment Configuration

Copy `.env.example` to `.env`:
```bash
cp .env.example .env
```

Key variables (in `.env`):
- `DRUPAL_DATABASE_HOST` - Database host (default: `db`)
- `DRUPAL_DATABASE_PORT` - Database port (default: `3306`)
- `DRUPAL_DATABASE_NAME` - Database name (default: `drupal`)
- `DRUPAL_DATABASE_USER` - Database user (default: `drupal`)
- `DRUPAL_DATABASE_PASSWORD` - Database password (default: `drupal_password`)
- `MYSQL_ROOT_PASSWORD` - MariaDB root password

## Key Architecture Points

### Tracked in Git
- `composer.json` - Dependency declarations
- `composer.lock` - Pinned versions
- `docker-compose.yml` - Container configuration
- `docker-entrypoint.sh` - Auto-installation script
- `drupal-apache.conf` - Apache configuration
- `.aliases` - Shell aliases
- `modules/custom/` - Custom modules
- `themes/custom/` - Custom themes
- `profiles/custom/` - Custom profiles

### Ignored by Git
- `drupal/` - Entire generated Drupal installation
- `db_data/` - Database persistence
- `.env` - Environment secrets

### Volume Mounts

| Host Path | Container Path | Purpose |
|-----------|----------------|---------|
| `./composer.json` | `/opt/drupal/composer.json` | Root composer config |
| `./composer.lock` | `/opt/drupal/composer.lock` | Composer lock file |
| `./modules/custom` | `/opt/drupal/web/modules/custom` | Custom modules |
| `./themes/custom` | `/opt/drupal/web/themes/custom` | Custom themes |
| `./profiles/custom` | `/opt/drupal/web/profiles/custom` | Custom profiles |
| `./drupal` | `/opt/drupal` | Drupal installation |
| `./db_data` | `/var/lib/mysql` | Database data |

## Automatic Installation Process

The `docker-entrypoint.sh` script runs on container start:

1. Checks if Drupal core is installed (`web/core/install.php`)
2. If not found:
   - Runs `composer install` or `composer update`
   - Scaffolds Drupal files to `web/`
3. Starts Apache

**Note:** Site installation (database tables, settings.php) is NOT automatic. Install via:
- Web interface: http://localhost:8901
- Drush: `drush site:install standard --yes`

## Troubleshooting Quick Guide

### Full Reset (Destructive!)
```bash
docker compose down
docker run --rm -v "$(pwd)/drupal:/data" alpine sh -c "rm -rf /data/*"
docker run --rm -v "$(pwd)/db_data:/data" alpine sh -c "rm -rf /data/*"
docker compose up -d
```

Or use: `source .aliases` then `clean-project`

### composer.lock Becomes a Directory
```bash
rm -rf composer.lock
echo '{}' > composer.lock
docker compose restart drupal
```

### Check What's Wrong
```bash
docker compose logs drupal    # Check for errors
docker compose ps             # Check container status
```

## Development Workflow

1. **Start:** `docker compose up -d`
2. **Install Drupal:** Visit http://localhost:8901 or run `drush site:install`
3. **Develop:** Edit code in `modules/custom/`, `themes/custom/`, etc.
4. **Add Modules:** `composer require drupal/module_name`
5. **Clear Cache:** `drush cr`
6. **Stop:** `docker compose down`

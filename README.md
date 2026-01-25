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

# Wait for automatic installation (~60-90 seconds)
# Drupal is fully installed and ready to use!
# Visit: http://localhost:8901
# Admin credentials: admin / admin
```

**Note:** Drupal is now fully installed automatically. No manual installation required!

## Project Structure

```
.
├── composer.json          # Tracked - Root composer configuration
├── docker-compose.yml     # Tracked - Container orchestration
├── docker-entrypoint.sh   # Tracked - Auto-installation script
├── .aliases               # Tracked - Shell aliases
├── .gitignore             # Tracked - Git ignore rules
├── modules/
│   └── custom/            # Tracked - Your custom modules go here
├── themes/
│   └── custom/            # Tracked - Your custom themes go here
├── profiles/
│   └── custom/            # Tracked - Your custom profiles go here
├── drupal/                # Gitignored - Generated Drupal installation
├── db_data/               # Gitignored - Database persistence
└── vendor/                # Gitignored - Composer dependencies
```

## Developer Guide

### Custom Code Locations

All custom code should be placed in the respective `custom/` directories:

| Directory | Purpose | Example |
|-----------|---------|---------|
| `modules/custom/` | Custom modules | `modules/custom/my_module/` |
| `themes/custom/` | Custom themes | `themes/custom/my_theme/` |
| `profiles/custom/` | Custom installation profiles | `profiles/custom/my_profile/` |

These directories are automatically mounted into the Drupal container at:
- `/opt/drupal/web/modules/custom`
- `/opt/drupal/web/themes/custom`
- `/opt/drupal/web/profiles/custom`

### Creating a Custom Module

```bash
# 1. Create the module directory
mkdir -p modules/custom/my_module

# 2. Create the info file (Drupal 11 uses .info.yml)
cat > modules/custom/my_module/my_module.info.yml << 'EOF'
name: 'My Custom Module'
type: module
description: 'A custom module for my project'
core_version_requirement: ^11
package: Custom
EOF

# 3. Create a .module file for hooks
touch modules/custom/my_module/my_module.module

# 4. Enable the module
drush en my_module -y

# 5. Clear cache
drush cr
```

### Creating a Custom Theme

```bash
# 1. Create the theme directory
mkdir -p themes/custom/my_theme

# 2. Create the info file
cat > themes/custom/my_theme/my_theme.info.yml << 'EOF'
name: 'My Custom Theme'
type: theme
description: 'A custom theme for my project'
core_version_requirement: ^11
base theme: false
regions:
  header: Header
  content: Content
  footer: Footer
EOF

# 3. Create necessary directories
mkdir -p themes/custom/my_theme/templates

# 4. Enable and set as default
drush theme:enable my_theme
drush config:set system.theme default my_theme
drush cr
```

### Adding Contrib Modules

```bash
# Add a contrib module via Composer
composer require drupal/devel

# Enable the module
drush en devel -y

# Clear cache
drush cr
```

### Development Workflow

1. **Start containers**
   ```bash
   docker compose up -d
   ```

2. **Enable aliases for convenience**
   ```bash
   source .aliases
   ```

3. **Create/Edit code**
   - Edit files in `modules/custom/`, `themes/custom/`, or `profiles/custom/`
   - Changes are reflected immediately (no rebuild needed)

4. **Clear cache**
   ```bash
   drush cr
   ```

5. **Check logs if needed**
   ```bash
   docker compose logs -f drupal
   ```

### Database Management

```bash
# Export database
docker exec drupal_db mariadb-dump -u drupal -pdrupal_password drupal > backup.sql

# Import database
docker exec -i drupal_db mariadb -u drupal -pdrupal_password drupal < backup.sql

# Access database shell
db-shell
```

### File Permissions

Files created inside the container are owned by root (container user). To fix permissions on Mac/Linux:

```bash
# Fix ownership of custom code directories
sudo chown -R $USER:$USER modules/ themes/ profiles/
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
| `clean-project` | Full reset (prompts for confirmation) |
| `clean-project -y` | Full reset (no confirmation) |

### Common Drush Commands

```bash
# Cache clear
drush cr

# Database updates
drush updb

# Run cron
drush cron

# Enable/disable modules
drush en module_name -y
drush un module_name -y

# List modules
drush pm:list

# Watchdog logs
drush ws --tail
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
✅ `composer.lock` - Pinned dependency versions (for reproducibility)
✅ `docker-compose.yml` - Container configuration
✅ `docker-entrypoint.sh` - Auto-installation script
✅ `.aliases` - Shell aliases
✅ `.gitignore` - Git ignore rules
✅ `README.md` - This documentation
✅ `CLAUDE.md` - Claude Code guide
✅ `docs/` - Architecture documentation
✅ `modules/custom/` - Custom modules
✅ `themes/custom/` - Custom themes
✅ `profiles/custom/` - Custom profiles

❌ `vendor/` - Generated dependencies
❌ `drupal/` - Generated Drupal installation
❌ `db_data/` - Database persistence
❌ `.env` - Environment secrets

## Default Credentials

After automatic installation:

| Account | Username | Password |
|---------|----------|----------|
| Admin | `admin` | `admin` |

**Important:** Change the admin password after first login!

## License

GPL-2.0-or-later

## Author

**Florin Dumitru** - [GitHub](https://github.com/FGDumitru)

---

Built with ❤️ for the Drupal community

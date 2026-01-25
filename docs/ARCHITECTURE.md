# Architecture Documentation

**Last Updated:** 2026-01-25

## Overview

This is a Docker Compose-based Drupal 11 development environment with MariaDB 11.5. The setup features automatic Drupal installation via a custom entrypoint script, with custom code (modules, themes, profiles) managed outside the Drupal installation directory for clean git workflow.

## Project Structure

```
./
├── composer.json          # Tracked - Root composer configuration
├── composer.lock          # Tracked - Pinned dependency versions
├── docker-compose.yml     # Tracked - Container orchestration
├── docker-entrypoint.sh   # Tracked - Auto-installation script
├── drupal-apache.conf     # Tracked - Apache virtual host config
├── .aliases               # Tracked - Shell aliases for development
├── .env                   # Gitignored - Environment variables (copy from .env.example)
├── .gitignore             # Tracked - Git ignore rules
├── modules/
│   └── custom/            # Tracked - Custom modules (mounted into web/modules/custom)
├── themes/
│   └── custom/            # Tracked - Custom themes (mounted into web/themes/custom)
├── profiles/
│   └── custom/            # Tracked - Custom profiles (mounted into web/profiles/custom)
├── db_data/               # Gitignored - MariaDB data persistence
├── drupal/                # Gitignored - Generated Drupal installation
│   ├── vendor/            # Composer dependencies (generated)
│   └── web/               # Drupal web root (generated)
│       ├── core/          # Drupal core (scaffolded from vendor/drupal/core)
│       ├── modules/
│       │   ├── contrib/   # Contrib modules (generated)
│       │   └── custom/    # Custom modules (mounted from ./modules/custom)
│       ├── themes/
│       │   ├── contrib/   # Contrib themes (generated)
│       │   └── custom/    # Custom themes (mounted from ./themes/custom)
│       ├── profiles/
│       │   ├── contrib/   # Contrib profiles (generated)
│       │   └── custom/    # Custom profiles (mounted from ./profiles/custom)
│       ├── sites/         # Site configuration and files
│       │   └── default/
│       │       ├── settings.php  # Generated during site install
│       │       └── files/        # Public files directory
│       └── ...
└── docs/
    └── ARCHITECTURE.md    # This file
```

## Container Architecture

### Services

#### 1. Drupal Container (`drupal`)

**Image:** `drupal:11-php8.3-apache`

**Ports:** `8901:80`

**Environment Variables:**
- `DRUPAL_DATABASE_HOST` - Database host (default: `db`)
- `DRUPAL_DATABASE_PORT` - Database port (default: `3306`)
- `DRUPAL_DATABASE_NAME` - Database name (default: `drupal`)
- `DRUPAL_DATABASE_USER` - Database user (default: `drupal`)
- `DRUPAL_DATABASE_PASSWORD` - Database password (default: `drupal_password`)
- `PHP_MEMORY_LIMIT` - PHP memory limit (default: `256M`)
- `PHP_UPLOAD_MAX_FILESIZE` - Max upload size (default: `100M`)
- `PHP_POST_MAX_SIZE` - Max POST size (default: `100M`)

**Volume Mounts:**
| Host Path | Container Path | Purpose |
|-----------|----------------|---------|
| `./docker-entrypoint.sh` | `/docker-entrypoint.sh:ro` | Custom entrypoint script |
| `./drupal-apache.conf` | `/etc/apache2/sites-available/000-default.conf:ro` | Apache configuration |
| `./drupal` | `/opt/drupal` | Drupal installation (persistent) |
| `./composer.json` | `/opt/drupal/composer.json` | Root composer config (tracked in git) |
| `./composer.lock` | `/opt/drupal/composer.lock` | Composer lock file (tracked in git) |
| `./modules/custom` | `/opt/drupal/web/modules/custom` | Custom modules (tracked in git) |
| `./themes/custom` | `/opt/drupal/web/themes/custom` | Custom themes (tracked in git) |
| `./profiles/custom` | `/opt/drupal/web/profiles/custom` | Custom profiles (tracked in git) |
| `composer_cache` | `/root/.composer/cache` | Composer cache (named volume) |

**Healthcheck:** Waits for `db` container to be healthy

#### 2. Database Container (`db`)

**Image:** `mariadb:11.5`

**Environment Variables:**
- `MYSQL_ROOT_PASSWORD` - MariaDB root password
- `MYSQL_DATABASE` - Set to `$DRUPAL_DATABASE_NAME`
- `MYSQL_USER` - Set to `$DRUPAL_DATABASE_USER`
- `MYSQL_PASSWORD` - Set to `$DRUPAL_DATABASE_PASSWORD`

**Volume Mounts:**
| Host Path | Container Path | Purpose |
|-----------|----------------|---------|
| `./db_data` | `/var/lib/mysql` | Database data persistence |

**Healthcheck:** Uses MariaDB's built-in healthcheck to ensure database is ready

## Composer Configuration

### Root `composer.json`

The root `composer.json` is based on the official [drupal/recommended-project](https://github.com/drupal/recommended-project/blob/11.x/composer.json) template for Drupal 11.

**Key Packages:**
- `composer/installers` - Handles installation paths for Drupal packages
- `drupal/core-composer-scaffold` - Scaffolds Drupal files (index.php, .htaccess, etc.)
- `drupal/core-recipe-unpack` - Unpacks recipe dependencies (new in Drupal 11)
- `drupal/core-project-message` - Post-install message
- `drupal/core-recommended` - Metapackage for Drupal core dependencies

**Dev Dependencies:**
- `drupal/core-dev` - Development tools (includes Drush, PHPStan, etc.)

**Scaffold Configuration:**
```json
"drupal-scaffold": {
    "locations": {
        "web-root": "web/"
    }
}
```

**Installer Paths:**
```json
"installer-paths": {
    "web/core": ["type:drupal-core"],
    "web/libraries/{$name}": ["type:drupal-library"],
    "web/modules/contrib/{$name}": ["type:drupal-module"],
    "web/profiles/contrib/{$name}": ["type:drupal-profile"],
    "web/themes/contrib/{$name}": ["type:drupal-theme"],
    "drush/Commands/contrib/{$name}": ["type:drupal-drush"],
    "web/modules/custom/{$name}": ["type:drupal-custom-module"],
    "web/profiles/custom/{$name}": ["type:drupal-custom-profile"],
    "web/themes/custom/{$name}": ["type:drupal-custom-theme"],
    "recipes/{$name}": ["type:drupal-recipe"]
}
```

## Entrypoint Logic

The `docker-entrypoint.sh` script runs on container start:

1. **Display Environment Variables** - Shows database connection info for debugging

2. **Change to Project Root** - `cd /opt/drupal`

3. **Add Composer Bin to PATH** - Makes vendor binaries available

4. **Check if Drupal Core is Installed**
   - Checks for `/opt/drupal/web/core/install.php`
   - If not found:
     - If `composer.lock` exists and is non-empty: runs `composer install`
     - Otherwise: runs `composer update`
   - This installs core, scaffolds files, and sets up the directory structure

5. **Start Apache** - Executes `apache2-foreground`

**Note:** Site installation (creating settings.php, database tables) is NOT automatic. Users must install via:
- Web interface: http://localhost:8901
- Drush: `drush site:install standard --yes`

## Apache Configuration

The `drupal-apache.conf` file is minimal:

```apache
<VirtualHost *:80>
    DocumentRoot /opt/drupal/web

    <Directory /opt/drupal/web>
        Options FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog /proc/self/fd/2
    CustomLog /proc/self/fd/1 combined
</VirtualHost>
```

**Key Points:**
- `DocumentRoot` is `/opt/drupal/web` (Drupal's web root)
- `AllowOverride All` allows Drupal's `.htaccess` to handle rewrites
- Logs go to stdout/stderr for Docker log collection

## Development Workflow

### Initial Setup

1. **Copy Environment File:**
   ```bash
   cp .env.example .env
   # Edit .env if needed (defaults are usually fine)
   ```

2. **Start Containers:**
   ```bash
   docker compose up -d
   ```

3. **Wait for Installation:**
   - Composer installs dependencies (~60 seconds)
   - Check logs: `docker compose logs -f drupal`

4. **Install Drupal:**
   - Via web: http://localhost:8901
   - Via Drush: `source .aliases && drush site:install standard --yes`

### Daily Development

**Source Aliases:**
```bash
source .aliases
# Or add to ~/.bashrc:
echo "source $(pwd)/.aliases" >> ~/.bashrc
```

**Common Commands:**
```bash
dcup              # docker compose up -d
dcdown            # docker compose down
dclogs            # docker compose logs -f drupal
drush status      # Run Drush commands
drush cr          # Clear cache
composer require drupal/module_name  # Add a module
```

### Adding Modules/Themes

```bash
# Contrib module
composer require drupal/module_name
drush en module_name -y
drush cr

# Custom module - create in ./modules/custom/
# It will be immediately available in the container
```

### Git Workflow

**Tracked Files:**
- `composer.json` - Dependency declarations
- `composer.lock` - Pinned versions
- `docker-compose.yml` - Container configuration
- `docker-entrypoint.sh` - Auto-installation script
- `drupal-apache.conf` - Apache config
- `.aliases` - Shell aliases
- `modules/custom/` - Custom modules
- `themes/custom/` - Custom themes
- `profiles/custom/` - Custom profiles

**Ignored Files:**
- `drupal/` - Entire generated Drupal installation
- `db_data/` - Database data
- `.env` - Environment secrets

## Troubleshooting

### Container Won't Start

```bash
# Check logs
docker compose logs drupal

# Check container status
docker compose ps
```

### Database Connection Issues

1. Verify `.env` file exists
2. Check database container is healthy: `docker compose ps`
3. Verify environment variables match between services

### "Directory Not Empty" or Permission Issues

```bash
# Reset everything (destructive!)
docker compose down
docker run --rm -v "$(pwd)/drupal:/data" alpine sh -c "rm -rf /data/*"
docker run --rm -v "$(pwd)/db_data:/data" alpine sh -c "rm -rf /data/*"
docker compose up -d
```

### composer.lock Becomes a Directory

This happens when Docker mounts a file that doesn't exist. Fix:

```bash
rm -rf composer.lock
echo '{}' > composer.lock
docker compose restart drupal
```

### Composer Lock File Outdated

If you modify `composer.json` and get warnings about outdated lock file:

```bash
rm composer.lock
echo '{}' > composer.lock
docker compose restart drupal
```

### Scaffold Files Missing (web/core/)

This is fixed by using the correct `composer.json` with:
- `composer/installers` package
- `drupal/core-recipe-unpack` package
- `web/core` in `installer-paths`

### Apache Redirect Loop

Ensure `drupal-apache.conf` uses `AllowOverride All` so Drupal's `.htaccess` works correctly.

## Important Notes

### Why Custom Code Outside `drupal/`?

By mounting `modules/custom`, `themes/custom`, and `profiles/custom` from the project root:
1. **Clean Git History** - Only track your code, not generated files
2. **Easy Resets** - Delete `drupal/` anytime and rebuild
3. **Team Collaboration** - Everyone works with the same structure

### Why Mount composer.json and composer.lock?

These files are mounted separately so:
1. **Version Control** - Track dependencies in git
2. **Reproducible Builds** - `composer.lock` ensures identical installs
3. **Easy Updates** - Edit at root, rebuild container

### Entrypoint Design Choices

1. **No Auto Site Install** - Requires explicit action (web or Drush)
   - Avoids accidental data loss
   - Allows configuration before install

2. **Uses composer install vs update**
   - `composer install` - If lock file exists (fast, reproducible)
   - `composer update` - If no lock file (initial setup)

## Change Log

| Date | Change | Description |
|------|--------|-------------|
| 2026-01-25 | Initial | Documented architecture based on official drupal/recommended-project template |
| 2026-01-25 | Fix | Fixed composer.json to include `composer/installers` and `drupal/core-recipe-unpack` for proper scaffolding |

#!/bin/bash
set -e

# Display environment variables for debugging
echo "=== Environment Variables ==="
echo "DRUPAL_DATABASE_HOST=${DRUPAL_DATABASE_HOST:-<not set>}"
echo "DRUPAL_DATABASE_PORT=${DRUPAL_DATABASE_PORT:-<not set>}"
echo "DRUPAL_DATABASE_NAME=${DRUPAL_DATABASE_NAME:-<not set>}"
echo "DRUPAL_DATABASE_USER=${DRUPAL_DATABASE_USER:-<not set>}"
echo "DRUPAL_DATABASE_PASSWORD=${DRUPAL_DATABASE_PASSWORD:-<not set>}"
echo "============================"

# Change to the Drupal project root (/opt/drupal)
cd /opt/drupal

# Use composer files from host-source (project root)
# This works around Mac Docker Desktop issues with file-over-directory mounts
export COMPOSER="/host-source/composer.json"
export COMPOSER_HOME="/opt/drupal/.composer"

# Add composer bin to PATH for this session
export PATH="/opt/drupal/vendor/bin:$PATH"

# Database is ready (ensured by docker-compose healthcheck)
echo "Database should be ready via healthcheck..."

# Check if Drupal core is properly installed
if [ ! -f /opt/drupal/web/core/install.php ]; then
    echo "Drupal core not found. Installing dependencies..."

    # Use composer update for fresh install, composer install if lock file exists
    if [ -f /host-source/composer.lock ] && [ -s /host-source/composer.lock ]; then
        echo "Using composer install (lock file exists)..."
        # If composer install fails due to lock file issues, fall back to composer update
        if ! composer install --no-interaction 2>&1; then
            echo "Composer install failed, running composer update instead..."
            composer update --no-interaction
        fi
    else
        echo "Using composer update (no lock file)..."
        composer update --no-interaction
    fi

    echo "Drupal core installed!"
    echo "Project root: /opt/drupal"
    echo "Web root: /opt/drupal/web"
else
    echo "Drupal core is installed."

    # Ensure composer dependencies are up to date
    composer install --no-interaction || true
fi

# Check if Drupal site is installed (has settings.php with database config)
if [ ! -f /opt/drupal/web/sites/default/settings.php ] || ! grep -q "databases" /opt/drupal/web/sites/default/settings.php 2>/dev/null; then
    echo "Drupal site not installed. Installing site..."

    # Wait for database to be ready
    echo "Waiting for database connection..."
    until php -r "try { new PDO('mysql:host=${DRUPAL_DATABASE_HOST:-db};port=${DRUPAL_DATABASE_PORT:-3306}', '${DRUPAL_DATABASE_USER:-drupal}', '${DRUPAL_DATABASE_PASSWORD:-drupal_password}'); echo 'OK'; } catch(Exception \$e) { echo 'FAIL'; }" | grep -q OK 2>/dev/null; do
        echo "Database not ready yet, waiting..."
        sleep 3
    done
    echo "Database is ready!"

    # Install Drupal site using Drush
    echo "Installing Drupal site with standard profile..."
    /opt/drupal/vendor/bin/drush site:install standard \
        --yes \
        --root=/opt/drupal/web \
        --db-url="mysql://${DRUPAL_DATABASE_USER:-drupal}:${DRUPAL_DATABASE_PASSWORD:-drupal_password}@${DRUPAL_DATABASE_HOST:-db}:${DRUPAL_DATABASE_PORT:-3306}/${DRUPAL_DATABASE_NAME:-drupal}" \
        --site-name="Drupal 11 Dev" \
        --account-name=admin \
        --account-pass=admin \
        --account-mail=admin@example.com \
        || {
        echo "Drush site install failed or already installed. Continuing..."
    }

    echo "Drupal site installed!"
    echo "Login: admin / admin"
else
    echo "Drupal site is already installed."
fi

# Execute the original entrypoint (Apache)
echo "Starting Apache..."
exec apache2-foreground "$@"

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

# Add composer bin to PATH for this session
export PATH="/opt/drupal/vendor/bin:$PATH"

# Database is ready (ensured by docker-compose healthcheck)
echo "Database should be ready via healthcheck..."

# Check if Drupal core is properly installed
if [ ! -f /opt/drupal/web/core/install.php ]; then
    echo "Drupal core not found. Installing dependencies..."

    # Use composer update for fresh install, composer install if lock file exists
    if [ -f /opt/drupal/composer.lock ] && [ -s /opt/drupal/composer.lock ]; then
        echo "Using composer install (lock file exists)..."
        composer install --no-interaction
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

# Execute the original entrypoint (Apache)
echo "Starting Apache..."
exec apache2-foreground "$@"

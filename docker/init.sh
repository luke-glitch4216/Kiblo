#!/bin/sh
# Creates the Laravel + Filament + Pest project inside the repo. Run once: docker compose run --rm app sh docker/init.sh
set -eu

cd /var/www/html

if [ -f artisan ]; then
  echo "Laravel is already installed: nothing to do."
  exit 0
fi

echo "==> Creating the Laravel project in a temporary folder"
rm -rf /tmp/app
composer create-project laravel/laravel /tmp/app --prefer-dist --no-interaction

echo "==> Copio i file nel repo senza sovrascrivere README, LICENSE, e docs"
cp -Rn /tmp/app/. /var/www/html/
rm -rf /tmp/app

echo "==> Configuring .env and .env.example for the MySQL container"
for f in .env .env.example; do
  sed -i -E \
    -e 's/^DB_CONNECTION=.*/DB_CONNECTION=mysql/' \
    -e 's/^#? *DB_HOST=.*/DB_HOST=db/' \
    -e 's/^#? *DB_PORT=.*/DB_PORT=3306/' \
    -e 's/^#? *DB_DATABASE=.*/DB_DATABASE=portale/' \
    -e 's/^#? *DB_USERNAME=.*/DB_USERNAME=portale/' \
    -e 's/^#? *DB_PASSWORD=.*/DB_PASSWORD=secret/' \
    "$f"
done
rm -f database/database.sqlite

echo "==> Installing Filament (admin panel)"
composer require filament/filament --no-interaction
php artisan filament:install --panels --no-interaction

echo "==> Installing Pest"
composer require pestphp/pest pestphp/pest-plugin-laravel --dev --with-all-dependencies --no-interaction
./vendor/bin/pest --init </dev/null || true

echo "==> Done. Next: docker compose up -d, then migrate and make:filament-user (see README)"

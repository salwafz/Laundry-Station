#!/bin/sh
set -e

cd /var/www/html

mkdir -p \
    storage/app/public \
    storage/framework/cache/data \
    storage/framework/sessions \
    storage/framework/views \
    storage/logs \
    bootstrap/cache

chown -R www-data:www-data storage bootstrap/cache
chmod -R 775 storage bootstrap/cache

if [ ! -L public/storage ]; then
    php artisan storage:link --no-interaction || true
fi

if [ -n "${DB_HOST:-}" ] && [ "${DB_CONNECTION:-mysql}" = "mysql" ]; then
    echo "Menunggu koneksi MySQL (${DB_HOST}:${DB_PORT:-3306})..."
    i=0
    until php -r '
        $host = getenv("DB_HOST");
        $port = getenv("DB_PORT") ?: "3306";
        $db   = getenv("DB_DATABASE");
        $user = getenv("DB_USERNAME");
        $pass = getenv("DB_PASSWORD");
        try {
            new PDO("mysql:host={$host};port={$port};dbname={$db}", $user, $pass, [PDO::ATTR_TIMEOUT => 3]);
            exit(0);
        } catch (Throwable $e) {
            exit(1);
        }
    '; do
        i=$((i + 1))
        if [ "$i" -ge 30 ]; then
            echo "MySQL tidak merespons setelah 30 percobaan."
            exit 1
        fi
        sleep 2
    done
fi

if [ "${RUN_MIGRATIONS:-false}" = "true" ]; then
    echo "Menjalankan migrasi database..."
    php artisan migrate --force --no-interaction
fi

if [ "${RUN_SEEDERS:-false}" = "true" ]; then
    echo "Menjalankan seeder database..."
    php artisan db:seed --force --no-interaction
fi

exec "$@"

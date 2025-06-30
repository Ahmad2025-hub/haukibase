#!/bin/bash
set -e

echo "=== Running custom migrations ==="

if [ -d "/docker-entrypoint-initdb.d/user-migrations" ]; then
    for file in /docker-entrypoint-initdb.d/user-migrations/*.sql; do
        if [ -f "$file" ]; then
            echo "Executing migration: $(basename "$file")"
            psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" < "$file"
        fi
    done
    echo "=== All migrations completed ==="
else
    echo "No migrations folder found, skipping..."
fi

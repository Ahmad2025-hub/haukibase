#!/bin/bash
set -e

echo "=== Running custom migrations ==="

POSTGRES_USER=${POSTGRES_USER:-postgres}
POSTGRES_DB=${POSTGRES_DB:-postgres}

if [ -d "/opt/migrations" ]; then
    echo "Found migrations directory at /opt/migrations"

    for file in /opt/migrations/*.sql; do
        if [ -f "$file" ]; then
            echo "Executing migration: $(basename "$file")"
            if psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" < "$file"; then
                echo "✓ Successfully executed: $(basename "$file")"
            else
                echo "✗ Failed to execute: $(basename "$file")"
                exit 1
            fi
        fi
    done
    echo "=== All migrations completed successfully ==="
else
    echo "No migrations directory found at /opt/migrations, skipping..."
fi

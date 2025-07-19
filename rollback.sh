#!/bin/bash
# HauKIBase Rollback Script
set -euo pipefail

echo "=== HauKIbase Rollback gestartet ==="
cd /opt/haukibase

echo "Stoppe aktuelle Container..."
docker compose down

echo "Kehre zum letzten funktionierenden Commit zurück..."
git reset --hard HEAD~1

echo "Aktualisiere Dependencies..."
npm ci

echo "Baue die vorherige Version..."
npm run build

echo "Starte Container mit vorheriger Version..."
docker compose -f docker-compose.yaml up -d --build

echo "Warte auf Healthcheck..."
HAUKIBASE_CONTAINER=$(docker compose -f docker-compose.yaml ps -q haukibase-app)

for i in {1..30}; do
    status=$(docker inspect --format="{{.State.Health.Status}}" "$HAUKIBASE_CONTAINER" 2>/dev/null || echo "none")
    echo "Rollback Healthcheck-Status: $status"
    
    if [ "$status" = "healthy" ]; then
        echo "HauKIbase Rollback erfolgreich - Backend ist healthy"
        break
    elif [ "$status" = "unhealthy" ]; then
        echo "HauKIbase Rollback fehlgeschlagen - Backend ist unhealthy"
        docker logs "$HAUKIBASE_CONTAINER"
        exit 1
    fi
    sleep 4
done

if [ "$status" != "healthy" ]; then
    echo "Rollback Healthcheck timed out"
    exit 1
fi

echo "Bereinige Container..."
docker container prune -f
docker image prune -f

echo "=== HauKIbase Rollback erfolgreich abgeschlossen ==="
echo "Anwendung läuft wieder auf vorheriger Version"
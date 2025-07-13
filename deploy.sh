#!/bin/bash
# HauKIBase Deployment Script
set -euo pipefail

echo "=== HauKIbase Deployment gestartet ==="
cd "/opt/haukibase"

echo "Bereinige alte Container..."
docker compose down

echo "Installiere Node.js Dependencies..."
npm ci

echo "Baue die Anwendung..."
npm run build

echo "Starte neue Container..."
docker compose -f docker-compose.yaml up -d --build

echo "Warte auf Healthcheck..."
HAUKIBASE_CONTAINER=$(docker compose -f docker-compose.yaml ps -q haukibase-app)

for i in {1..30}; do
    status=$(docker inspect --format="{{.State.Health.Status}}" "$HAUKIBASE_CONTAINER" 2>/dev/null || echo "none")
    echo "Healthcheck-Status: $status"
    
    if [ "$status" = "healthy" ]; then
        echo "HauKIbase Backend ist healthy"
        break
    elif [ "$status" = "unhealthy" ]; then
        echo "HauKIbase Backend ist unhealthy"
        docker logs "$HAUKIBASE_CONTAINER"
        exit 1
    fi
    sleep 4
done

if [ "$status" != "healthy" ]; then
    echo "Healthcheck timed out"
    exit 1
fi

echo "Teste Supabase Verbindung..."
curl -f "${SUPABASE_URL}/rest/v1/" -H "apikey: ${SUPABASE_ANON_KEY}" || {
    echo "Supabase Verbindung fehlgeschlagen"
    exit 1
}

echo "Lösche nicht verwendete Container/Images..."
docker container prune -f
docker image prune -f

echo "=== HauKIbase Deployment erfolgreich abgeschlossen ==="
echo "Anwendung läuft auf: http://localhost:3000"
echo "Supabase Dashboard: ${SUPABASE_URL}"
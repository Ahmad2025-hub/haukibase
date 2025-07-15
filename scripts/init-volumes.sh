#!/bin/bash
set -e

echo "Initializing Supabase volumes..."

SUPABASE_BASE="https://raw.githubusercontent.com/supabase/supabase/master/docker/volumes"

# create directories for rebuild of volumes
echo "Creating directories..."
mkdir -p volumes/db volumes/api volumes/storage volumes/functions volumes/logs volumes/pooler

download_file() {
    local path="$1"
    local filename="$2"
    local url="${SUPABASE_BASE}/${path}/${filename}"
    local output_path="volumes/${path}/${filename}"
    
    if [ -f "$output_path" ]; then
        echo "  ✓ $filename (already exists)"
        return 0
    fi
    
    echo "Downloading $filename..."
    if curl -fsSL -o "$output_path" "$url"; then
        echo "  ✓ $filename downloaded"
    else
        echo "Failed to download $filename"
        return 1
    fi
}

echo "Downloading Supabase core files..."

download_file "db" "jwt.sql"
download_file "db" "realtime.sql"
download_file "db" "roles.sql"
download_file "db" "webhooks.sql"
download_file "db" "_supabase.sql"
download_file "db" "logs.sql"
download_file "db" "pooler.sql"

download_file "api" "kong.yml"

echo "Downloading vector.yml..."
if [ ! -f "volumes/logs/vector.yml" ]; then
    curl -fsSL -o "volumes/logs/vector.yml" "https://raw.githubusercontent.com/supabase/supabase/master/docker/volumes/logs/vector.yml" && echo "  ✓ vector.yml" || echo "Failed: vector.yml"
fi

echo "Downloading pooler.exs..."
if [ ! -f "volumes/pooler/pooler.exs" ]; then
    curl -fsSL -o "volumes/pooler/pooler.exs" "https://raw.githubusercontent.com/supabase/supabase/master/docker/volumes/pooler/pooler.exs" && echo "  ✓ pooler.exs" || echo "Failed: pooler.exs"
fi

# Create storage and functions structure
touch volumes/storage/.gitkeep

echo "Setting up Edge Functions..."
mkdir -p volumes/functions/main

# Create minimal Edge Function if not exists
if [ ! -f "volumes/functions/main/index.ts" ]; then
    cat > volumes/functions/main/index.ts << 'EOF'
import { serve } from "https://deno.land/std@0.168.0/http/server.ts"

serve((_req) => {
  return new Response("Edge Functions ready!", {
    headers: { "Content-Type": "text/plain" },
  })
})
EOF
    echo "  ✓ Default Edge Function created"
else
    echo "  ✓ Edge Function already exists"
fi

echo "Creating pgTAP extension migration..."

cat <<EOF > volumes/db/00-pgtap.sql
CREATE EXTENSION IF NOT EXISTS pgtap;
EOF

echo "  ✓ 00-pgtap.sql created"

echo "Ensuring _supabase database creation..."

cat <<EOF > volumes/db/01-create-supabase-db.sql
-- Ensure _supabase database exists
DO \$\$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_database WHERE datname = '_supabase') THEN
        CREATE DATABASE "_supabase" WITH OWNER postgres;
        RAISE NOTICE 'Database _supabase created successfully';
    ELSE
        RAISE NOTICE 'Database _supabase already exists';
    END IF;
END
\$\$;
EOF

echo "  ✓ 01-create-supabase-db.sql created"

echo "Supabase volumes initialized successfully!"

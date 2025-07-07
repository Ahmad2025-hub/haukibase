#!/bin/bash
set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

DB_CONTAINER="supabase-db"
DB_NAME=${POSTGRES_DB:-postgres}

usage() {
    echo "Usage: $0 [OPTIONS] [MIGRATION_FILE]"
    echo ""
    echo "Options:"
    echo "  -a, --all      Run all migrations"
    echo "  -l, --list     List all migration files"
    echo "  -h, --help     Show this help"
    echo ""
    echo "Examples:"
    echo "  $0 20250706_add_posts.sql    # Run specific migration"
    echo "  $0 --all                     # Run all migrations"
    echo "  $0 --list                    # List migrations"
}

list_migrations() {
    echo "Available migrations:"
    if ls migrations/*.sql 1> /dev/null 2>&1; then
        for migration in migrations/*.sql; do
            echo "  - $(basename $migration)"
        done
    else
        echo "  No migrations found in migrations/ directory"
    fi
}

check_db_running() {
    if ! docker ps | grep -q "$DB_CONTAINER"; then
        echo -e "${RED}Database container not running${NC}"
        echo "Start with: make up"
        exit 1
    fi
}

run_migration() {
    local migration_file="$1"
    
    # Handle both with/without migrations/ prefix
    if [[ "$migration_file" == migrations/* ]]; then
        local migration_path="$migration_file"
    else
        local migration_path="migrations/$migration_file"
    fi
    
    if [ ! -f "$migration_path" ]; then
        echo -e "${RED}Migration not found: $migration_path${NC}"
        exit 1
    fi
    
    echo -e "${YELLOW}Running: $(basename $migration_path)${NC}"
    
    if docker exec -i "$DB_CONTAINER" psql -U postgres -d "$DB_NAME" < "$migration_path"; then
        echo -e "${GREEN}Completed: $(basename $migration_path)${NC}"
    else
        echo -e "${RED}Failed: $(basename $migration_path)${NC}"
        exit 1
    fi
}

run_all_migrations() {
    echo -e "${YELLOW}Running all migrations...${NC}"
    
    if ! ls migrations/*.sql 1> /dev/null 2>&1; then
        echo "No migrations found"
        return 0
    fi
    
    for migration in migrations/*.sql; do
        migration_file=$(basename "$migration")
        echo -e "${YELLOW}Running: $migration_file${NC}"
        
        if docker exec -i "$DB_CONTAINER" psql -U postgres -d "$DB_NAME" < "$migration"; then
            echo -e "${GREEN}Completed: $migration_file${NC}"
        else
            echo -e "${RED}Failed: $migration_file${NC}"
            exit 1
        fi
    done
    
    echo -e "${GREEN}All migrations completed!${NC}"
}

case "$1" in
    -h|--help)
        usage
        ;;
    -l|--list)
        list_migrations
        ;;
    -a|--all)
        check_db_running
        run_all_migrations
        ;;
    "")
        echo "Error: Migration file required"
        usage
        exit 1
        ;;
    *)
        check_db_running
        run_migration "$1"
        ;;
esac

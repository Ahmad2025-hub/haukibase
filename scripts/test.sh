#!/bin/bash
set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

DB_CONTAINER="supabase-db"
DB_NAME=${POSTGRES_DB:-postgres}

usage() {
    echo "Usage: $0 [OPTIONS] [TEST_FILE]"
    echo ""
    echo "Options:"
    echo "  -a, --all      Run all tests"
    echo "  -l, --list     List all test files"
    echo "  -v, --verbose  Verbose output"
    echo "  -h, --help     Show this help"
    echo ""
    echo "Examples:"
    echo "  $0 test_users.sql           # Run specific test"
    echo "  $0 --all                    # Run all tests"
    echo "  $0 --list                   # List tests"
}

list_tests() {
    echo "Available tests:"
    if ls tests/*.sql 1> /dev/null 2>&1; then
        for test in tests/*.sql; do
            echo "  - $(basename $test)"
        done
    else
        echo "  No tests found in tests/ directory"
    fi
}

check_db_running() {
    if ! docker ps | grep -q "$DB_CONTAINER"; then
        echo -e "${RED}Database container not running${NC}"
        echo "Start with: make up"
        exit 1
    fi
}

run_test() {
    local test_file="$1"
    local verbose="$2"
    
    # Handle both with/without tests/ prefix
    if [[ "$test_file" == tests/* ]]; then
        local test_path="$test_file"
    else
        local test_path="tests/$test_file"
    fi
    
    if [ ! -f "$test_path" ]; then
        echo -e "${RED}Test not found: $test_path${NC}"
        exit 1
    fi
    
    echo -e "${BLUE}Running: $(basename $test_path)${NC}"
    
    if [ "$verbose" = "true" ]; then
        if docker exec -i "$DB_CONTAINER" psql -U postgres -d "$DB_NAME" -v ON_ERROR_STOP=1 < "$test_path"; then
            echo -e "${GREEN}Passed: $(basename $test_path)${NC}"
            return 0
        else
            echo -e "${RED}Failed: $(basename $test_path)${NC}"
            return 1
        fi
    else
        if output=$(docker exec -i "$DB_CONTAINER" psql -U postgres -d "$DB_NAME" -v ON_ERROR_STOP=1 < "$test_path" 2>&1); then
            # Check for pgTAP failures in output
            if echo "$output" | grep -q "not ok\|FAIL\|# Looks like you failed"; then
                echo "$output" | grep -E "(not ok|FAIL|# Looks like)"
                echo -e "${RED}Failed: $(basename $test_path)${NC}"
                return 1
            else
                echo "$output" | grep "NOTICE:" | sed 's/NOTICE:/  /' || true
                echo -e "${GREEN}Passed: $(basename $test_path)${NC}"
                return 0
            fi
        else
            echo "$output" | head -10
            echo -e "${RED}Failed: $(basename $test_path)${NC}"
            return 1
        fi
    fi
}

run_all_tests() {
    local verbose="$1"
    echo -e "${BLUE}Running all tests...${NC}"
    
    if ! ls tests/*.sql 1> /dev/null 2>&1; then
        echo "No tests found"
        return 0
    fi
    
    local total=0
    local passed=0
    local failed=0
    
    for test in tests/*.sql; do
        test_file=$(basename "$test")
        total=$((total + 1))
        
        if run_test "$test_file" "$verbose"; then
            passed=$((passed + 1))
        else
            failed=$((failed + 1))
        fi
        echo ""
    done
    
    echo "=================="
    echo -e "${BLUE}Test Summary:${NC}"
    echo -e "  Total:  $total"
    echo -e "  ${GREEN}Passed: $passed${NC}"
    echo -e "  ${RED}Failed: $failed${NC}"
    echo "=================="
    
    if [ $failed -eq 0 ]; then
        echo -e "${GREEN}All tests passed!${NC}"
        return 0
    else
        echo -e "${RED}Some tests failed!${NC}"
        return 1
    fi
}

VERBOSE=false
ALL=false
LIST=false
TEST_FILE=""

while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            usage
            ;;
        -l|--list)
            LIST=true
            shift
            ;;
        -a|--all)
            ALL=true
            shift
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        -*)
            echo "Unknown option $1"
            usage
            exit 1
            ;;
        *)
            TEST_FILE="$1"
            shift
            ;;
    esac
done

if [ "$LIST" = true ]; then
    list_tests
elif [ "$ALL" = true ]; then
    check_db_running
    run_all_tests "$VERBOSE"
elif [ -n "$TEST_FILE" ]; then
    check_db_running
    run_test "$TEST_FILE" "$VERBOSE"
else
    echo "Error: Test file required"
    usage
    exit 1
fi

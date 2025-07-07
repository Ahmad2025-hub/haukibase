#!/bin/bash
set -e

echo "=== Running initialization tests ==="

POSTGRES_USER=${POSTGRES_USER:-postgres}
POSTGRES_DB=${POSTGRES_DB:-postgres}

if [ "$RUN_TESTS_ON_INIT" != "true" ]; then
    echo "Init tests disabled (set RUN_TESTS_ON_INIT=true to enable)"
    exit 0
fi

if [ -d "/opt/tests" ]; then
    echo "Found tests directory at /opt/tests"
    
    local total=0
    local passed=0
    local failed=0
    
    for file in /opt/tests/*.sql; do
        if [ -f "$file" ]; then
            total=$((total + 1))
            filename=$(basename "$file")
            echo "Running test: $filename"
            
            if psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" < "$file" > /dev/null 2>&1; then
                echo "✓ Test passed: $filename"
                passed=$((passed + 1))
            else
                echo "✗ Test failed: $filename"
                failed=$((failed + 1))
            fi
        fi
    done
    
    echo "=== Test Summary ==="
    echo "Total: $total, Passed: $passed, Failed: $failed"
    
    if [ $failed -eq 0 ]; then
        echo "=== All initialization tests passed ==="
    else
        echo "=== Some initialization tests failed ==="
        exit 1
    fi
else
    echo "No tests directory found at /opt/tests, skipping..."
fi

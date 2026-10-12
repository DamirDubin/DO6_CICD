#!/usr/bin/env bash

set -eo pipefail

# Paths
CAT_EXEC="${1:?Usage: bash src/tests/test_cat.sh /path/to/s21_cat}"
SYSTEM_CAT="/bin/cat"
LOG_FILE="src/tests/test_cat_results.log"
TEST_DIR="$(mktemp -d)"

# Initialize
mkdir -p "$(dirname "$LOG_FILE")"
: > "$LOG_FILE"

total_tests=0
passed_tests=0
failed_tests=0

# Test cases
FLAGS=(
    ""
    "-b" "-e" "-n" "-s" "-t" "-v"
    "-be" "-ben" "-bens" "-bent" "-benv" "-bentv"
    "-E" "--number-nonblank" "--number"
    "--squeeze-blank" "-T" "-ET"
    "--number --squeeze-blank"
    "--number-nonblank -T"
)

TEST_FILES=("ascii.txt" "text.txt" "empty.txt" "special.txt")

# Create test files
create_test_files() {
    printf 'Line 1\nLine 2\n\nLine 4\n' > "$TEST_DIR/ascii.txt"
    printf 'Line\t1\nLine\002\n\nLine 4$\n' > "$TEST_DIR/special.txt"
    : > "$TEST_DIR/empty.txt"
    seq 1 10 | sed 's/^/Line /' > "$TEST_DIR/text.txt"
}

# Run one test
run_test() {
    local flags="$1"
    local file="$2"
    local test_num="$3"
    local -a flag_args=()

    if [[ -n "$flags" ]]; then
        read -r -a flag_args <<< "$flags"
    fi

    total_tests=$((total_tests + 1))

    echo "Test $test_num: s21_cat $flags $file" >> "$LOG_FILE"

    if ! "$CAT_EXEC" "${flag_args[@]}" "$TEST_DIR/$file" \
        > "$TEST_DIR/s21_output.txt" 2>&1; then
        echo "FAIL: s21_cat returned an error" | tee -a "$LOG_FILE"
        failed_tests=$((failed_tests + 1))
        return 0
    fi

    if ! "$SYSTEM_CAT" "${flag_args[@]}" "$TEST_DIR/$file" \
        > "$TEST_DIR/system_output.txt" 2>&1; then
        echo "FAIL: system cat returned an error" | tee -a "$LOG_FILE"
        failed_tests=$((failed_tests + 1))
        return 0
    fi

    if diff -u "$TEST_DIR/system_output.txt" "$TEST_DIR/s21_output.txt" \
        >> "$LOG_FILE"; then
        echo "PASS: Test $test_num" | tee -a "$LOG_FILE"
        passed_tests=$((passed_tests + 1))
    else
        echo "FAIL: Test $test_num" | tee -a "$LOG_FILE"
        failed_tests=$((failed_tests + 1))
    fi

    return 0
}

# Main test suite
run_test_suite() {
    local test_num=1
    local flags file

    echo "Starting s21_cat tests" | tee -a "$LOG_FILE"

    for flags in "${FLAGS[@]}"; do
        for file in "${TEST_FILES[@]}"; do
            run_test "$flags" "$file" "$test_num"
            test_num=$((test_num + 1))
        done
    done

    # Stdin test
    total_tests=$((total_tests + 1))
    echo "Test $test_num: stdin input" >> "$LOG_FILE"

    if printf 'Test input\n' | "$CAT_EXEC" -n \
        > "$TEST_DIR/s21_output.txt" 2>&1 &&
       printf 'Test input\n' | "$SYSTEM_CAT" -n \
        > "$TEST_DIR/system_output.txt" 2>&1 &&
       diff -u "$TEST_DIR/system_output.txt" "$TEST_DIR/s21_output.txt" \
        >> "$LOG_FILE"; then
        echo "PASS: Test $test_num (stdin)" | tee -a "$LOG_FILE"
        passed_tests=$((passed_tests + 1))
    else
        echo "FAIL: Test $test_num (stdin)" | tee -a "$LOG_FILE"
        failed_tests=$((failed_tests + 1))
    fi

    {
        echo "============================="
        echo "Tests completed: $total_tests"
        echo "Passed: $passed_tests"
        echo "Failed: $failed_tests"
    } | tee -a "$LOG_FILE"

    if [[ "$failed_tests" -ne 0 ]]; then
        return 1
    fi

    return 0
}

cleanup() {
    rm -rf "$TEST_DIR"
}

trap cleanup EXIT

create_test_files
run_test_suite
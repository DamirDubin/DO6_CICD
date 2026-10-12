#!/usr/bin/env bash
set -u

GREP_EXEC="${1:?Usage: bash src/tests/test_grep.sh /path/to/s21_grep}"
LOG_FILE="src/tests/test_grep_results.log"
TEST_DIR="$(mktemp -d)"

mkdir -p "$(dirname "$LOG_FILE")"
: > "$LOG_FILE"

passed=0
failed=0

echo "Starting s21_grep tests" | tee -a "$LOG_FILE"

printf 'hello world\nHello World\nanother line\n' > "$TEST_DIR/text.txt"

run_test() {
    local name="$1"
    shift

    if "$GREP_EXEC" "$@" "$TEST_DIR/text.txt" > "$TEST_DIR/actual.txt" 2>&1; then
        actual_status=0
    else
        actual_status=$?
    fi

    if grep "$@" "$TEST_DIR/text.txt" > "$TEST_DIR/expected.txt" 2>&1; then
        expected_status=0
    else
        expected_status=$?
    fi

    if diff -q "$TEST_DIR/expected.txt" "$TEST_DIR/actual.txt" >/dev/null \
        && [[ "$actual_status" -eq "$expected_status" ]]; then
        echo "PASS: $name" | tee -a "$LOG_FILE"
        passed=$((passed + 1))
    else
        echo "FAIL: $name" | tee -a "$LOG_FILE"
        failed=$((failed + 1))
    fi
}

run_test "Basic search" "hello"
run_test "Case-insensitive search" -i "hello"
run_test "Search with line numbers" -n "hello"

echo "==============================" | tee -a "$LOG_FILE"
echo "Tests completed: $((passed + failed))" | tee -a "$LOG_FILE"
echo "Passed: $passed" | tee -a "$LOG_FILE"
echo "Failed: $failed" | tee -a "$LOG_FILE"

rm -rf "$TEST_DIR"

if [[ "$failed" -gt 0 ]]; then
    exit 1
fi

exit 0
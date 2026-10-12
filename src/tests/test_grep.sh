#!/usr/bin/env bash

set -eo pipefail

# Paths
GREP_EXEC="${1:?Usage: bash src/tests/test_grep.sh /path/to/s21_grep}"
SYSTEM_GREP="grep"
LOG_FILE="src/tests/test_grep_results.log"
TEST_DIR="$(mktemp -d)"

mkdir -p "$(dirname "$LOG_FILE")"
: > "$LOG_FILE"

total_tests=0
passed_tests=0
failed_tests=0

BASIC_FLAGS=("" "-i" "-v" "-c" "-l" "-n" "-h" "-s" "-o")
E_FLAGS=("-e hello" "-e hello -e world")
COMBINATION_FLAGS=("-iv" "-cn" "-ho")
TEST_FILES=("text1.txt" "text2.txt" "empty.txt" "special.txt")

# Create test files
create_test_files() {
    echo -e 'hello world\nHello World\nHELLO WORLD\n\nGoodbye world' \
        > "$TEST_DIR/text1.txt"

    echo -e 'grep test\nline with hello\nanother line\nlast line' \
        > "$TEST_DIR/text2.txt"

    : > "$TEST_DIR/empty.txt"

    echo -e 'line\twith\ttabs\nline with $ sign\n^start line' \
        > "$TEST_DIR/special.txt"

    echo "hello" > "$TEST_DIR/pattern.txt"
}

# Run one test
run_test() {
    local flags="$1"
    local pattern="$2"
    local file="$3"
    local test_num="$4"
    local s21_status system_status
    local -a flag_args=()
    local -a args=()

    if [[ -n "$flags" ]]; then
        read -r -a flag_args <<< "$flags"
    fi

    args=("${flag_args[@]}")

    if [[ "$flags" == *"-f"* ]]; then
        args+=("$TEST_DIR/$pattern" "$TEST_DIR/$file")
    elif [[ "$flags" == *"-e"* ]]; then
        args+=("$TEST_DIR/$file")
    else
        args+=("$pattern" "$TEST_DIR/$file")
    fi

    echo "Test $test_num: s21_grep $flags $pattern $file" \
        >> "$LOG_FILE"

    # Run s21_grep and save its exit status.
    if "$GREP_EXEC" "${args[@]}" > "$TEST_DIR/s21_output.txt" 2>&1; then
        s21_status=0
    else
        s21_status=$?
    fi

    # Run system grep and save its exit status.
    if "$SYSTEM_GREP" "${args[@]}" > "$TEST_DIR/system_output.txt" 2>&1; then
        system_status=0
    else
        system_status=$?
    fi

    total_tests=$((total_tests + 1))

    if [[ "$s21_status" -eq "$system_status" ]] &&
       diff -u "$TEST_DIR/system_output.txt" "$TEST_DIR/s21_output.txt" \
           >> "$LOG_FILE"; then
        echo "PASS: Test $test_num" | tee -a "$LOG_FILE"
        passed_tests=$((passed_tests + 1))
    else
        echo "FAIL: Test $test_num" | tee -a "$LOG_FILE"
        echo "s21_grep exit code: $s21_status; grep exit code: $system_status" \
            >> "$LOG_FILE"
        failed_tests=$((failed_tests + 1))
    fi

    return 0
}

# Main test suite
run_test_suite() {
    local test_num=1
    local pattern flags file pfile
    local -a patterns=("hello" "Hello" "world" "nonexistent")

    echo "Starting s21_grep tests" | tee -a "$LOG_FILE"

    # Basic flags
    for pattern in "${patterns[@]}"; do
        for flags in "${BASIC_FLAGS[@]}"; do
            for file in "${TEST_FILES[@]}"; do
                run_test "$flags" "$pattern" "$file" "$test_num"
                test_num=$((test_num + 1))
            done
        done
    done

    # Multiple -e patterns
    for flags in "${E_FLAGS[@]}"; do
        for file in "${TEST_FILES[@]}"; do
            run_test "$flags" "" "$file" "$test_num"
            test_num=$((test_num + 1))
        done
    done

    # Combined flags
    for pattern in "${patterns[@]}"; do
        for flags in "${COMBINATION_FLAGS[@]}"; do
            for file in "${TEST_FILES[@]}"; do
                run_test "$flags" "$pattern" "$file" "$test_num"
                test_num=$((test_num + 1))
            done
        done
    done

    # Pattern file (-f)
    for pfile in pattern.txt; do
        for file in "${TEST_FILES[@]}"; do
            run_test "-f" "$pfile" "$file" "$test_num"
            test_num=$((test_num + 1))
        done
    done

    # Multiple files
    local -a multi_args=(-n hello "$TEST_DIR/text1.txt" "$TEST_DIR/text2.txt")
    local s21_status system_status

    if "$GREP_EXEC" "${multi_args[@]}" > "$TEST_DIR/s21_output.txt" 2>&1; then
        s21_status=0
    else
        s21_status=$?
    fi

    if "$SYSTEM_GREP" "${multi_args[@]}" > "$TEST_DIR/system_output.txt" 2>&1; then
        system_status=0
    else
        system_status=$?
    fi

    total_tests=$((total_tests + 1))

    if [[ "$s21_status" -eq "$system_status" ]] &&
       diff -u "$TEST_DIR/system_output.txt" "$TEST_DIR/s21_output.txt" \
           >> "$LOG_FILE"; then
        echo "PASS: Multiple files" | tee -a "$LOG_FILE"
        passed_tests=$((passed_tests + 1))
    else
        echo "FAIL: Multiple files" | tee -a "$LOG_FILE"
        echo "s21_grep exit code: $s21_status; grep exit code: $system_status" \
            >> "$LOG_FILE"
        failed_tests=$((failed_tests + 1))
    fi

    {
        echo "=============================="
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
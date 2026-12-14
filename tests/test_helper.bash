#!/usr/bin/env bash
# Shared helpers for the bats suites. Loaded with `load test_helper`.

PROJECT_ROOT="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"
export PROJECT_ROOT

temp_make() {
    mktemp -d "${BATS_TMPDIR:-/tmp}/noir-scripts-test.XXXXXX"
}

temp_del() {
    [ -n "${1:-}" ] && rm -rf "$1"
}

assert_success() {
    if [ "$status" -ne 0 ]; then
        echo "expected success, got status $status"
        echo "output: $output"
        return 1
    fi
}

assert_failure() {
    if [ "$status" -eq 0 ]; then
        echo "expected failure, got success"
        echo "output: $output"
        return 1
    fi
}

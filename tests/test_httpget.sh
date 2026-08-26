#!/usr/bin/env bash
# Offline checks for lib/http_helpers.sh and the httpget entry point.

set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/http_helpers.sh
. "$ROOT/lib/http_helpers.sh"

failures=0

check() {
    local label=$1
    shift
    if "$@"; then
        printf 'ok - %s\n' "$label"
    else
        printf 'not ok - %s\n' "$label"
        failures=$((failures + 1))
    fi
}

same() {
    [ "$1" = "$2" ]
}

test_default_timeout() {
    same "$(read_setting "$(config_path)" defaults.timeout 5)" "8"
}

test_missing_key_falls_back() {
    same "$(read_setting "$(config_path)" defaults.retries 3)" "3"
}

test_missing_file_falls_back() {
    same "$(read_setting "$ROOT/config/absent.json" defaults.timeout 6)" "6"
}

test_endpoint_lookup() {
    same "$(endpoint_url "$(config_path)" health)" "http://127.0.0.1:8080/health"
}

test_unknown_endpoint_empty() {
    same "$(endpoint_url "$(config_path)" nope)" ""
}

test_format_seconds() {
    same "$(format_seconds 0.5)" "0.500s"
}

test_format_seconds_passthrough() {
    same "$(format_seconds n/a)" "n/as"
}

test_verdict_codes() {
    same "$(verdict_for 204)" "ok" &&
        same "$(verdict_for 503)" "fail" &&
        same "$(verdict_for 000)" "unknown"
}

test_help_exits_zero() {
    "$ROOT/bin/httpget" --help >/dev/null 2>&1
}

test_unknown_endpoint_exit_code() {
    "$ROOT/bin/httpget" --config "$(config_path)" nope >/dev/null 2>&1
    [ "$?" -eq 3 ]
}

check "default timeout comes from config" test_default_timeout
check "missing key uses fallback" test_missing_key_falls_back
check "missing config uses fallback" test_missing_file_falls_back
check "endpoint lookup reads config" test_endpoint_lookup
check "unknown endpoint resolves empty" test_unknown_endpoint_empty
check "timing is formatted" test_format_seconds
check "non numeric timing passes through" test_format_seconds_passthrough
check "verdict maps status classes" test_verdict_codes
check "help exits zero" test_help_exits_zero
check "unknown endpoint exits three" test_unknown_endpoint_exit_code

if [ "$failures" -gt 0 ]; then
    printf '%s check(s) failed\n' "$failures"
    exit 1
fi

printf 'all checks passed\n'

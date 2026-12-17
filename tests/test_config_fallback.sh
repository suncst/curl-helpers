#!/usr/bin/env bash
# Offline checks for config edge cases that the main harness does not cover.

set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/http_helpers.sh
. "$ROOT/lib/http_helpers.sh"

failures=0

same() {
    if [ "$1" = "$2" ]; then
        printf 'ok - %s\n' "$3"
    else
        printf 'not ok - %s\n' "$3"
        failures=$((failures + 1))
    fi
}

tmp_config="$(mktemp)"
trap 'rm -f "$tmp_config"' EXIT

printf '{"endpoints":{"blank":{"note":"no url here"}}}\n' > "$tmp_config"

same "$(endpoint_url "$tmp_config" blank)" "" "endpoint without url resolves empty"
same "$(read_setting "$tmp_config" defaults.timeout 9)" "9" "defaults fall back when absent"

if [ "$failures" -gt 0 ]; then
    printf '%s check(s) failed\n' "$failures"
    exit 1
fi

printf 'all checks passed\n'

#!/usr/bin/env bash
# Helper functions shared by bin/httpget and the offline test harness.

set -u

HTTPGET_DEFAULT_TIMEOUT=8

config_path() {
    local root
    root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
    printf '%s/config/httpget.json\n' "$root"
}

require_tool() {
    local tool=$1
    if ! command -v "$tool" >/dev/null 2>&1; then
        printf 'missing required tool: %s\n' "$tool" >&2
        return 127
    fi
}

read_setting() {
    local config=$1 key=$2 fallback=$3
    if [ ! -f "$config" ]; then
        printf '%s\n' "$fallback"
        return 0
    fi
    python3 - "$config" "$key" "$fallback" <<'PY'
import json
import sys

path, key, fallback = sys.argv[1:4]
try:
    with open(path, encoding="utf-8") as handle:
        data = json.load(handle)
except (OSError, json.JSONDecodeError):
    print(fallback)
    raise SystemExit(0)

node = data
for part in key.split("."):
    if not isinstance(node, dict) or part not in node:
        print(fallback)
        raise SystemExit(0)
    node = node[part]
print(node)
PY
}

endpoint_url() {
    read_setting "$1" "endpoints.$2.url" ""
}

format_seconds() {
    local value=$1
    if [[ "$value" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
        printf '%.3fs\n' "$value"
    else
        printf '%ss\n' "$value"
    fi
}

verdict_for() {
    case "$1" in
        2??|3??) printf 'ok\n' ;;
        4??|5??) printf 'fail\n' ;;
        *) printf 'unknown\n' ;;
    esac
}

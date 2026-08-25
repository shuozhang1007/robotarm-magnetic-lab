#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
PATTERN='(/mnt/isaac-linux|/home/multirobo|/tmp/robotarm)'

matches="$(
    rg -n "${PATTERN}" \
        "${ROOT}/source" "${ROOT}/scripts" "${ROOT}/run_isaaclab.sh" \
        --glob '!**/*.md' \
        --glob '!**/__pycache__/**' \
        --glob '!**/*.pyc' \
        || true
)"

if [[ -n "${matches}" ]]; then
    echo "ERROR: active runtime files contain machine-specific absolute paths:" >&2
    echo "${matches}" >&2
    exit 1
fi
echo "ABSOLUTE_PATH_AUDIT=pass"

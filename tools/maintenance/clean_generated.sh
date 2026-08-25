#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
LEGACY_ROOT="${ROBOTARM_LEGACY_EXT_ROOT:-$(cd "${ROOT}/.." && pwd)/isaacsim/extsUser/robotarm.magnetic_sim}"
APPLY=false
[[ "${1:-}" == "--apply" ]] && APPLY=true

roots=("${ROOT}")
[[ -d "${LEGACY_ROOT}" ]] && roots+=("${LEGACY_ROOT}")

echo "CLEAN_MODE=$([[ "${APPLY}" == true ]] && echo apply || echo dry-run)"
for target in "${roots[@]}"; do
    if [[ -z "${target}" || "${target}" == "/" ]]; then
        echo "ERROR: refusing unsafe cleanup root: ${target}" >&2
        exit 2
    fi
    echo "CLEAN_ROOT=${target}"
    if [[ "${APPLY}" == true ]]; then
        find "${target}" -depth -type d \( -name __pycache__ -o -name .pytest_cache \) \
            -exec rm -rf -- {} +
        find "${target}" -depth -type f -name '*.pyc' -delete
    else
        find "${target}" -type d \( -name __pycache__ -o -name .pytest_cache \) -prune -print
        find "${target}" -type f -name '*.pyc' -print
    fi
done

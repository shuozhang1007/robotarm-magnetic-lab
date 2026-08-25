#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
LEGACY_ROOT="${ROBOTARM_LEGACY_EXT_ROOT:-$(cd "${ROOT}/.." && pwd)/isaacsim/extsUser/robotarm.magnetic_sim}"

echo "WORKSPACE_ROOT=${ROOT}"
git -C "${ROOT}" status --short --branch
echo "HEAD=$(git -C "${ROOT}" rev-parse HEAD)"

for target in "${ROOT}" "${LEGACY_ROOT}"; do
    [[ -d "${target}" ]] || continue
    echo "GENERATED_ROOT=${target}"
    printf 'pycache_dirs='
    find "${target}" -type d -name __pycache__ | wc -l
    printf 'pyc_files='
    find "${target}" -type f -name '*.pyc' | wc -l
    printf 'pytest_cache_dirs='
    find "${target}" -type d -name .pytest_cache | wc -l
done

"${ROOT}/tools/maintenance/check_absolute_paths.sh"

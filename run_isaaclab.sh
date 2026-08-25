#!/usr/bin/env bash
#
# Run this project with Isaac Sim's bundled Python even when the caller's shell
# has Conda base (or another virtual environment) activated.

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_PARENT="$(cd "${PROJECT_DIR}/.." && pwd)"
LOCAL_PATH_CONFIG="${PROJECT_DIR}/configs/paths.env"
if [[ -f "${LOCAL_PATH_CONFIG}" ]]; then
    # This file is local-only and ignored by Git.  See paths.env.example.
    # shellcheck disable=SC1090
    source "${LOCAL_PATH_CONFIG}"
fi

ISAACLAB_ROOT="${ISAACLAB_ROOT:-${PROJECT_PARENT}/IsaacLab}"
ISAACLAB_LAUNCHER="${ISAACLAB_ROOT}/isaaclab.sh"
if [[ ! -x "${ISAACLAB_LAUNCHER}" ]]; then
    echo "ERROR: Isaac Lab launcher not found: ${ISAACLAB_LAUNCHER}" >&2
    echo "Set ISAACLAB_ROOT or copy configs/paths.env.example to configs/paths.env." >&2
    exit 2
fi

ROBOTARM_LAB_ROOT="${ROBOTARM_LAB_ROOT:-${PROJECT_DIR}}"
ROBOTARM_ASSET_ROOT="${ROBOTARM_ASSET_ROOT:-${PROJECT_DIR}/assets}"
ROBOTARM_LOG_ROOT="${ROBOTARM_LOG_ROOT:-${PROJECT_DIR}/logs}"
ROBOTARM_LEGACY_EXT_ROOT="${ROBOTARM_LEGACY_EXT_ROOT:-${PROJECT_PARENT}/isaacsim/extsUser/robotarm.magnetic_sim}"
PROJECT_ENV=(
    "ROBOTARM_LAB_ROOT=${ROBOTARM_LAB_ROOT}"
    "ROBOTARM_ASSET_ROOT=${ROBOTARM_ASSET_ROOT}"
    "ROBOTARM_LOG_ROOT=${ROBOTARM_LOG_ROOT}"
    "ROBOTARM_LEGACY_EXT_ROOT=${ROBOTARM_LEGACY_EXT_ROOT}"
)
for OPTIONAL_NAME in ROBOTARM_URDF_PATH ROBOTARM_XRDF_PATH ROBOTARM_DATASET_ROOT; do
    if [[ -n "${!OPTIONAL_NAME:-}" ]]; then
        PROJECT_ENV+=("${OPTIONAL_NAME}=${!OPTIONAL_NAME}")
    fi
done
ARGS=("$@")

cd "${PROJECT_DIR}"

# Kit 110's experimental geometry streaming can conflict with the Fabric
# render delegate and leave referenced dynamic meshes at stale transforms.
# Apply the workaround to project Python entry points, but not to helper
# invocations such as ``-p -m pip``.
if [[ "${ARGS[0]:-}" == "-p" && "${ARGS[1]:-}" == *.py ]]; then
    HAS_KIT_ARGS=false
    for ARG in "${ARGS[@]}"; do
        if [[ "${ARG}" == --kit_args* ]]; then
            HAS_KIT_ARGS=true
            break
        fi
    done
    if [[ "${HAS_KIT_ARGS}" == false ]]; then
        ARGS+=("--kit_args=--/UJITSO/enabled=false --/UJITSO/geometry=false")
    fi
fi

exec env \
    -u CONDA_PREFIX \
    -u CONDA_DEFAULT_ENV \
    -u CONDA_PROMPT_MODIFIER \
    -u VIRTUAL_ENV \
    -u PYTHONEXE \
    -u PYTHONHOME \
    -u PYTHONPATH \
    -u LD_LIBRARY_PATH \
    -u LD_PRELOAD \
    "${PROJECT_ENV[@]}" \
    "${ISAACLAB_LAUNCHER}" "${ARGS[@]}"

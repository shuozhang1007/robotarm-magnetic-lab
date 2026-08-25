"""Central filesystem paths for the robot-arm magnetic project.

Runtime code must not depend on the caller's current working directory or on
one developer's home directory.  Every path can be overridden explicitly,
while the defaults are derived from the checked-out project layout.
"""

from __future__ import annotations

import os
from pathlib import Path


def _environment_path(name: str, default: Path) -> Path:
    value = os.environ.get(name)
    return Path(value).expanduser().resolve() if value else default.resolve()


def _discover_project_root() -> Path:
    override = os.environ.get("ROBOTARM_LAB_ROOT")
    if override:
        return Path(override).expanduser().resolve()
    for parent in Path(__file__).resolve().parents:
        if (parent / "run_isaaclab.sh").is_file() and (parent / "assets").is_dir():
            return parent
    raise RuntimeError(
        "Cannot locate robotarm_magnetic_lab root; set ROBOTARM_LAB_ROOT explicitly."
    )


PROJECT_ROOT = _discover_project_root()
ASSET_ROOT = _environment_path("ROBOTARM_ASSET_ROOT", PROJECT_ROOT / "assets")
LOG_ROOT = _environment_path("ROBOTARM_LOG_ROOT", PROJECT_ROOT / "logs")

# In the canonical installation the project, Isaac Lab and Isaac Sim are
# siblings. Temporary worktrees should set ROBOTARM_LEGACY_EXT_ROOT when they
# need the optional legacy magnetic bridge.
LEGACY_EXTENSION_ROOT = _environment_path(
    "ROBOTARM_LEGACY_EXT_ROOT",
    PROJECT_ROOT.parent / "isaacsim" / "extsUser" / "robotarm.magnetic_sim",
)
ROBOT_URDF_PATH = _environment_path(
    "ROBOTARM_URDF_PATH",
    ASSET_ROOT / "robotarm" / "urdf" / "robotarm.urdf",
)
ROBOT_XRDF_PATH = _environment_path(
    "ROBOTARM_XRDF_PATH",
    LEGACY_EXTENSION_ROOT / "data" / "planning" / "robot.xrdf",
)


def require_file(path: Path, *, setting: str) -> Path:
    """Return *path* or raise an actionable configuration error."""
    if not path.is_file():
        raise FileNotFoundError(f"Missing required file: {path}. Set {setting} to its location.")
    return path


def require_directory(path: Path, *, setting: str) -> Path:
    """Return *path* or raise an actionable configuration error."""
    if not path.is_dir():
        raise FileNotFoundError(
            f"Missing required directory: {path}. Set {setting} to its location."
        )
    return path

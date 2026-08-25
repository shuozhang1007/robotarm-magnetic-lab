from pathlib import Path

from robotarm_magnetic_lab import paths


ROOT = Path(__file__).resolve().parents[2]


def test_project_paths_follow_checkout_instead_of_current_working_directory():
    assert paths.PROJECT_ROOT == ROOT
    assert paths.ASSET_ROOT == ROOT / "assets"
    assert paths.LOG_ROOT == ROOT / "logs"


def test_required_path_error_names_the_override(tmp_path):
    missing = tmp_path / "missing.usd"
    try:
        paths.require_file(missing, setting="ROBOTARM_SCENE_USD")
    except FileNotFoundError as exc:
        assert str(missing) in str(exc)
        assert "ROBOTARM_SCENE_USD" in str(exc)
    else:
        raise AssertionError("missing path was accepted")

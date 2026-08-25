# Robotarm Magnetic Lab

Isaac Lab 3.0 single-environment task for the AUBO-style six-axis arm, the
three-axis magnetic ball assembly, and the external capsule magnet.

## Project status and execution history

- Incremental work since the 2026-07-17 handover:
  [`docs/POST_HANDOVER_WORK_SUMMARY.md`](docs/POST_HANDOVER_WORK_SUMMARY.md)
- Concise per-conversation execution log:
  [`docs/PROJECT_RUN_LOG.md`](docs/PROJECT_RUN_LOG.md)
- Code and directory lookup index:
  [`docs/PROJECT_CODE_INDEX.md`](docs/PROJECT_CODE_INDEX.md)

## Current controller baseline

- Publication commit: `335c5f563da51c50656729db86a7872809c58ada`
- Task ID: `Template-Robotarm-Magnetic-Parameterized-Force-Table-Lab-v0`
- Workflow: Manager-Based, single environment
- Physics: 240 Hz
- Actor/control boundary: 10 Hz (`decimation=24`)
- Action: `[mode_id, alpha]`; six modes are HOLD, MOVE±, VIEW± and UP
- MOVE range: 0.70--1.20 mg; VIEW: 0.30--0.90 mg; UP: 0.70--1.00 mg
- Actor observation: capsule-mounted `1280x720` circular RGB only
- Capsule camera: provisional DS01/CX93510-series model, 120-degree horizontal
  circular FOV, 1 Hz policy acquisition plus a separate 30 Hz engineering
  preview, local `+Z` optical direction, equidistant
  wide-angle remap, soft optical border and nominal edge lens shading
- Illumination: four 5600 K close-range LEDs mounted around the camera axis
- Asset source and integrity: see
  [`configs/external_assets_manifest.json`](configs/external_assets_manifest.json)
- Workspace layout and path overrides: see
  [`docs/WORKSPACE_LAYOUT.md`](docs/WORKSPACE_LAYOUT.md)

The training asset
[`assets/robotarm_magnetic_training.usda`](assets/robotarm_magnetic_training.usda)
is a non-destructive compatibility layer. It leaves the source stage unchanged
and relocates `PhysicsArticulationRootAPI` so Isaac Lab's PhysX tensor API can
bind the robot and attached ASM as one nine-DOF articulation.

## Installation

Always use the project launcher below. It removes Conda/virtual-environment
variables before calling Isaac Lab, so the simulator cannot accidentally mix a
Conda interpreter with Isaac Sim's Python 3.12 standard library.

```bash
cd <robotarm_magnetic_lab>
./run_isaaclab.sh -p -m pip install -e \
  source/robotarm_magnetic_lab
```

## Validation

List the registered task:

```bash
./run_isaaclab.sh -p \
  scripts/list_envs.py --keyword Robotarm-Magnetic
```

Run the deterministic 10 Hz interface smoke test:

```bash
./run_isaaclab.sh -p scripts/parameterized_force/teleop_table_10hz.py \
  --headless --device cpu --no-realtime \
  --scripted_actions HOLD:0.0:1,MOVE_POS:0.5:1,VIEW_POS:0.5:1,UP:0.5:1,HOLD:0.0:1 \
  --max_cycles 5
```

Run interactively with the Kit viewport:

```bash
./run_isaaclab.sh -p scripts/parameterized_force/teleop_table_10hz.py \
  --viz kit --render_fps 120
```

Close the Kit window to stop the visual run. The headless version terminates
automatically after 100 environment steps.

Run the permanent nine-axis interface acceptance test:

```bash
./run_isaaclab.sh -p \
  scripts/validate_interfaces.py \
  --task Template-Robotarm-Magnetic-Lab-v0 \
  --num_envs 1
```

This test excites `j1..j6` and `ballxj/ballyj/ballzj` one at a time and records
joint tracking, capsule motion, field anchoring and collision clearance in:

`logs/interface_validation.jsonl`

The zero-agent camera diagnostics save the processed policy RGB and depth
previews (not the raw rectangular RTX buffers) in:

`logs/camera/`

For a finite interactive regression, add both `--viz kit` and
`--max_steps 100` to the zero-agent command.

## Main configuration

The environment configuration is:

`source/robotarm_magnetic_lab/robotarm_magnetic_lab/tasks/manager_based/robotarm_magnetic_lab/robotarm_magnetic_lab_env_cfg.py`

It currently provides the stable simulation/control foundation, analytical
magnetic coupling, approximate ASM collision clearance, and the first
capsule-view RGB-D interface. The next migration stages are:

1. replace provisional camera intrinsics/extrinsics with measured endoscope
   calibration;
2. add PhysX contact sensors and stomach/capsule contact observations;
3. add task goal, progress, and success terms;
4. add deterministic episode recording for behavior cloning;
5. add lighting, material, friction, magnetic and camera randomization;
6. scale from one environment to multiple environments.

Do not start PPO training with the current neutral reward. First complete the
task reward, contact safety, demonstration recorder, and reset randomization
interfaces.

## Model fine-tuning data interface

The versioned model contract is:

`configs/interfaces/robotarm_magnetic_v2.json`

It freezes image shapes, units, state layout, joint order, action semantics and
the asynchronous 1 Hz camera / 20 Hz control / 240 Hz physics rates. The 30 Hz
camera window is preview-only. The episode recorder, integrity validator and temporal
fine-tuning index are documented in:

[`docs/TRAINING_DATA_WORKFLOW.md`](docs/TRAINING_DATA_WORKFLOW.md)

Generated data belongs under `datasets/` and is intentionally ignored by Git.
Do not place recorded images or episode JSONL files in `logs/` or source
directories.

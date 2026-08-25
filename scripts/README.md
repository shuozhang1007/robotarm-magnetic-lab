# 脚本入口索引

## 当前正式入口

- `parameterized_force/teleop_table_10hz.py`：TASK-009 240 Hz物理、10 Hz动作控制器。
- `parameterized_force/calibrate_move_displacement.py`：MOVE位移标定。
- `zero_agent.py`、`list_envs.py`：环境启动与注册检查。
- `collect_finetune_dataset.py`、`build_finetune_index.py`、`validate_dataset.py`：数据工作流。

## 标定与回归入口

- `calibration/`：接触参数批量标定。
- `contact_physics/`：胃壁接触场景验收。
- `action_layer/`：TASK-001动作层与覆盖率回归。
- `ideal_surface/`：TASK-002理想表面控制器回归。
- `dynamic_force/`：TASK-003动态刚体力控制回归。
- `dynamic_force_macro/`：TASK-008一秒宏动作历史回归，不是当前Actor接口。
- `table_motion/`、`stomach_motion/`：早期开环磁发生器运动复现。

这些历史入口仍被文档或自动测试引用，因此保留在原路径。后续开发不得从宏动作目录复制
控制规律；当前控制基线只认 `parameterized_force/`。

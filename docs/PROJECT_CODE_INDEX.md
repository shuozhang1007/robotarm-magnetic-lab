# 项目代码查询索引

本文以正式目录 `/mnt/isaac-linux/robotarm_magnetic_lab` 为根目录，说明各部分职责以及修改某项
功能时应优先查找的文件。当前正式整理分支为 `chore/workspace-cleanup`。

## 一、顶层目录

```text
robotarm_magnetic_lab/
├── assets/          # Isaac Lab组合层、胃部USD和纹理
├── configs/         # 接口协议、标定目标、路径与外部资产清单
├── datasets/        # 微调采集数据，本机生成且Git忽略
├── docs/            # 项目状态、设计、验收和操作文档
├── handoffs/        # Windows方案端与Linux执行端任务合同/报告
├── logs/            # 仿真日志、图片、覆盖率和测试结果，Git忽略
├── scripts/         # 可直接运行的测试、控制、标定和数据工具
├── source/          # 正式Python包、环境配置和控制实现
├── tests/           # 单元测试与历史回归测试
├── tools/           # 工作区审计和安全清理工具
├── run_isaaclab.sh  # 统一Isaac Lab启动器
└── README.md        # 当前基线与常用运行命令
```

## 二、正式Python包

包根目录：

```text
source/robotarm_magnetic_lab/robotarm_magnetic_lab/
```

| 位置 | 主要职责 |
|---|---|
| `paths.py` | 从项目根目录推导资产、日志、URDF、XRDF和旧扩展路径 |
| `tasks/manager_based/robotarm_magnetic_lab/__init__.py` | 注册全部Gym/Isaac Lab任务ID |
| `tasks/.../*_env_cfg.py` | 场景、物理频率、动作、观测、相机、接触传感器和复位配置 |
| `tasks/.../controllers/` | 不直接依赖PhysX写入的控制规律、力度映射和轨迹数学 |
| `tasks/.../mdp/` | Isaac Lab ActionTerm、观测、奖励、碰撞和旧磁场桥接 |
| `teleop/` | 键盘到动作协议的映射，不负责物理计算 |
| `runtime/` | 同步动作执行器、位移统计和四元数公共函数 |
| `coverage/` | 胃壁参考网格、可见性、覆盖率累积和运行时记录 |
| `ui/` | 胶囊相机、外部姿态视角和覆盖率窗口 |
| `io/` | 时序数据schema和episode写入 |

典型调用链为：

```text
scripts中的启动入口
  → __init__.py注册的Task ID
  → robotarm_magnetic_*_env_cfg.py
  → mdp中的ActionTerm
  → controllers中的控制数学
  → PhysX刚体力/关节目标
```

## 三、当前正式控制器：TASK-009参数化力控制

这是后续模型动作接口应优先参考的控制器。合同为240 Hz物理、10 Hz控制，动作是
`[mode_id, alpha]`，六种模式为HOLD、MOVE±、VIEW±、UP。

| 查询内容 | 文件 |
|---|---|
| 力度上下限、模式定义、几何方向 | `controllers/parameterized_force.py` |
| 每物理步重算方向并向胶囊施力 | `mdp/parameterized_force_action.py` |
| 平面任务、10 Hz decimation和观测 | `robotarm_magnetic_parameterized_force_table_env_cfg.py` |
| 英文键盘映射 | `teleop/parameterized_force_keyboard.py` |
| 交互运行和逐周期日志 | `scripts/parameterized_force/teleop_table_10hz.py` |
| MOVE位移标定 | `scripts/parameterized_force/calibrate_move_displacement.py` |
| 合同与路径回归 | `tests/parameterized_force/`、`tests/runtime/` |

注意：该10 Hz控制器目前只注册了平面任务，尚未形成正式胃部任务配置。

## 四、现有胃部交互控制：TASK-008宏动作

这是目前可直接在胃部进行人工移动和覆盖率观察的保留入口，每次按键执行一个1秒宏动作。
它是历史验收控制器，不等同于TASK-009的10 Hz Actor接口。

| 查询内容 | 文件 |
|---|---|
| 14档动作ID、力度和阶段时序 | `controllers/dynamic_force_macro.py` |
| 端点力转换与PhysX写入 | `mdp/dynamic_force_macro_action.py` |
| 胃部宏动作任务配置 | `robotarm_magnetic_dynamic_force_macro_stomach_env_cfg.py` |
| 键盘映射 | `teleop/dynamic_force_macro_keyboard.py` |
| 胃部交互、三窗口和覆盖率记录 | `scripts/dynamic_force_macro/teleop_stomach.py` |
| 平面交互对照 | `scripts/dynamic_force_macro/teleop_table.py` |
| 回归测试 | `tests/dynamic_force_macro/` |

## 五、基础场景和胃部资产

| 查询内容 | 文件 |
|---|---|
| 机器人、ASM、胶囊、相机和基础动作 | `robotarm_magnetic_lab_env_cfg.py` |
| 平面、材质和胶囊初态 | `robotarm_magnetic_table_env_cfg.py` |
| 胃部碰撞、材质、接触传感器和相机频率 | `robotarm_magnetic_stomach_env_cfg.py` |
| 基础组合层 | `assets/robotarm_magnetic_training.usda` |
| 平面组合层 | `assets/robotarm_magnetic_table_training.usda` |
| 胃部组合层 | `assets/robotarm_magnetic_stomach_training.usda` |
| 胃部环境封装层 | `assets/stomach/stomach_environment_lab.usda` |
| 胃部源模型 | `assets/stomach/stomach_capsule_test_v1_source.usd` |
| 胃壁纹理 | `assets/stomach/textures/NEW STOMACH.tga` |
| 外部USD依赖和哈希 | `configs/external_assets_manifest.json` |

源胃部USD和纹理是本机Git忽略大资产，不能因为`git status`不显示就认为文件不存在。

## 六、开环外磁场运动

早期已验证的倾斜/方位、姿态转换、长轴滚动和组合运动使用开环磁发生器控制：

| 查询内容 | 文件 |
|---|---|
| 轨迹、姿态轴和球关节规划数学 | `controllers/table_motion.py` |
| Isaac Lab与旧磁场解析模型连接 | `mdp/legacy_bridge.py` |
| 磁场动作项 | `mdp/magnetic_action.py` |
| 平面六项验收 | `scripts/table_motion/` |
| 胃部四项迁移验证 | `scripts/stomach_motion/` |
| 胃部组合运动 | `scripts/stomach_motion/test_04_composite_motion.py` |

解析磁场、磁力和磁感线的旧源码仍位于项目外部：

```text
/mnt/isaac-linux/isaacsim/extsUser/robotarm.magnetic_sim/
├── robotarm/magnetic_sim/magnetics/   # field_models、streamlines等
├── data/                              # YAML、XRDF和规划数据
└── vendor/                            # magpylib等随项目提供的依赖
```

该目录仍被`legacy_bridge.py`调用，不能当作缓存删除。

## 七、相机、覆盖率与接触物理

| 功能 | 正式代码 | 运行/验证入口 |
|---|---|---|
| 胶囊相机处理和独立窗口 | `ui/capsule_camera_view.py`、`mdp/vision.py` | `zero_agent.py`或各teleop入口 |
| 覆盖率累积/可见性 | `coverage/` | `scripts/action_layer/`、胃部宏动作入口 |
| 覆盖率窗口 | `ui/coverage_view.py` | `teleop_stomach.py` |
| 胃壁接触物理 | 胃部env cfg和ContactSensor | `scripts/contact_physics/test_01...07.py` |
| 接触参数标定 | `configs/calibration/contact_targets.json` | `scripts/calibration/contact/` |
| 碰撞检查 | `mdp/world_collision.py`、`mdp/atomic_action.py` | `validate_stomach_collision_guard.py` |

## 八、训练数据接口

| 查询内容 | 文件/目录 |
|---|---|
| 当前时序接口合同 | `configs/interfaces/robotarm_magnetic_v2.json` |
| Episode写入和schema | `io/episode_writer.py`、`io/schema.py` |
| 采集入口 | `scripts/collect_finetune_dataset.py` |
| 数据完整性检查 | `scripts/validate_dataset.py` |
| 时序训练索引 | `scripts/build_finetune_index.py` |
| 工作流说明 | `docs/TRAINING_DATA_WORKFLOW.md` |
| 本地输出 | `datasets/` |

## 九、文档、合同与结果

- `docs/PROJECT_STATE.md`：阶段状态。
- `docs/PROJECT_RUN_LOG.md`：每轮对话和执行记录。
- `docs/POST_HANDOVER_WORK_SUMMARY.md`：前一份交接后的工作总结。
- `docs/WORKSPACE_LAYOUT.md`：路径、缓存和目录维护规则。
- `docs/WORKSPACE_CLEANUP_REPORT.md`：本次整理证据。
- `docs/design/`：动作层和TASK-008设计规格。
- `handoffs/active/`：待执行或保留的任务合同。
- `handoffs/completed/`：已完成合同。
- `handoffs/reports/`：Linux执行端验收报告。

## 十、快速定位原则

| 想修改的内容 | 优先查看 |
|---|---|
| 动作力度或方向公式 | `controllers/` |
| 力究竟施加到哪里 | `mdp/*_action.py` |
| 物理频率、控制频率、场景资产 | `*_env_cfg.py` |
| 键盘按键 | `teleop/` |
| 运行命令和日志格式 | `scripts/` |
| 胃部缩放、翻转、材质、碰撞 | 胃部USDA和`robotarm_magnetic_stomach_env_cfg.py` |
| 相机曝光/FOV/窗口 | `ui/capsule_camera_view.py`、基础env cfg、胃部env cfg |
| 覆盖率不更新 | `coverage/`和`ui/coverage_view.py` |
| 数据集字段或时序 | `configs/interfaces/`和`io/` |
| 修改后防止回归 | 对应`tests/`目录 |

新增功能时应遵循“纯控制数学放`controllers/`、仿真写入放`mdp/`、环境参数放env cfg、
启动逻辑放`scripts/`、按键放`teleop/`、验证放`tests/`”的分层方式。

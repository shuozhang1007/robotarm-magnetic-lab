# 项目目录与维护约定

## 正式工作目录

正式开发只使用 `/mnt/isaac-linux/robotarm_magnetic_lab`。`/tmp/robotarm-*` 仅用于隔离任务，
不得作为文档、资产或启动命令的长期依赖。

## 目录职责

| 目录 | 职责 | 是否可自动清理 |
|---|---|---|
| `source/` | Isaac Lab 环境、控制器、运行时和观测接口 | 否 |
| `scripts/parameterized_force/` | 当前 240/10 Hz 参数化力控制器入口 | 否 |
| `scripts/calibration/` | 物理参数标定入口 | 否 |
| `scripts/action_layer/` 等历史任务目录 | 已验收阶段的回归/复现实验 | 否，按历史回归保留 |
| `tests/parameterized_force/`、`tests/runtime/` | 当前控制器单元测试 | 否 |
| 其余 `tests/` | 历史功能回归测试 | 否 |
| `assets/` | 轻量 USD 组合层及本地大资产 | 否 |
| `logs/`、`artifacts/`、`datasets/` | 本机运行产物 | 是，先生成清单 |
| `tools/maintenance/` | 只读审计和显式清理工具 | 工具本身否 |

## 路径配置

默认目录从当前 Git 检出位置推导。机器布局不同的情况下，把
`configs/paths.env.example` 复制为 `configs/paths.env` 并修改。该本地文件不会进入 Git。

支持以下变量：

- `ISAACLAB_ROOT`
- `ROBOTARM_LAB_ROOT`
- `ROBOTARM_ASSET_ROOT`
- `ROBOTARM_LOG_ROOT`
- `ROBOTARM_LEGACY_EXT_ROOT`
- `ROBOTARM_URDF_PATH`
- `ROBOTARM_XRDF_PATH`
- `ROBOTARM_DATASET_ROOT`

## 受保护的外部依赖

`assets/robotarm_magnetic_training.usda` 当前仍引用原始 `Stage.usd`。该 crate 又依赖机器人和
ASM的19个USD payload。为避免破坏既有物理结构及四个USDA的LFS状态，本轮只记录依赖，不
重写该层。迁移到其他机器前应单独执行“USD资产封装”任务，完成依赖复制、路径重映射、
哈希对比和场景回归。

旧扩展 `extsUser/robotarm.magnetic_sim` 仍是磁场解析模型、磁感线和XRDF碰撞球的来源；其中
`vendor/` 不能作为缓存删除。

## 清理规则

`tools/maintenance/clean_generated.sh` 默认仅列出候选项。只有显式传入 `--apply` 才会删除
项目和旧扩展内的 `__pycache__`、`.pyc`、`.pytest_cache`。它不会进入或删除 Isaac Sim 的
`kit/`、`exts/`、`extscache/`。

历史测试不因“当前不用”而直接删除；Git 中的测试是可复现实验和回归证据。真正的一次性
Script Editor脚本已经分别位于旧扩展的 `archive/` 和 `tests/manual/`。

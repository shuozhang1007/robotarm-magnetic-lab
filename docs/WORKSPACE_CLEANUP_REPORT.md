# 工作区整理报告（2026-08-25）

## 结果

- 当前正式基线固定为提交 `335c5f563da51c50656729db86a7872809c58ada` 上的
  240 Hz物理／10 Hz参数化力控制器。
- 运行路径已从个人主目录和固定挂载点中解耦；默认从Git检出位置推导，也可使用本机忽略的
  `configs/paths.env` 覆盖。
- `source/`、正式脚本、历史回归脚本、测试、资产、旧磁场扩展和vendor均保留；未修改任何
  USD/USDA、纹理、URDF、XRDF或历史实验结果。
- 清除范围仅为 `__pycache__`、`.pyc` 和 `.pytest_cache`。旧Isaac Sim扩展由84 MB降至
  53 MB，释放约31 MB；Isaac Sim的`kit/`、`exts/`、`extscache/`及用户缓存未清理。

## 脏工作区保护

`/tmp/robotarm-task008-retry` 的既有修改未合并、未还原、未删除。可恢复快照位于：

`/mnt/isaac-linux/robotarm_workspace_archives/TASK008-dirty-20260825`

其中包含HEAD、状态、统计、tracked patch和全部untracked文件归档。关键校验值：

- `tracked_changes.patch`：`3a926221dc8c8204cec2d7818feff7982f9c3fc2fc24da71f714cb2b14c6758d`
- `untracked_files.tar.gz`：`645619e178d1961ac1ebbfc7980c1ffc6b7e62551b7801c8e1d65c6713d46dee`

已移除干净的`/tmp/robotarm-task009-baseline` worktree及不存在目录对应的陈旧TASK-008
worktree记录；上述脏TASK-008 worktree继续保留。

## 资产依赖

- `assets/robotarm_magnetic_training.usda`仍依赖外部`Stage.usd`及其19个传递USD层。
- 源Stage哈希、大小和观察到的路径记录于`configs/external_assets_manifest.json`。
- 四个既有USDA的LFS状态未触碰。本轮不做USD封装；跨机器迁移前需另立资产封装任务。
- 胃部源USD和纹理仍为本机Git忽略大资产，由清单记录，不作为缓存删除。

## 验证

- Shell语法、Python编译、Git空白检查和活动源码固定路径审计通过。
- 自动测试：`212 passed`。
- 主机RTX/PhysX冒烟：HOLD、MOVE_POS、VIEW_POS、UP、HOLD共5个10 Hz周期通过；每周期
  24个物理步，主动动作24/24步施力，末尾HOLD外力归零，状态均为有限值。
- 冒烟证据：`/tmp/workspace-cleanup-smoke-host/20260825_104151_862073Z`；
  `control_cycles.jsonl` SHA-256为
  `5b3fe2dec6e6d161473418f82baa377f7b34cf6d8175977fd92573eec43b9ab0`。

## 后续维护

- 用`tools/maintenance/audit_workspace.sh`做只读状态审计。
- 用`tools/maintenance/check_absolute_paths.sh`阻止活动代码重新引入固定机器路径。
- `tools/maintenance/clean_generated.sh`默认仅预览；显式传入`--apply`才删除生成缓存。
- 历史测试是回归证据，不再以“当前未调用”为由删除。入口分类见`scripts/README.md`和
  `tests/README.md`。

# 测试目录说明

- `parameterized_force/`：当前六模式、连续力度、24子步合同审计。
- `runtime/`：四元数约定和位移统计等公共纯函数测试。
- `dynamic_force_macro/`：包含当前控制器共用组件的回归，同时保留TASK-008历史合同。
- `action_layer/`、`coverage/`、`dynamic_force/`、`ideal_surface/`：前序阶段回归。

测试文件不是临时编译产物，不按“当前未调用”删除。可删除项仅限`__pycache__`、`.pyc`和
`.pytest_cache`。

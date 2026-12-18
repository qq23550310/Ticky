# Ticky

一个用 **MoonBit** 编写的本地优先（local-first）桌面待办与任务管理应用，目标是覆盖滴答清单的日常高频功能，Windows 优先、纯本地运行。

> 项目处于早期开发阶段，当前完成工程骨架与领域内核的起步部分，尚未达到可用状态。

## 技术栈

- [Proton](https://github.com/moonbit-community/proton) `0.12.0`：原生桌面外壳（窗口、命令桥、事件）
- [Rabbita](https://github.com/moonbit-community/rabbita)：前端界面（MoonBit 编译为 JS）
- SQLite（通过 `moonbit-community/sqlite3` 内嵌）：本地存储，WAL 模式 + FTS5 全文搜索
- MoonBit `0.1.20261126`

## 工程结构

```
Ticky/
├── core/        纯 MoonBit 领域内核（日期、ULID、模型、SQL 模式等），可独立测试
├── shared/      前后端共享的命令描述符、数据类型与事件
├── backend/     原生后端：Proton 入口、命令处理器、SQLite 数据层、提醒调度
├── frontend/    Rabbita 前端界面
├── proton.project.json
└── moon.work
```

### 当前进度

- [x] Proton 同构模板工程与模块命名
- [x] `core` 领域内核：本地历法日期/时间、加减月与闰年、周起始、ULID、任务/清单/标签/习惯等模型、完整 SQLite DDL（含 `tasks_fts` FTS5 trigram）
- [x] SQLite 绑定选型验证（wasm 目标下建表、插入、查询、FTS5 均通过）
- [ ] M0 工具链与 Proton 构建链路收尾
- [ ] 任务/清单/提醒/重复/日历/看板/习惯/番茄钟/统计等完整功能（详见项目规划）

## 开发

```sh
moon check --target js,native --diagnostic-limit 80
moon test --target wasm core
moon install moonbit-community/proton_cli@0.12.0
moon install moonbit-community/warren@0.4.5
proton_cli dev      # 启动开发环境
proton_cli build    # 构建应用
proton_cli package  # 打包 Windows 安装包
```

本地运行前请确保已安装 MoonBit 工具链以及可用的 C 编译器（clang / MSVC / MinGW），并让 `proton_cli` 与 `warren` 位于 `PATH` 中。

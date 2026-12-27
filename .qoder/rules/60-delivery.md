---
trigger: glob
glob:
  - "scripts/**"
  - "deploy/**"
  - "Dockerfile"
  - "docker-compose*.yml"
  - ".github/workflows/**"
  - ".husky/pre-push"
  - "docs/**"
  - "README.md"
  - "fixtures/**"
  - "assets/**"
  - ".agents/skills/archify/**"
  - ".qoder/skills/archify/**"
---

# 脚本、部署与文档

- 脚本使用可复现的相对路径和参数，明确退出状态。批量编辑先定位再按偏移倒序应用。数据初始化与迁移应可重跑，建表、加列、写入前判重。数据库结构与 API 合约变化分别核对 `db:sql:check` 和 `docs:check`，不盲目重跑历史一次性补丁。
- 生产静态资源只从 `dist/client` 提供，保留服务端文件隔离和 PWA 更新检查。SSE 代理关闭缓冲和缓存，按长连接配置超时。告警设置服务、严重级别和适用的最低流量，监控凭据通过外部配置注入。仪表盘沿用版本化配置。
- SQL 测试样例放在 `fixtures/`，注明数据源、目标表和用途。项目记忆快照标注来源和时间，保持历史归档只读。培训材料使用离线可用字体，保留键盘切换。演示素材说明数据来源并脱敏。
- 架构图与流程图的可见文字用中文，保留可复现源文件。沿用 Archify 的共享输入校验、结构化诊断与临时目录交付流程，检查生成结果及多视口显示。若修改渲染器的 Schema，在其独立包中同步生成并核对校验器。

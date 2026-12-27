---
trigger: glob
glob:
  - "server/query/**"
  - "server/datasource/**"
  - "server/utils/fallback*/**"
  - "server/routes/query*.ts"
  - "server/routes/flex*.ts"
  - "server/routes/datasources*.ts"
  - "server/routes/sqlExamples*.ts"
  - "server/routes/metrics*.ts"
  - "server/routes/ironRules*.ts"
  - "server/routes/ontology*.ts"
  - "server/routes/conversation*.ts"
  - "server/routes/fallbackApproval*.ts"
  - "server/flex*.ts"
  - "server/dataVersion*.ts"
  - "server/taskHandlers.ts"
  - "server/report/liveReport*.ts"
  - "src/components/query/**"
  - "src/components/flexquery/**"
  - "src/components/datasource/**"
  - "src/utils/sseStream*.ts"
  - "src/utils/flexQueryBuilder*.ts"
  - "src/hooks/useAmountUnitStore*.ts"
  - "scripts/check-snapshot-plans.ts"
  - "server/eval/evalCases*.json"
  - "fixtures/**"
---

# 智能问数与数据口径

- 在 `queryService.ts` 编排请求，沿用 `QueryOutcome` 和 `QueryEventSink`，服务层不直接写 HTTP。复用输入清洗、历史校验、`loadSchemaContext` 和计划校验。表列裁剪保留授权边界，不修改原始 Schema。
- 真实查询失败不得切换为示例数据。生产环境缺少真实数据源时明确报错。生产或已批准计划执行失败时不得改用另一条兜底 SQL。开发环境允许的真实重试仍须走安全执行层，成功标记 `dataProvenance: live` 和 `isFallback`。演示结果标记 `simulated`，不得混入真实样例。
- 生成、重试、下钻与分析链的问数 SQL 复用 `executeSafeSql`。保留单条只读查询、表白名单、敏感列、语法树复核、行级过滤、行数与超时限制。行权限注入失败直接拒绝。数据源变更后使连接池和相关缓存失效。中间表同步登记、过期和清理。
- 复用 `cacheKey` 与现有缓存资格判断，隔离数据源、真实与演示模式、用户及权限、模型、金额单位和分析选项。SQL 缓存测试覆盖读回内容、TTL 和 `dataVersion` 变化。命中缓存也要脱敏，真实问数响应统一经过 `maskQueryPayload`。
- 同一请求用 `traceId` 关联执行步骤、审计和 SSE 重放。终态变更同步 `src/utils/sseStream.ts` 及测试，覆盖 `done`、`clarify`、`refuse` 和 `error`。流开始后用错误事件收尾，避免重复写 JSON。
- 各入口、图表、解读与导出保持所选金额单位一致，避免重复换算。仅对 `JC_SNAPSHOT_SOURCE_IDS` 指定且符合 `snapshotPlan.ts` 条件的 MySQL 数据源使用核算版快照规则。单期默认取最新快照，趋势按期分组，项目数按项目编号去重，财务指标取财务表。变更时覆盖 `test:snapshot` 用例。
- SQL 样例导入新增记录标为 `IMPORT`，保留跳过、覆盖和追加差异。指标覆盖复用版本递增与留史逻辑，保留审批约束。文件数据源校验物理表名和列名。

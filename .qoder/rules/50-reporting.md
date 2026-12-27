---
trigger: glob
glob:
  - "server/analytics/**"
  - "server/lineage/**"
  - "server/report/**"
  - "server/pdfgen/**"
  - "server/query/queryExport*.ts"
  - "server/routes/analytics*.ts"
  - "server/routes/lineage*.ts"
  - "server/routes/report*.ts"
  - "server/routes/savedReports*.ts"
  - "server/routes/queryReports*.ts"
  - "server/routes/export*.ts"
  - "server/taskHandlers.ts"
  - "src/components/reports/**"
  - "src/components/dashboard/**"
  - "src/components/datasource/DataLineageView.tsx"
  - "src/utils/*Export*.ts"
  - "tests/e2e/query-export.spec.ts"
---

# 分析、血缘与报表导出

- 分析计算保持纯函数，明确空值、精度和舍入规则，测试零值、空集与边界。血缘节点复用集中定义的标识生成函数，区分 SQL 解析得到的 `parsed` 和配置声明的 `declared`，分开统计。生成时间允许注入，血缘依赖变更时复用 `invalidateLineageCache` 清理缓存。
- 报表引用的指标、图表和解读须与查询结果一致。模型解读失败时仅可基于已有结果生成规则摘要。生产报表沿用 `reportOrigin.ts` 的签发、保存与验真流程，验证用户、数据源和报表内容，拒绝失效或被修改的凭据。
- 导出按类型复用 `normalizeExportData` 或 `normalizeQueryExportData`，限制字段、行列数和文本长度。图表嵌入前通过 `isPngDataUri` 校验实际 PNG 签名。沿用各格式的脱敏、导出人水印和审计逻辑，导出人由服务端确定。测试非法图片、越权、截断与单位一致性。

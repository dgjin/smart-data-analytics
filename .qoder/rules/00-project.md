---
trigger: always_on
---

# 项目通用约定

- 用中文说明改动和验证结果。先读相关实现与测试，保留用户已有修改。修复问题优先补复现用例，分步交付可独立验证的改动。
- 沿用 Node.js 22、npm 锁文件和 TypeScript。浏览器代码放在 `src/`，服务端代码放在 `server/`。前端不引入服务端运行时模块。共享契约复用现有类型，外部数据先按 `unknown` 校验，再收窄类型。
- 按 `eslint.config.js` 和项目各 TypeScript 配置开发。业务代码不新增显式 `any`、直接调用 `console` 或扩大豁免。前后端分别使用 `src/utils/logger.ts` 和 `server/infra/logger.ts`。日志、测试、文档与提交中不得包含真实凭据或未脱敏的业务明细。
- 用 Vitest 编写同目录同名 `*.test.ts` 或 `*.test.tsx`，覆盖正常、拒绝及失败分支。用例结束恢复环境、计时器、模拟对象和缓存。跨页面流程用 `tests/e2e/` 中的 Playwright 测试。
- 用户可见功能变化时，同步 `README.md`、`docs/核心文档/系统功能说明书.md` 的对应章节与变更记录、`docs/核心文档/用户使用指南.md`。接口变动同步 `docs/openapi.json` 和调用方。测试数量仅填实测值。
- 使用工作台时，在项目根目录用 `wb dev` 启动、`wb verify` 校验、`wb build` 构建。依据 `.wb/reports/verify-*.md` 报告说明通过、失败和未执行项。区分本地检查与 `.husky/pre-push`、`.github/workflows/ci.yml` 中的完整检查。

## 每次更新后自动同步 GitHub 和 Gitee

1. 每次助手完成一项项目更新后，默认自动提交并同步当前分支到 GitHub（`origin`）和 Gitee（`gitee`）。用户明确限制时以当次指示为准。只读任务或没有改动时不创建提交。
2. 先核对分支、工作区、已有暂存内容和待推送的提交。只暂存本次任务涉及的文件或片段，使用 `git diff --cached` 复核。保留其他人的修改和暂存状态，排除密钥、本机配置、安装包及运行产物。不要整仓暂存。
3. 确认暂存区仅包含本次更新后，执行 `bash scripts/sync-update.sh "类型(范围): 中文摘要"`。脚本运行 `wb verify`，通过后提交并使用 `wb push all --no-tags`。保留推送前检查，不强推，不自动发版。
4. 核对两端分支的提交号，分别报告结果。失败时排查原因，保留已生成的提交，修复后用 `bash scripts/sync-update.sh --retry 提交号` 补推同一提交。网络操作沿用工作台代理，禁止绕过代理或修改全局 Git 配置。

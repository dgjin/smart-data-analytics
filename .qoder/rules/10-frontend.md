---
trigger: glob
glob:
  - "src/**"
  - "public/**"
  - "index.html"
  - "vite.config.*"
  - "tests/e2e/**"
  - "playwright.config.ts"
---

# 前端与交互

- 在 `src/main.tsx` 统一配置认证回调、主题、错误边界与 PWA。大型页面沿用 `App.tsx` 的懒加载和 Suspense。跨组件状态复用 `src/hooks/useXxxStore.ts` 的 Zustand 模式，局部交互留在组件内。
- 需要身份认证的请求使用 `src/api/client.ts` 的 `apiFetch`，复用 `ApiError` 和统一的登录失效、强制改密处理。组件不自行拼接令牌。异步操作区分加载、空结果、拒绝和异常，取消时清理订阅与请求。
- 使用现有 Tailwind 色阶与卡片层次，沿用 `src/index.css` 中 `html.light` 对颜色变量的覆盖。检查深浅主题的文字、边框和状态对比度。按钮文字避免逐字折行，图标和按钮用 `shrink-0`，窄屏让操作组换行或堆叠。
- 问数输入框通过加号菜单选择技能并填入提问模板。保留键盘操作和取消入口。界面按服务端标记展示真实、模拟和降级状态，不用示例结果掩盖失败。
- DOM 单测文件头声明 `@vitest-environment jsdom`，显式调用 `afterEach(cleanup)`。按需模拟并恢复 `matchMedia`、Service Worker 等浏览器能力。注册条件与实际注册副作用分开测试。

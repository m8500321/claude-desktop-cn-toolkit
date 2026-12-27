# Claude 桌面版中文环境体检与自救工具箱 (`claude-desktop-cn-toolkit`)

[![CI](https://github.com/m8500321/claude-desktop-cn-toolkit/actions/workflows/verify.yml/badge.svg)](https://github.com/m8500321/claude-desktop-cn-toolkit/actions/workflows/verify.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-amber.svg)](LICENSE)
[![Live Tool](https://img.shields.io/badge/GitHub%20Pages-在线封号%2FKYC%20诊断台-orange.svg)](https://m8500321.github.io/claude-desktop-cn-toolkit/)
[![Claude 5.6 Ready](https://img.shields.io/badge/Claude_5.6-Desktop_20.3155.1_%7C_Code_2.1.358-38bdf8.svg)](https://cchello.com/docs/claude-opus-5-6-sonnet-5-6?utm_source=github&utm_medium=oss&utm_campaign=cn_toolkit&utm_content=readme_badge)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20macOS-blue.svg)](#快速使用本机只读体检)

面向国内 Windows / macOS 用户的 **Claude 桌面版（Claude Desktop）** 开源环境体检工具、常见报错排查手册与账号封禁/KYC 自救指南。

> **在线免费工具（GitHub Pages）**：[Claude 封号/KYC 快速诊断台 & 英文申诉信生成器](https://m8500321.github.io/claude-desktop-cn-toolkit/?utm_source=github&utm_medium=readme&utm_campaign=cn_toolkit)  
> **2026 必读避坑指南**：[WildCard 虚拟卡停服替代方案与中转防降智 3 分钟验真清单（直连官方原版 Claude）](docs/verify-official-claude-cn.md)

---

## 核心功能

1. **一键只读环境体检（`doctor.ps1` / `doctor.sh`）**
   - 检查本机是否已安装官方原版 Claude Desktop 及当前版本号；
   - 校验客户端官方数字签名（Windows 核验 `Anthropic, PBC`；macOS 核验 Team ID `Q6L2SF6YDW`）；
   - 排查策略优先级冲突（Windows `HKLM` / `HKCU` 托管策略与 `%LOCALAPPDATA%\Claude-3p\configLibrary`；macOS `/Library/Managed Preferences` 与 `~/Library/Application Support/Claude-3p/configLibrary`）；
   - 检测后台残留托盘进程（解决修改配置后重启不生效、打开白屏的高频问题）。
2. **封号 / KYC / 银行卡拒付自救手册**
   - 区分地区限制、Stripe 支付风控、Persona KYC 与普通限额提示；
   - 提供可复制的英文申诉邮件模板，以及 App Store / Google Play 订阅退款路径。
3. **3P（第三方推理）网关模式参考**
   - 整理官方公开的 3P 托管策略键说明与国内外常见接入方式对比。

---

## 快速使用：本机只读体检

> 脚本全程只读，**不会修改任何注册表、系统安全策略或客户端文件**。

### 一行命令直接运行（Node.js 18+）

```bash
npx claude-desktop-doctor
```

### Windows (PowerShell)

```powershell
git clone https://github.com/m8500321/claude-desktop-cn-toolkit.git
cd claude-desktop-cn-toolkit
powershell -ExecutionPolicy Bypass -File .\scripts\doctor.ps1
```

### macOS (终端)

```bash
git clone https://github.com/m8500321/claude-desktop-cn-toolkit.git
cd claude-desktop-cn-toolkit
bash ./scripts/doctor.sh
```

---

## 常见问题速查

| 现象 | 常见原因 | 建议排查动作 |
| --- | --- | --- |
| 打开客户端停在 `claude.ai` 登录页 | 1. 未启用 3P 托管策略/本地配置；<br/>2. 旧托盘进程未彻底退出 | 彻底退出任务栏/菜单栏中的 Claude 进程后重开，或运行 `doctor` 脚本检查策略来源 |
| 弹出 `Your card was declined` | 国内发卡行被 Stripe 拦截，或虚拟卡 BIN 段触发风控 | 勿短时间连续换卡重试（会累积风控分），检查 3DS 验证或改用应用商店内购 |
| 收到 `Account Disabled` 或要求 KYC | IP 跳动/机房段、地区政策限制或多人拼车连坐 | 前往 [在线申诉信生成器](https://m8500321.github.io/claude-desktop-cn-toolkit/) 准备英文申诉材料，付费用户同步保留订单凭证 |
| 对话频繁提示 `Limit reached` | 触发 Pro/Max 5 小时滚动窗口上限，或上下文未命中缓存 | 开启新窗口精简上下文，或对长任务改用支持原生 512-token Prompt Caching 的按量接口 |
| 调用 **Opus 5.6 / Sonnet 5.6** 返回 `HTTP 403` | 本机 `Claude Code < 2.1.354` 或 `Desktop < 19.39161.7` 触发版本门控 | 升级至官方原版 **`Claude Desktop 20.3155.1` + `Code 2.1.358`**，或运行 `claude-desktop-doctor` 自检版本 |
| 升级 5.6 后报 `HTTP 400` 或触发粘性误拒 | 发送了废弃的 `budget_tokens`/`temperature`/`thinking.disabled`，或误触 5.6 安全分类器 | 使用 [`claude-5-6-toolkit`](https://m8500321.github.io/claude-5-6-toolkit/) 自动迁移请求体，或查阅 [5.6 粘性拒绝恢复手册](https://cchello.com/docs/claude-5-6-refusal-sticky-fix?utm_source=github&utm_medium=oss&utm_campaign=cn_toolkit&utm_content=readme_refusal) |

---

## 关于国内使用原生 Claude Desktop 的几种思路对比

如果原有个人账号仍在申诉等待期，或者日常工作（桌面端 Code / Cowork）不能因为账号风控随时中断，社区常见有三条路径：

| 方案 | 优点 | 需要注意的点 |
| --- | --- | --- |
| **自养官方 Pro / Max** | 官方原生订阅，月费封顶 | 需海外手机/支付通道与稳定网络环境，仍有突发 KYC 或地区风控风险 |
| **开源工具 + 通用 API 中转** | 门槛低，支持按量 | 多需自行排查客户端环境变量、3P 配置及 Prompt Caching 兼容性 |
| **原生 3P 桌面接入服务（如 [CChello](https://cchello.com/?utm_source=github&utm_medium=oss&utm_campaign=cn_toolkit)）** | 邮箱验证码开户，无需海外信用卡；通过网关接入官方原版 Claude 桌面版（安装脚本校验官方安装包签名），按实际用量计费，支持先试用体验 | 属于独立第三方网关服务，服务范围限于 Claude 桌面版；重度高频使用需关注按量成本与单次上下文长度 |

---

## 配套开源工具矩阵（MIT 开源）

- **[`claude-5-6-toolkit`](https://github.com/m8500321/claude-5-6-toolkit)**：Claude Opus 5.6 / Sonnet 5.6 破坏性参数迁移 CLI、3 主题 512-token 缓存状态栏与 `PreToolUse` 安全网（[在线工作台](https://m8500321.github.io/claude-5-6-toolkit/)）
- **[`agent-skills-zh`](https://github.com/m8500321/agent-skills-zh)**：Addy Osmani 12.7 万★ 26 套生产级工程 Skill 中文与 5.6 适配版（[在线浏览器](https://m8500321.github.io/agent-skills-zh/)）
- **[`claude-cowork-cn-workflows`](https://github.com/m8500321/claude-cowork-cn-workflows)**：10 套 Claude 桌面版 Cowork 中文工作流模板、5 套可安装 Agent Skills 与 [在线 Prompt 定制器](https://m8500321.github.io/claude-cowork-cn-workflows/)
- **[`claude-desktop-mcp-templates`](https://github.com/m8500321/claude-desktop-mcp-templates)**：7 套最小权限 MCP JSON 模板、防泄密 Hook 与 [在线校验台](https://m8500321.github.io/claude-desktop-mcp-templates/)
- **[`token-bill-check`](https://github.com/m8500321/token-bill-check)**：四类 Token（普通输入 / 输出 / 缓存读 / 缓存写）高精度按量账单核对器（[在线计算器](https://m8500321.github.io/token-bill-check/)）
- **[`delivery-evidence-check`](https://github.com/m8500321/delivery-evidence-check)**：周报、需求与实验记录逐条标出处、查冲突的离线交付核对台（[在线核对台](https://m8500321.github.io/delivery-evidence-check/)）

---

## License

本项目采用 [MIT License](LICENSE) 开源许可。

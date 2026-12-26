# MacroPulse — 宏观脉搏

> 一款原生 iOS 宏观金融终端：**36 项全球宏观基准 · 四象限 Regime 罗盘 · 六因子压力实验室 · 催化剂日历 · 晨报专著导出 · 6 尺寸小组件**。
> 零登录、零内购、零追踪，纯 SwiftUI 实现，中英双语，明暗双主题，内置离线兜底快照。

**English TL;DR** — MacroPulse is a native iOS 17+ SwiftUI macro-finance terminal covering 36 global benchmarks across 8 asset classes: a 4-quadrant regime compass, a 6-factor stress lab with 36-asset beta projection, a curated 2026–2027 catalyst calendar, an exportable Morning Brief (PNG / 3-page PDF), 6 Home/Lock Screen widget families, bilingual EN/ZH UI, and a full offline baseline fallback. No accounts, no IAP, no tracking.

| | |
|---|---|
| **平台** | iOS 17.0+（iPhone + iPad） |
| **技术栈** | Swift 5.10 · SwiftUI · Swift Charts · WidgetKit · `SWIFT_STRICT_CONCURRENCY = complete` |
| **版本** | `v1.07`（Build 41，见 `project.yml`） |
| **Bundle ID** | `com.kzg.macropulse` · `com.kzg.macropulse.widget` |
| **语言 / 主题** | English / 简体中文 · Obsidian Dark / Museum Ivory Light / System |
| **工程生成** | XcodeGen（`project.yml` 为唯一事实源） |

---

## 目录

- [核心功能](#核心功能)
- [技术架构](#技术架构)
- [目录结构](#目录结构)
- [快速开始](#快速开始)
- [数据源与离线策略](#数据源与离线策略)
- [隐私与合规](#隐私与合规)
- [测试与验证](#测试与验证)
- [CI 与发布流程](#ci-与发布流程)
- [文档索引](#文档索引)
- [免责声明](#免责声明)

---

## 核心功能

### 1. 雷达 Radar（默认 Tab）

- **四象限宏观罗盘**：`Q1 Expansion / Q2 Stagflation / Q3 Deleveraging / Q4 Reflation`，纯 SwiftUI `Canvas` 绘制；30 日轨迹回放（6 个检查点可拖动回看）。
- **Regime 打分引擎**：流动性 `0–100`、增长 `-100…+100`、压力 `0–100`、置信度 `52–96%`；12 类跨资产**背离信号**（Rates×Gold、SOX×NDX、VIX×SPX、DXY×BTC、10Y×3M 曲线、HYG×SPX、CU×AU、JPY×VIX、RUT×SPX、HYG×LQD、AU×AG 等）。
- **8 项跨市场广度指标**：`10Y−3M`、HYG 信用、铜金比、USD/JPY 套息张力、金银比、RUT/SPX、HYG/LQD、TIP/TLT。
- **可解释归因**：Liquidity / Growth / Stress 三个维度的因子贡献 1:1 可加总，附「象限翻转触发条件」与一键反向压力推演。
- **36 项基准**：8 大类（利率、信用、外汇、波动率、商品、权益、加密、龙头风向），网格 / 热力图双视图，1D / 30D 指标切换，置顶、分类筛选、8 个内置观察台 + 自定义观察台、每资产 280 字私密笔记。
- **Top Movers**：1D / 30D / Z-Score 三种排序；**交易时段条**：东京 / 香港 / 伦敦 / 纽约 / 24×7 数字市场（DST 感知）。
- **30D 滚动相关性**、历史 Regime 账本（90 天每日快照）、象限百科、阈值预警横幅。

### 2. 压力实验室 Stress Lab

- **6 因子自定义推杆**（`PrecisionFaderControl`，非系统 Slider）：利率 bps、油价 %、VIX 点数、美元 %、信用利差 bps、日元套息 %。
- **36 资产 Beta 投影**：每项资产的冲击后价格 / 涨跌幅 / 影响评级；8×8 对称正定相关矩阵（可切换 30D 实时滚动相关）；因果传导链三阶段。
- **预设与历史危机**：内置情景预设、历史危机回放、6 个历史类比匹配、4 套教育组合模板、教育组合敏感度模拟器。
- **情景 A/B 对比**：任意两个情景并排对比，输出资产级 Δ、非对称对冲资产与分化排名。
- **风险预算与自动调仓**：设定最大回撤容忍度，实时查看预算占用，一键自动裁剪权重回预算内；HHI 分散度评分。

### 3. 宏观日历 Calendar

- **29 个已校准的 2026–2027 催化剂**（FOMC、CPI、NFP、Core PCE、BOJ、ECB、NVDA/TSMC 财报等），实时倒计时。
- **5 个时区**切换（本地 / UTC / 纽约 / 伦敦 / 北京）；Tier-1 / Tier-2 与 8 大类别组合筛选。
- 每个事件附 **3 条机构级准备清单**、波动率档位、以及**一键推演到 Stress Lab** 的 `CatalystShockProfile`。
- 本地提醒（仅在用户点按时才请求通知权限）。

### 4. 晨报 Brief & 设置 Settings

- **3 页 1080×1350 博物馆级海报**：Executive Pulse / Attribution & Risk Scorecard / Yield & Movers，3 套主题（Obsidian Gold、Editorial Ivory、Midnight Emerald）。
- **导出**：PNG 与异步 3 页 PDF 专著（`UIGraphicsPDFRenderer`，逐页 `autoreleasepool` 释放内存）。
- **6 种尺寸 Widget 预览**；设置页：语言（系统 / English / 简体中文）、主题、触感开关、默认启动 Tab、日历时区、KZG 签名开关、一键重置本地偏好、方法论文案与免责声明。

### 5. 工具箱（统一单弹窗路由）

| 工具 | 说明 |
|---|---|
| **美债收益率曲线** `YieldCurveSheet` | 3M / 5Y / 10Y / 30Y 四期限，今日 vs 30 日前，5 种曲线形态，蝶式凸度 |
| **比值与利差** `SpreadRatioSheet` | 8 个宏观比值：30D 序列、20D EMA、±1σ 带、Z-Score、分位数 |
| **资产对决** `AssetDuelSheet` | 1v1 PK：Base-100 / A/B 比值、对数收益 Pearson r、6 组精选配对 |
| **全局搜索** `MarketSearchSheet` | 资产、比值、象限百科、快捷工具统一检索 |
| **晨间仪式** `MorningRitualSheet` | 5 张卡片式 60 秒晨间流程，UTC 连续打卡 |
| **宏观竞技场** `MacroArcadeSheet` | 教育性每日方向日志（次日 ±0.35% 自动判定）、12 题历史危机测验、8 级段位、勋章 |
| **阈值预警** `MacroAlertsSheet` | 39 个指标、5 条预置机构规则 + 自定义规则、本地持久化 |
| **Regime 历史账本** `RegimeHistoryLedgerSheet` | 90 天每日 Regime 快照与日间 ΔL / ΔG / ΔS |
| **象限百科** `QuadrantEncyclopediaSheet` | 四象限机制、历史频率、受益 / 脆弱资产、观察触发条件 |
| **自定义观察台** `CustomDeskComposerSheet` | 自建观察台（≤12 个）与图标选择 |
| **资产详情** `AssetDetailSheet` | 1W/1M/3M/1Y 图表、±1σ 波动带、EMA20、RSI、Z-Score、支撑阻力、Fib 50%、最大回撤、Peer Web、汇率换算、一键推演 / 对决 |

### 6. 小组件与深链

- **6 种 Widget 家族**：`systemSmall` / `systemMedium` / `systemLarge` / `accessoryCircular` / `accessoryRectangular` / `accessoryInline`，仅拉取 11 项核心基准（并发 2、15 分钟缓存跳过），严格隔离在 `Shared/` + `Widget/`。
- **深链** `macropulse://`：

  | 链接 | 目标 |
  |---|---|
  | `macropulse://asset/<ticker>` | 打开资产详情（如 `US10Y`、`GOLD`、`BTC`、`^TNX`） |
  | `macropulse://stress`、`/stress/compare`、`/stress/crisis/<id>` | Stress Lab / A-B 对比 / 历史危机 |
  | `macropulse://alerts`、`/ledger`、`/search` | 阈值预警 / 账本 / 搜索 |
  | `macropulse://curve`、`/ratio/<id>`、`/duel/<a>/<b>` | 收益率曲线 / 比值 / 资产对决 |
  | `macropulse://arcade`、`/ritual` | 宏观竞技场 / 晨间仪式 |
  | `macropulse://brief`、`/brief/scorecard`、`/brief/pulse`、`/brief/yield` | 晨报对应页面 |
  | `macropulse://calendar`、`/radar`、`/settings` | 各 Tab |

### 7. 多币种估值

USD / CNY / JPY / EUR 实时换算（由 `USDCNY`、`USDJPY`、`EURUSD` 行情驱动）；黄金、白银额外提供 **人民币/克（¥/克）** 报价。

---

## 技术架构

```
MacroPulseApp
   └─ ContentView（TabView：Radar / Stress Lab / Calendar / Brief）
        └─ MacroPulseViewModel  (@MainActor · 单一状态源 · 全部派生指标带缓存键)
             ├─ MacroDataService  (actor：Yahoo Finance v8 + Coinbase/Kraken 兜底)
             ├─ RegimeEngine      (打分 / 背离 / 广度 / 轨迹 / KZG Lens)
             ├─ StressEngine      (6 因子 → 36 资产 Beta 投影 · 相关性 · 风险预算)
             ├─ ScenarioComparisonEngine / RegimeAttributionEngine / YieldCurveEngine
             ├─ SpreadRatioEngine / AssetDuelEngine / TopMoversEngine / MacroAlertEngine
             ├─ MacroArcadeEngine / MorningRitualEngine / MarketSessionEngine
             ├─ CurrencyConversionEngine / TechnicalIndicators
             └─ SnapshotStore / RegimeHistoryLedger / PersonalDeskStore  (本地持久化)
```

**关键设计**

- **目标边界**：`Shared/` 被 App 与 Widget 共享，**只允许 `import Foundation` / `CoreGraphics`**（`verify_project.py` 强制校验），不得引用 `Sources/` 任何类型；`Widget/` 同样只依赖 `Shared/`。
- **单一状态源 + 生成计数器缓存**：`MacroPulseViewModel` 用 `snapshotGeneration` / `assessmentGeneration` 等版本号对 `yieldCurve`、`topMovers`、`marketSessions`、`triggeredAlerts`、`sessionDelta`、`filteredOrderedAssets`、`simulation`、`rollingCorrelation` 等派生结果做记忆化。
- **单一弹窗路由**：全部 7 类弹窗收敛到 `ActiveAppSheet` 枚举 + `ContentView` 唯一的 `.sheet(item:onDismiss:)`；跨弹窗切换时先关闭、等待 UIKit `onDismiss` + 120ms 缓冲再呈现下一个，避免并发弹窗冲突。
- **纯函数量化引擎**：所有引擎为 `enum`/`static` 纯函数、`Sendable`，NaN / ±Inf / 重复时间戳 / 空数据全面防护（`MacroFormatting.safeInt`、`clamp` 守卫、`uniquingKeysWith` 去重）。
- **离线兜底**：内置 36 资产 Dec-2026 基准快照 + 22 日兜底走势；缓存快照经 `SnapshotStore.sanitizeSnapshot` 清洗；网络失败快速降级（连续 3 次离线中止、25s 快照截止、`Task.isCancelled` 检查）。
- **触感**：100% 纯 UIKit 反馈发生器（`HapticsManager`），仅前台且非低电量模式触发，切后台自动静默。
- **设计系统**：`ObsidianTheme` 动态明暗 token——Carbon Obsidian `#09090B`、Milled Graphite `#111216`、Champagne Gold `#DFB66A`、Museum Ivory `#F6F2EA`、语义 Emerald `#2EC486` / Crimson `#E55353`；禁用纯黑 `#000000`、禁用系统 `Slider()`。

---

## 目录结构

```
.
├── Shared/                      # App 与 Widget 共享（仅 Foundation / CoreGraphics）
│   ├── Models/                  # MacroAsset（36 基准）、RegimeModels、WatchlistDesk、Changelog
│   ├── Engine/                  # RegimeEngine、YieldCurveEngine、SpreadRatioEngine、AssetDuelEngine、
│   │                            # TopMoversEngine、MacroAlertEngine、MacroArcadeEngine、MorningRitualEngine、
│   │                            # RegimeAttributionEngine、MarketSessionEngine、CurrencyConversionEngine、
│   │                            # TechnicalIndicators
│   ├── Persistence/             # SnapshotStore、RegimeHistoryLedger、PersonalDeskStore
│   ├── Services/                # MacroDataService（Yahoo v8 + Coinbase / Kraken）
│   └── Utilities/               # MacroFormatting（safeInt / 千分位 / 24h GMT / 本地化阈值解析）
├── Sources/                     # 仅 App 目标
│   ├── App/                     # MacroPulseApp
│   ├── ViewModels/              # MacroPulseViewModel（单一状态源 + 弹窗路由 + 深链）
│   ├── Views/                   # RadarView、StressLabView、MacroCalendarView、BriefPosterView、
│   │                            # SettingsView + 弹窗（资产详情 / 收益率曲线 / 比值 / 对决 / 搜索 /
│   │                            # 晨间仪式 / 竞技场 / 阈值预警 / 历史账本 / 象限百科 / 自定义观察台）
│   ├── Engine/                  # StressEngine、ScenarioComparisonEngine
│   ├── DesignSystem/            # ObsidianTheme、PrecisionFaderControl
│   ├── Models/                  # MacroEvent（29 个催化剂 + 提醒）
│   ├── Services/                # HapticsManager
│   └── Localization/            # L10n（296 条双语条目）
├── Widget/                      # WidgetKit 扩展（6 种尺寸）
├── Tests/MacroPulseTests/       # 352 个确定性单元测试
├── UITests/MacroPulseUITests/   # 9 个 UI 测试（双语 / 明暗主题截图）
├── Resources/                   # Info.plist、PrivacyInfo.xcprivacy、Assets.xcassets
├── metadata/                    # App Store 双语元数据（en-US / zh-Hans）+ 审核说明 + 隐私政策
├── scripts/                     # verify_project.py、auto_release_asc.py、sg_command_dispatch.py、
│                                # resign_device.sh（真机 7 天重签）
├── .github/workflows/ios-ci.yml # GitHub Actions：构建、测试、截图、TestFlight、提交
├── codemagic.yaml               # Codemagic 备用管线
├── ci_scripts/ci_post_clone.sh  # Xcode Cloud 克隆后钩子
├── project.yml                  # XcodeGen 工程定义（唯一事实源）
├── DESIGN.md                    # 设计系统规范
├── ROADMAP.md                   # 版本路线图（v1.00 → v1.08 队列）
├── EVOLUTION_LOG.md             # 每版根因 / 验证 / 红队审计
└── RSI_LEDGER.md                # R1–R247 逐轮工程记录
```

---

## 快速开始

### 环境要求

- macOS + **Xcode**（`project.yml` 声明 `xcodeVersion: 16.0`；CI 在 `macos-15` 上使用 Xcode 26.3），工程部署目标 iOS 17.0
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)：`brew install xcodegen`
- 运行 `scripts/verify_project.py` 需要 Python 3

### 生成工程并运行

```bash
brew install xcodegen
xcodegen generate            # 由 project.yml 生成 MacroPulse.xcodeproj
open MacroPulse.xcodeproj    # 选择 iPhone 模拟器 / 真机运行
```

> **真机调试**：`project.yml` 中的 `DEVELOPMENT_TEAM` / 分发描述文件属于项目发布配置。使用个人 Apple ID（Personal Team）调试时，可复制 `project.yml` 为 `project.local.yml`（已被 `.gitignore` 忽略），修改 `DEVELOPMENT_TEAM` 与两个 `PRODUCT_BUNDLE_IDENTIFIER`（`.macropulse` / `.macropulse.widget`），再执行 `xcodegen generate --spec project.local.yml`。
>
> 免费 Personal Team 的描述文件 **7 天过期**。到期前运行 `scripts/resign_device.sh` 可重新签名并重装，重置 7 天有效期：
>
> ```bash
> ./scripts/resign_device.sh            # 自动检测已配对的 iPhone；剩余 > 36h 则跳过
> FORCE=1 ./scripts/resign_device.sh    # 强制立即续签
> ./scripts/resign_device.sh <UDID>     # 指定设备（或设置 MACROPULSE_DEVICE_ID）
> ```
>
> 脚本会读取 `project.local.yml` 生成工程、清理本地旧描述文件以申请新的 7 天描述文件、`xcodebuild -allowProvisioningUpdates -allowProvisioningDeviceRegistration` 构建并 `devicectl install`；日志写入 `~/Library/Logs/macropulse-resign.log`。可再配一个每天检查的 LaunchAgent 实现自动续签（见下文「自动续签」）。
>
> 另注：`project.yml` 为真机 Debug 配置设置了 `SWIFT_OPTIMIZATION_LEVEL[sdk=iphoneos*] = -O`——iOS 18 的 Swift 运行时反修饰器在 `-Onone` 下解析深层嵌套的 SwiftUI 视图类型时可能耗尽 1MB 主线程栈；模拟器 Debug 仍为 `-Onone`。

### 自动续签（LaunchAgent，可选）

安装一个每天检查一次的 LaunchAgent，当描述文件剩余 ≤ 36 小时时自动运行 `scripts/resign_device.sh`（重新申请 7 天描述文件 → 构建 → 重装）：

1. 写入 `~/Library/LaunchAgents/com.kzg.macropulse.resign.plist`：

   ```xml
   <?xml version="1.0" encoding="UTF-8"?>
   <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
   <plist version="1.0">
   <dict>
     <key>Label</key>
     <string>com.kzg.macropulse.resign</string>
     <key>ProgramArguments</key>
     <array>
       <string>/bin/bash</string>
       <string>/ABS/PATH/TO/kzg-macropulse/scripts/resign_device.sh</string>
     </array>
     <key>EnvironmentVariables</key>
     <dict>
       <key>PATH</key>
       <string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
       <!-- 可选：指定设备；留空则自动检测已配对的 iPhone -->
       <key>MACROPULSE_DEVICE_ID</key>
       <string>YOUR_DEVICE_UDID</string>
     </dict>
     <key>StartInterval</key>
     <integer>86400</integer>
     <key>RunAtLoad</key>
     <true/>
     <key>StandardOutPath</key>
     <string>/tmp/macropulse-resign.launchd.log</string>
     <key>StandardErrorPath</key>
     <string>/tmp/macropulse-resign.launchd.log</string>
   </dict>
   </plist>
   ```

2. 加载与查看：

   ```bash
   plutil -lint ~/Library/LaunchAgents/com.kzg.macropulse.resign.plist
   launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.kzg.macropulse.resign.plist
   launchctl print gui/$(id -u)/com.kzg.macropulse.resign | grep -E "state|runs|run interval"
   launchctl kickstart -k gui/$(id -u)/com.kzg.macropulse.resign   # 立即手动触发一次检查
   ```

3. 卸载：

   ```bash
   launchctl bootout gui/$(id -u)/com.kzg.macropulse.resign
   rm ~/Library/LaunchAgents/com.kzg.macropulse.resign.plist
   ```

注意：Mac 需开机并已登录；手机需与 Mac 同一 Wi-Fi 或插线且已配对，开发者模式保持开启；Mac 连续关机/睡眠超过 7 天或手机长期不在线会导致过期，连上后手动运行一次 `scripts/resign_device.sh` 即可。日志：`~/Library/Logs/macropulse-resign.log`（脚本）与 plist 里的 `StandardOutPath` / `StandardErrorPath`（launchd 输出）。

### 运行测试与静态验证

```bash
# 352 个单元测试（模拟器）
xcodebuild test -project MacroPulse.xcodeproj -scheme MacroPulse \
  -only-testing:MacroPulseTests \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'

# 主要 UI 流程 + 截图测试
xcodebuild test -project MacroPulse.xcodeproj -scheme MacroPulse \
  -only-testing:MacroPulseUITests/MacroPulseUITests/testFullFlowAndCaptureAppStoreScreenshots \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'

# 静态 / 跨文件 / 定量 / 合规验证器（21 项检查）
python3 scripts/verify_project.py
```

---

## 数据源与离线策略

| 数据 | 来源 | 说明 |
|---|---|---|
| 36 项基准实时行情 | Yahoo Finance v8（`query1` 主源 → `query2` 备源） | 免 API Key；`1mo/1d` 日线 + `regularMarketPrice` 拼接 |
| BTC / ETH / SOL 兜底 | Coinbase spot → Kraken ticker | 仅美区可用的公开接口 |
| 离线 / 弱网 | 内置 Dec-2026 基准快照 + 本地缓存快照 | 状态药丸 `LIVE / PARTIAL LIVE / CACHED / SNAPSHOT` |
| 汇率 | 由 `USDCNY`、`USDJPY`、`EURUSD` 行情推导 | 黄金 / 白银 `¥/克` 换算 |

- 每次刷新：并发上限 4、25s 快照截止、连续 3 次离线中止、去重 / 取消在途请求。
- 所有缓存与历史在读取时经 `sanitizeSnapshot` 清洗（非有限值、非正价格、重复 / 乱序时间戳）。

---

## 隐私与合规

- **零追踪、零第三方 SDK、零广告、零账号**；`NSPrivacyTracking = false`。
- 所有偏好与快照仅存于本机 `UserDefaults`（`PrivacyInfo.xcprivacy` 仅声明 `CA92.1`；不使用 App Group）。
- 通知权限**只在用户点击某个日历提醒时**才请求（不在启动时弹）。
- 无经纪、下单、托管或个性化投资建议；Stress Lab / Macro Arena / Brief / Settings 均有明确教育性免责声明。

---

## 测试与验证

| 层级 | 内容 |
|---|---|
| **单元测试** | `Tests/MacroPulseTests/MacroPulseTests.swift` — **352** 个确定性测试：四象限判定、冲击方向性 / 极端值有限性、Yahoo / Coinbase / Kraken 解析、归因恒等式、预警边界、深链、持久化、货币换算、轨迹确定性、NaN / `safeInt` 防护等 |
| **UI 测试** | `UITests/MacroPulseUITests/MacroPulseUITests.swift` — **9** 个测试：英 / 中全流程截图、明暗主题、v1.03–v1.06 专项、iPad 双栏 |
| **静态验证器** | `scripts/verify_project.py` — 21 项检查：词法级 Swift 审计（括号 / 强解包 / 弃用 API / 并发注解）、跨文件符号解析、`Shared/` 目标隔离、本地化键对齐、plist / xcprivacy / Assets / 元数据合规、定量引擎不变量（如 8×8 相关矩阵半正定）、在线 Yahoo schema 探针、各版本回归守卫 |

---

## CI 与发布流程

- **`.github/workflows/ios-ci.yml`**（`macos-15`，90 分钟超时）
  - `build-and-test`：iPhone 16 Pro 模拟器跑单元 + UI 测试并导出截图；iPad Pro 13 英寸跑双栏 UI 测试。
  - `cadence-health-check`：每 3 天定时检查 App Store 节奏（不自动提交）。
  - `archive-and-testflight`：手动触发，归档签名并上传 TestFlight；可选 `submit_appstore=true` 走 72 小时门禁自动提交审核。
- **`codemagic.yaml`**：Codemagic 备用管线（XcodeGen → 自动签名 → 单元测试 → 签名 IPA）。
- **`ci_scripts/ci_post_clone.sh`**：Xcode Cloud 克隆后钩子（安装 XcodeGen 并生成工程）。
- **`scripts/auto_release_asc.py`**：App Store Connect 版本同步 / 双语「What's New」/ 校验 / 提交；**`scripts/sg_command_dispatch.py`**：云端定时调度。
- 发布节奏与历史见 `ROADMAP.md` 与 `EVOLUTION_LOG.md`（当前 `v1.07`，Build 41；`v1.08` 队列：后台阈值通知、账本导出、观察台排序 / 可选 iCloud 同步等）。

---

## 文档索引

| 文档 | 内容 |
|---|---|
| `DESIGN.md` | 设计系统唯一事实源（配色、字体、组件、动效、反模式） |
| `ROADMAP.md` | 版本路线图：已发布版本、当前版本、下一版本队列 |
| `EVOLUTION_LOG.md` | 每版工程日志：根因、修复、验证证据、红队审计 |
| `RSI_LEDGER.md` | R1–R247 逐轮材料化记录 |
| `metadata/` | App Store 双语元数据（`en-US` / `zh-Hans`）、审核说明、隐私政策 |
| `scripts/verify_project.py` | 可执行的工程不变量清单 |

---

## 免责声明

MacroPulse 仅用于宏观教育与信息展示：所有打分、压力测试、历史类比与竞技场内容均为**教育性模拟**，不构成投资建议、要约或任何形式的交易推荐。市场数据来自公开接口，可能延迟或不准确。

---

## 许可证

仓库未包含 `LICENSE` 文件。如需开源或再分发，请先补充许可证。

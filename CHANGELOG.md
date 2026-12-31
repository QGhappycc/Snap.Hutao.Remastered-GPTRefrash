# Changelog | 更新日志

[Latest release](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest) · [Portable guide](./docs/PORTABLE.md#english) · [最新发布](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest) · [便携指南](./docs/PORTABLE.md#简体中文)

---

## [v0.2.14.261231](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.14.261231) · [Hutao GPT MD3](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v2.0.200.261231)

### English

GPTRefrash keeps the original interface and remains the recommended download. The Home banner opens the optional MD3 release. The launcher, Settings and portable update script check for updates for the installed edition.

Hutao GPT MD3 introduces a dashboard with shortcuts, grouped navigation, related tools on each page and light or dark surfaces over custom wallpapers. Extract it into a separate folder and use its own updater.

### 简体中文

GPTRefrash 原版保留熟悉的布局，仍为推荐下载版本。首页公告可打开 MD3 版下载页。启动器、设置页和便携更新脚本会检查当前版本对应的更新。

Hutao GPT MD3重构版带来首页快捷操作、分组导航、功能页间快速跳转，以及适配明暗主题和自定义背景的界面。请单独解压，使用各自目录中的更新脚本。

---

## [v0.2.13.261228](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.13.261228)

### English

- **Spiral Abyss and Theater** read [Kirara Cloud](https://homa.snapgenshin.cn/doc/index.html) first. This restored floor and Alternate Cast member statistics on a Windows network where Hutao Extended returned HTTP 403. Floor 9 and previous Theater data were unavailable during testing. The YShelper overview stays separate.
- **Wish History** opens [Paimon.moe](https://paimon.moe/wish/tally) statistics without a local archive. Compare two periods by banner. Item counts come from a separate current-event sample. The app labels cached data and rejects mismatched periods. [Source guide](./docs/SERVICES.md#sources)
- **Upgrade** by backing up `Snap.Hutao.Data` and running `Update-Portable.cmd`. [Build](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52435773319) · [Package checks](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52439245143) · [Public installs](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52441222367)

### 简体中文

- **深境螺旋和幻想真境剧诗**优先查询[绮良良云](https://homa.snapgenshin.cn/doc/index.html)。在 Hutao Extended 返回 HTTP 403 的 Windows 测试网络上，已能读取分层统计与待命角色比例。实测第 9 层和上期剧诗暂无数据。提瓦特小助手的汇总单独展示。
- **祈愿记录**无需存档即可查看 [Paimon.moe](https://paimon.moe/wish/tally) 的本期、上期卡池统计。物品明细来自独立的当期样本。界面会标记缓存并排除期号不符的数据。[来源与口径](./docs/SERVICES.md#数据来源)
- **升级**前请备份 `Snap.Hutao.Data`，再运行 `Update-Portable.cmd`。[构建](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52435773319) · [便携包验收](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52439245143) · [正式版安装验证](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52441222367)

---

## [v0.2.12.261228](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.12.261228)

### English

- **Spiral Abyss** shows YShelper character and team statistics without a login. Compare the current and previous periods, filter by character and sort by usage, appearance or ownership. Hutao Extended floor reports use a separate sample. Check the sample size and update time. Labeled caches expire after 48 hours.
- **Public services** now cover Theater, wishes, metadata, images, pairings, guides and wallpapers. Empty samples and network failures have separate messages. Some networks receive HTTP 403 from Hutao Extended. The old Passport, cloud wish backups and uploads remain unavailable. [Sources and limits](./docs/SERVICES.md#sources)
- **Updates** in Settings use GitHub repository ID `1508607949`. Back up `Snap.Hutao.Data`, then run `Update-Portable.cmd`. [Build](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52232875306) · [Package checks](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52238624100) · [Nine public upgrade paths](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52240266721)

### 简体中文

- **深境螺旋**未登录也能查看提瓦特小助手的角色与配队汇总。可切换本期、上期，按角色筛选，按使用率、出场率或持有率排序。Hutao Extended 分层统计使用另一组样本。请核对样本量与更新时间。缓存有明确标记，最长使用 48 小时。
- **联网数据**覆盖剧诗、祈愿、元数据、图片、搭配、攻略和壁纸。空样本与网络故障分别提示。部分网络访问 Hutao Extended 会返回 HTTP 403。旧通行证、祈愿云备份和战绩上传仍不可用。[来源与限制](./docs/SERVICES.md#数据来源)
- **检查更新**按 GitHub 仓库编号 `1508607949` 获取正式版。备份 `Snap.Hutao.Data` 后运行 `Update-Portable.cmd`。[构建](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52232875306) · [便携包验收](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52238624100) · [九个旧版在线升级](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52240266721)

---

## [v0.2.11.261227](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.11.261227)

### English

Revision 11 carries the 27 December version number. Windows verification and publication finished on 28 December 2026 (UTC).

- **Home** restores the welcome and the three official game tabs below the dashboard. The launch card links to game path setup when needed. Monthly check-in rewards are visible without signing in. News requests can use a second official host for the same region. Temporary toolbox notices stay off. Hiding the optional Asia schedule leaves game news, birthdays and materials visible.
- **Character and weapon pages** replace the failing statistics requests with [BWIKI](https://wiki.biligame.com/ys/) suggestions matched to local metadata. The labels distinguish guide recommendations from weapon type compatibility. [Learn about sources and offline behavior](./docs/PORTABLE.md#character-and-weapon-guides).
- **Upgrading** from 0.1.3 or 0.2.4 through 0.2.10 preserves local data and resources. Back up `Snap.Hutao.Data` and run `Update-Portable.cmd`. See the [Windows build](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52203707016), [package checks](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52207551572) and [public download tests](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52208881292) for the signed-out Home, both wiki pages and all eight upgrade paths.

### 简体中文

本版沿用 12 月 27 日确定的版本号，Windows 验证和正式发布于 2026 年 12 月 28 日（UTC）完成。

- **首页**恢复欢迎语，功能卡片下方可切换活动公告、游戏公告和千星奇域。未配置游戏时，启动卡片会引导选择游戏路径。未登录可预览当月签到奖励，临时工具公告保持关闭。公告请求新增同区官方备用地址。关闭额外的亚洲服日历后，游戏公告、角色生日与材料排期仍然可见。
- **角色与武器资料**停用反复触发 SSL 报错的旧统计请求，改用 [BWIKI](https://wiki.biligame.com/ys/) 公开攻略并按本地元数据核对。页面明确区分攻略推荐和按武器类型匹配的结果。详见[来源与离线说明](./docs/PORTABLE.md#角色与武器搭配)。
- **升级**支持从 0.1.3 和 0.2.4 至 0.2.10 直接安装，保留本地数据与资源。请先备份 `Snap.Hutao.Data`，再运行 `Update-Portable.cmd`。[Windows 构建](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52203707016)、[安装包验证](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52207551572)和[正式下载验证](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52208881292)覆盖未登录首页、两类资料页和 8 条升级路径。

---

## [v0.2.10.261227](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.10.261227)

### English

- **Home** opens without the tool notice bar, rotating greeting or in-game announcement tabs. The app no longer fetches those announcements or retries them. The separate GitHub release notes window still appears after an upgrade.
- **Public calendars** show events, challenges and wishes from Ennead without signing in. Times follow the Asia schedule (UTC+8). The public data does not include personal progress. Yatta supplements local character birthdays, while the weekly material calendar keeps its existing time zone and selection. See the [calendar guide](./docs/PORTABLE.md#home-calendar) for privacy and offline behavior.
- **Upgrading** from 0.1.3 or 0.2.4 through 0.2.9 preserves local data and resources. Close the app, back up `Snap.Hutao.Data` and run `Update-Portable.cmd`. The [Windows build](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52116631657), [candidate checks](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52122966222) and [public package tests](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52124182623) cover the compiled UI, offline behavior, a fresh installation and all seven upgrade paths.

### 简体中文

- **首页**移除工具提示公告、轮换问候语和游戏公告列表，同时停用对应请求和重试。升级后仍会单独打开 GitHub 版本更新日志。
- **公开日历**通过 Ennead 获取活动、挑战和祈愿日程，免登录，按亚洲服时间（UTC+8）显示，不包含个人挑战进度。角色生日由 Yatta 补充和校正。每周材料日历沿用原有时区和选中日期。隐私与离线行为见[首页日历说明](./docs/PORTABLE.md#首页日历)。
- **升级**支持从 0.1.3 或 0.2.4 至 0.2.9 直接安装，保留本地数据和资源。退出程序，备份 `Snap.Hutao.Data` 后运行 `Update-Portable.cmd`。[Windows 构建](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52116631657)、[候选包验证](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52122966222)和[公开下载测试](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52124182623)覆盖编译后的界面、离线状态、全新安装和 7 条旧版升级路径。

---

## [v0.2.9.261226](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.9.261226)

### English

- **Release notes at startup.** On the first launch after an upgrade, the existing WebView2 window now opens the [latest GPTRefrash release](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest) on GitHub. The trigger, game settings and account services stay the same.
- **If GitHub is unreachable**, the window offers a retry and a link to open the page in your browser. You can close it and continue using Snap Hutao.
- **Upgrading.** Close the app, back up `Snap.Hutao.Data` and run `Update-Portable.cmd`. If an older copy cannot find the repository, [replace the script once](./docs/PORTABLE.md#repair-the-updater). The [Windows build](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51951501988) checks the release URL inside the compiled application. [Windows tests](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51954932664) covered the live page and the connection error page. [Public download tests](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51955111067) covered a clean install, an upgrade from 0.2.8 and all six repaired scripts.

### 简体中文

- **启动时查看更新日志。** 升级后首次打开胡桃时，原有 WebView2 弹窗现在直接显示 GitHub 上的 [GPTRefrash 最新发布页](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest)。弹出时机、游戏设置和账号服务保持原样。
- **GitHub 暂时无法访问时**，窗口会提供「重试」和「在浏览器中打开」两个入口。也可以关闭窗口继续使用胡桃。
- **升级方式。** 退出胡桃，备份 `Snap.Hutao.Data`，运行 `Update-Portable.cmd`。如旧版无法找到仓库，请按[说明](./docs/PORTABLE.md#修复更新检测)替换一次脚本。[Windows 构建](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51951501988)会检查编译后的主程序是否包含新地址。 [Windows 验证](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51954932664)覆盖正常页面和连接失败提示。[公开下载测试](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51955111067)覆盖全新安装、从 0.2.8 升级以及六个版本的修复脚本。

---

## [v0.2.8.261226](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.8.261226)

### English

- **Updater repair, 26 December 2026.** We refreshed the standalone script and both ZIPs for 0.1.3 and 0.2.4 through 0.2.8. The launcher and updater now resolve the release by repository ID and verify the repository after redirects. Application files and version numbers stayed the same. Use the new SHA-256 list for each release. [One-time repair](./docs/PORTABLE.md#repair-the-updater) · [Windows tests](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51949239735)
- **Administrator startup.** A new profile requests access through the standard Windows prompt before the first window opens. Declining lets you continue with ordinary permissions. Upgrades respect any saved setting, including an earlier default of **Off**. The option stays separate from startup at Windows sign-in.
- **Game path and portable data.** The app can recover its existing `Snap.Hutao.Data` folder after an elevated restart, even when Windows drops the launcher’s environment. The file picker saves `YuanShen.exe` or `GenshinImpact.exe` in the same portable profile.
- **Documentation and checks.** The ZIPs include an English and Chinese manual. [Windows build](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51929894162) tests recorded 374 passes and two skips. [Pre-release checks](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51933035796) and [public installation tests](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51933548851) covered both game filenames, a path with spaces and Chinese characters, and an upgrade using the 0.2.7 updater. The tests used empty files on elevated runners. Interactive consent and gameplay were outside their scope.

### 简体中文

- **2026 年 12 月 26 日更新修复。** 已修订 0.1.3 和 0.2.4 至 0.2.8 的独立脚本、完整包和增量包。启动器和脚本按仓库编号查询，遇到跳转时核对仓库身份。主程序文件和版本号保持不变，校验请使用对应发布页的新清单。[已安装用户修复说明](./docs/PORTABLE.md#修复更新检测) · [Windows 测试](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51949239735)
- **管理员启动。** 新配置在首次打开窗口前通过 Windows 请求管理员权限。取消授权仍可用普通权限打开。升级会沿用已保存的设置，包括旧版写入的默认关闭状态。此选项与 Windows 登录时自启动分开控制。
- **游戏路径和便携数据。** 授权重启后，即使 Windows 没有保留启动器的环境变量，程序也能找回现有的 `Snap.Hutao.Data` 目录。通过文件选择器设置的 `YuanShen.exe` 或 `GenshinImpact.exe` 路径保存在同一个便携配置中。
- **说明和验证。** 两个 ZIP 均附带英中双语说明。[Windows 构建](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51929894162)有 374 项测试通过、2 项跳过。[发布前测试](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51933035796)和[公开安装测试](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51933548851)覆盖两种游戏文件名、含空格和中文的路径以及使用 0.2.7 自带脚本升级。测试使用管理员环境和同名空文件，未操作交互式授权弹窗或运行真实游戏。

---

## [v0.2.7.261226](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.7.261226)

### English

- **Independent frame rate.** Game Launcher gained a Frame rate tab. The independent switch works with Injection Options off, including on a clean machine. New profiles start with both switches off. FOV and other legacy features remain under the master switch.
- **Migration and overlay.** On first use, older profiles and presets retain the previous effective frame rate state. Thereafter the two switches save independently. The overlay and launch page display the corresponding status and available controls.
- **Verification.** A [Windows upgrade from 0.2.6](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51922412636) kept the profile and 144/30 FPS targets. Restarting preserved frame rate on with injection off.

### 简体中文

- **帧率独立开关。** 启动页新增「帧率解锁」标签。即使没有旧版胡桃，也可在关闭注入总开关时单独启用帧率解锁。全新配置默认关闭两个开关，视野调整等旧功能仍由总开关控制。
- **配置迁移与悬浮窗。** 首次读取旧配置和预设时，沿用原先实际生效的帧率状态。之后两个开关独立保存。悬浮窗和启动页分别显示两类功能的连接状态与可用控制项。
- **验证。** [从 0.2.6 升级的 Windows 测试](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51922412636)保留了原配置及前后台 144/30 FPS 目标，重启后仍可保持帧率开启、注入关闭。

---

## [v0.2.6.261226](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.6.261226)

### English

- **Local recovery.** The updater again searches common Snap Hutao folders for missing components. It preserves valid local copies and checks file integrity. An installation without a suitable local copy cannot recover those files.
- **Upgrading from 0.2.5.** The launcher can complete the missing sync on the first run. `-SyncLocalOnly` retries offline. `-CheckOnly` reads the version without modifying the installation. Downloads still use GPTRefrash and require SHA-256.
- **Verification.** [Windows installation and migration checks](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51911125130) covered the original 0.2.5 script, first-launch recovery, missing files and preservation of the profile and offline data.

### 简体中文

- **恢复本机同步。** 更新脚本重新检查常见胡桃目录，补齐缺失组件，保留本机已有的有效副本并校验文件。本机没有可用副本时，无法补齐对应文件。
- **从 0.2.5 升级。** 启动器会在首次运行时补做旧脚本缺少的同步。可通过 `-SyncLocalOnly` 离线重试，或用 `-CheckOnly` 只读检查版本。下载仍来自 GPTRefrash，并要求通过 SHA-256 校验。
- **验证。** [Windows 安装与迁移检查](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51911125130)覆盖 0.2.5 原脚本、首次启动恢复、文件缺失，以及配置与离线数据保留。

---

## [v0.2.5.261226](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.5.261226)

### English

- **Defaults and limits.** New profiles and presets without a saved target use 120 FPS in the foreground. Background limiting starts off and defaults to 10 FPS when enabled. Inputs, overlay sliders, presets and the standalone tool accept 10–240 FPS. Existing valid targets survive the upgrade. Guidance changed in 15 languages.
- **Update checks.** The updater requires a matching SHA-256. This revision keeps data and components in the current folder and skips discovery in other installations. Version 0.2.6 restored that check.
- **Compatibility.** This version still requires the master switch for frame rate. It bundles genshin-fps-unlock v3.6.1. New profiles leave FOV and the option to disable character transparency off. [Windows build and tests](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51902693240)

### 简体中文

- **默认值与限制。** 新配置及没有保存目标值的预设使用前台 120 FPS。后台限帧初始关闭，打开后默认 10 FPS。输入框、悬浮窗滑块、预设和独立组件统一限制为 10–240 FPS。已有有效数值保留，同时更新了 15 种语言的提示。
- **更新校验。** 更新包必须通过 SHA-256 校验。此版脚本保留当前目录的数据与组件，跳过其他安装目录的查找。0.2.6 恢复了这项检查。
- **兼容性。** 本版的帧率开关仍需总开关配合，随包提供 genshin-fps-unlock v3.6.1。新配置默认关闭自定义视野和禁用角色虚化。[Windows 构建与测试](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51902693240)

---

## [v0.2.4.261226](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.4.261226)

### English

- **Portable layout.** GPTRefrash adopted the portable launcher, offline resources, launch presets, wish statistics, local recovery and Chinese troubleshooting guidance from 0.1.3. Both Windows x64 executables were rebuilt for this fork.
- **Package choice.** Full includes 15 metadata languages and 13,264 static files. Update reuses existing resources. The [Windows PowerShell 5.1 test](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51899979523) confirmed package selection and data preservation in a simulated 0.1.3 directory. The revised updater uses .NET to check ZIP hashes even when PowerShell 7 cannot load the original hash command.
- **From the original GPT archive.** A new launch-preset table changes the database. Keep the old directory and an untouched backup when migrating.

### 简体中文

- **便携布局。** GPTRefrash 引入 0.1.3 的便携启动器、离线资源、启动预设、祈愿统计、本地组件同步与中文排错说明，重新构建了 Windows x64 主程序与启动器。
- **包类型。** 完整包附带 15 种语言的元数据和 13,264 个静态文件，增量包复用已有资源。[Windows PowerShell 5.1 测试](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51899979523)在模拟的 0.1.3 目录中确认了选包和数据保留。修订后的脚本直接通过 .NET 计算 ZIP 的 SHA-256，避免原脚本在部分 PowerShell 7 环境下找不到校验命令的问题。
- **从 GPT 归档版迁移。** 数据库新增启动预设表。请保留原目录，并另存一份未迁移的备份。

---

## [v0.2.0.261224](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.0.261224) (GPT archive | GPT 归档版)

### English

- **Original GPT archive.** This build uses a single ZIP and `Launch-Hutao.cmd`. Its tested executable retains the internal version `2.1.0.0`. The public package supports importing authorized offline snapshots and checking resource hashes.
- **Rollback.** Preserve the archived directory. To move to a current portable build, extract the full package elsewhere and back up your data before opening it. [Archived build record](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51553178238)

### 简体中文

- **GPT 原始归档。** 采用单一 ZIP 与 `Launch-Hutao.cmd`。经过验证的可执行文件保留内部版本 `2.1.0.0`。公开包支持导入有权使用的离线快照并核对资源哈希。
- **保留回退能力。** 请保留归档目录。迁移到当前便携版时，请把完整包解压至另一个目录，首次打开前备份数据。[归档构建记录](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/51553178238)

---

## [v0.1.3.261225](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.1.3.261225) (Imported archive | 引入的归档版)

### English

- **Imported release.** This mirror preserves the archived application and offline resources. It checks common folders for existing local components and shows Chinese troubleshooting messages when launch requirements are missing.
- **Repository alignment.** The repackaged launcher and updater use GPTRefrash. The original 0.1.3 identifier is retained for this historical import.

### 简体中文

- **引入的归档版本。** 镜像保留归档应用和离线资源，支持在常见目录检查本机已有的组件，启动条件不满足时提供中文排错引导。
- **仓库匹配。** 重新打包后的启动器和脚本均指向 GPTRefrash。此历史镜像沿用原始的 0.1.3 编号。

---

## v1.19.5 (Upstream history | 上游历史记录)

### English

This entry describes the upstream distribution. Its original installation recommendation was `Snap.Hutao.Remastered.Deployment`. For the current portable fork, follow the [Windows guide](./docs/PORTABLE.md#english).

**Installation and startup**

- Unpackaged builds could run directly from an EXE. Inno Setup installations gained automatic updates. Phased initialization and skipping the Release pre-build check reduced startup time.
- Cake combined MSIX and installer builds and removed `onnxruntime.dll` automatically. Unused resources, including `LoadingPic`, were removed.
- Fixes covered loopback access, restarting an unpackaged app as administrator and secondary instances that stayed open. Failed starts now display an error.

**Accounts, history and interface**

- Switching accounts also changed the event calendar (#107). Pull totals no longer combined accounts incorrectly (#150), and Hutao Passport retried failed token refreshes.
- Cloud synchronization improved for Miliastra Wonderland wish records. Import and export gained support for all UIGF versions available at the time.
- The wish page shed its code-behind. The empty plugin view gained a different icon, and localization field names were corrected.

### 简体中文

以下内容记录上游当时的发行方式。原版曾推荐使用 `Snap.Hutao.Remastered.Deployment` 自动安装。当前便携版请参阅[安装指南](./docs/PORTABLE.md#简体中文)。

**安装与启动**

- 支持脱离 MSIX 直接运行 EXE。通过 Inno Setup 安装的版本支持自动更新。Release 构建跳过预构建校验，配合分阶段初始化缩短启动时间。
- Cake 统一了 MSIX 和安装器的构建流程，自动移除 `onnxruntime.dll`，同时清理 `LoadingPic` 等闲置资源。
- 修复本机网络回环解锁、非打包模式下无法以管理员身份重启，以及部分情况下第二个实例未退出的问题。启动失败时显示错误信息。

**账号、记录和界面**

- 切换账号后，活动日历随之切换（#107）。修复不同账号抽数错误合并显示的问题（#150），胡桃通行证刷新令牌失败后会重试。
- 改进千星奇域颂愿记录的云端同步，支持当时所有版本的 UIGF 导入和导出。
- 移除祈愿页面的后台代码，更换未加载插件时的图标，并修正本地化字段名称。

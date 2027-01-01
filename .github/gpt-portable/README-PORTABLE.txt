Snap Hutao Remastered · GPTRefrash 0.2.15.270101
Windows x64 portable edition
English / 简体中文

ENGLISH

First launch
1. Compare the ZIP's SHA-256 with SHA256SUMS.txt from the same release. The executables are unsigned.
2. Extract the whole Full archive into a writable folder. Leave the App folder beside Snap.Hutao.Portable.exe. Start that launcher from the top level.
3. A new profile requests administrator access through Windows. Approve only a download you trust. If you decline, the app continues with ordinary permissions and access to some folders may be limited. An elevated session needs no second prompt.
4. Open Game Launcher → Game Path. Select YuanShen.exe for mainland China or GenshinImpact.exe for the international client. HoYoPlay itself cannot serve as the game path.

Settings and personal data
The administrator preference is under Settings → Administrator Mode → Auto Restart as Admin. This option leaves Windows sign-in startup disabled on a fresh profile. When upgrading, existing choices take priority. If you previously saved Off, turn the switch on and restart Snap Hutao to request elevation.
Snap.Hutao.Data holds personal data. Close the app and back up this folder before an upgrade, move or rollback. Keep the original GPT 0.2.0 archive separate and extract the new Full package into another directory.

Home and reference pages
The welcome banner and dashboard come first. Event, Game and Miliastra Wonderland news come from the official miHoYo or HoYoverse PC feed for the server in Home settings. Select a banner to read it. To try the MD3 edition, use the Home link and install the full package in a separate directory. This launcher and update script stay on GPTRefrash. Release notes open separately after an upgrade.
Without a selected character, Daily Check-in previews the official monthly rewards. Sign in and choose a character to see personal progress or claim a reward. The preview cannot perform a check-in.
Character and weapon pages show locally compatible items first. After a short pause, the app reads the selected public guide and team links from the Genshin Impact BWIKI community (https://wiki.biligame.com/ys/). The names are matched to local metadata and grouped by category. Follow BWIKI on the card for the original guide and its contributors (CC BY-NC-SA 4.0, https://creativecommons.org/licenses/by-nc-sa/4.0/). Suggestions are not player usage rates. If the wiki is unavailable, the local list or recent cached data remains available.
The calendar uses Ennead (api.ennead.cc) for events, challenges and wishes. Times follow the Asia schedule (UTC+8) and can differ on other servers. This public feed has no personal progress. Turn on previews in Home settings to include events without dates.
The weekly card shows local birthdays and materials first. Yatta (gi.yatta.moe) supplies birthday corrections and new names. Yatta also maps game IDs to Chinese wiki names in other locales. Public requests omit your UID and cookies. The official news query uses a fixed placeholder. When offline, recent cached schedules can be used for up to a day. Expired events stay hidden.

Public statistics and cloud services
Open Spiral Abyss → Public statistics for YShelper character and team samples. Select a rate to sort, type a name to filter both lists and hover over a character for their constellation breakdown among appearances. By floor and Imaginarium Theater use Kirara Cloud first and fall back to Hutao Extended. A missing floor or previous period means there were no verified results. Counts from different providers stay separate. Check each source, period, sample size and update time before interpreting a rate.
Wish History → Public statistics works without an archive. Switch between current and previous Paimon.moe banners to see contributor counts, wishes, five-star pulls and pity statistics. Both character banners share a total. Current item details come from Kirara Cloud or Hutao Extended. The samples overlap in unknown ways. Never add their totals or interpret them as an individual probability.
Refresh checks the sources again. Current reports can use a labeled cache for 48 hours. The previous Theater period also accepts a saved snapshot from last month. The Paimon.moe banner calendar uses GitHub with a jsDelivr fallback. Current item details are fetched live. Local appearances use only the selected record on your PC. No automatic uploads or account migration occur. Settings → Check for updates reads stable releases from this GitHub repository. Run Update-Portable.cmd to install an update.
The original Hutao Passport, remote wish backups and record uploads are unavailable. Export your wish history to UIGF. Do not send passwords, cookies, UID, database files or private logs to Discussions.
https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/blob/v0.2.15.270101/docs/SERVICES.md

Frame rate
Open Game Launcher → Frame rate and enable Unlock frame rate before starting the game. Injection Options can remain off. Both switches start off on a fresh profile. Existing profiles and presets keep the previously effective FPS setting. Changing one switch leaves the other alone.
The foreground target defaults to 120 FPS. Both targets accept 10–240 FPS, including the overlay sliders. Background limiting is off initially and defaults to 10 FPS when enabled. Valid saved values are retained. Out-of-range values are clamped to the nearest limit.
FOV and the option to disable character transparency default to off in new profiles and presets. These and other legacy features still require the injection switch. Frame-rate-only launches skip FullTrust.exe, Snap.ContentDelivery and UnlockerIsland_*.dll.
Use the existing launch or Windows display controls for window mode, resolution, monitor and HDR. Third-party software may affect game compatibility and account safety. Follow the game's terms of use.

Updates and local resources
After an upgrade, the built-in release notes window loads the latest GPTRefrash release on GitHub. If the page cannot load, retry or open it in your browser. You can close the window and continue using the app.
Run Update-Portable.cmd from the portable folder. The launcher and updater use GitHub repository ID 1508607949 to find releases, with this address as a fallback.
https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest
The updater verifies the package's SHA-256 before installation. A missing or mismatched checksum stops the update. The smaller Update package reuses local images and metadata. Use Full for the first installation or to restore missing resources. The included offline snapshot is for 7.3. Sign-in, gameplay and live data require an internet connection.
The updater preserves valid local components and looks in common Snap Hutao folders for missing files. It verifies copied files and updates the local SHA-256 list. On the first start after using the 0.2.5 updater, the launcher can complete the missing synchronization step. Running the script again also retries this check on the current version.
-CheckOnly checks the release without changing local files. -SyncLocalOnly retries local recovery offline. Recovery does not start an old application or fetch components from another repository. Only use trusted installations. Without a valid local copy, recovery cannot supply the missing files. A successful checksum does not establish compatibility.

Licenses
See LICENSE.txt for the application license. This package uses 34736384/genshin-fps-unlock v3.6.1 under the MIT license. Its license is in App\FpsUnlocker\LICENSE-genshin-fps-unlock.txt.
https://github.com/34736384/genshin-fps-unlock/releases/tag/v3.6.1

────────────────────────────────────────────────────────

简体中文

第一次打开
1. 在同一发布页下载 SHA256SUMS.txt，核对 ZIP 文件的 SHA-256。程序没有代码签名。
2. 将完整包解压到可写目录，保留 App 文件夹与 Snap.Hutao.Portable.exe 的同级关系。双击根目录中的启动器。
3. 新配置默认通过 Windows 请求管理员权限。核实下载来源后再选择“是”。选择“否”会以普通权限继续打开，部分文件夹可能无法访问。已经具备管理员权限时不会再次请求。
4. 在「启动游戏 → 游戏路径」中选择国服的 YuanShen.exe 或国际服的 GenshinImpact.exe。请选中游戏本体，避免选到米哈游启动器或 HoYoPlay。

权限与个人数据
在设置的管理员模式中可以关闭「启动时自动以管理员权限重启」。这一选项不会开启开机自启动。升级沿用已保存的选择。如果旧配置保存了关闭状态，想使用管理员权限时请打开该开关并重启胡桃。
个人数据位于 Snap.Hutao.Data。升级、迁移或回退前请先退出程序并备份此目录。从 GPT 归档版 0.2.0 迁移时，请保留原目录并在新目录解压完整包。

首页和资料页
首页先显示欢迎语和功能卡片，下方的活动公告、游戏公告和千星奇域由米哈游或 HoYoverse 官方提供。可在首页设置中选择服务器，点击横幅查看详情。如需体验 MD3 重构版，可点击首页公告，在新目录中解压完整包。原版启动器和更新脚本会继续获取 GPTRefrash 原版更新。升级后可在独立窗口查看更新日志。
未选角色时，签到卡会预览官方本月奖励。登录并选择角色后，才能查看个人进度、签到或补签。预览不会自动签到。
角色和武器资料页先按本地武器类型显示可装备组合。停留片刻后，程序从哔哩哔哩原神 Wiki 社区（https://wiki.biligame.com/ys/）读取当前攻略的搭配与队友信息，匹配本地名称和图标后分类展示。点击卡片中的 BWIKI 可查原文和作者。攻略采用 CC BY-NC-SA 4.0 许可（https://creativecommons.org/licenses/by-nc-sa/4.0/）。搭配推荐不代表玩家使用率。网络不可用时会保留本地匹配结果或近期缓存。
活动、挑战和祈愿日程来自 Ennead（api.ennead.cc），按亚洲服时间（UTC+8）显示。其他服务器的开放时间可能不同。公开日历不包含个人挑战进度。需要查看未公布日期的活动时，可在首页设置中打开预告。
每周日历先显示本地生日和材料，再通过 Yatta（gi.yatta.moe）补充、校正角色生日。其他语言还会通过 Yatta 把游戏条目 ID 对应到中文 Wiki 名称。以上公开请求不发送个人游戏 UID 或登录 Cookie，官方公告查询使用固定占位值。离线时最多使用一天内的日程缓存，已过期的活动自动隐藏。

公开统计与云服务
打开「深境螺旋 → 公开统计」查看提瓦特小助手的角色与配队样本。点击比例列排序，输入角色名同时筛选两张表，悬停角色行可查看出场角色的命座分布。「分层统计」和「幻想真境剧诗」优先使用绮良良云，必要时回退到 Hutao Extended。没有可信数据的楼层和期数会留空。各来源单独统计，请先核对来源、期数、样本量和更新时间。
无需存档即可在「祈愿记录 → 公开统计」查看 Paimon.moe 的本期和上期数据，包括参与人数、总抽数、五星数量、五星平均和中位抽数。同期角色双池合并统计。本期物品明细来自绮良良云或 Hutao Extended。不同来源的参与者可能重叠，请勿将样本相加或据此推算个人出货概率。
「刷新统计」会重新查询公开数据源。本期报告的缓存最长使用 48 小时。上期剧诗还可读取上个月保存的公开快照。Paimon.moe 卡池日历从 GitHub 读取，必要时回退至 jsDelivr。祈愿物品明细仅实时查询。本机出场次数只统计所选战绩，不会自动上传或迁移账号。「设置 → 检查更新」可查询本仓库的正式版，安装更新请运行 Update-Portable.cmd。
旧版胡桃通行证、祈愿云备份和战绩上传不可用。请导出 UIGF 文件备份祈愿记录。切勿在讨论区发布密码、Cookie、UID、数据库或私人日志。
https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/blob/v0.2.15.270101/docs/SERVICES.md

独立帧率解锁
在「启动游戏 → 帧率解锁」开启独立帧率解锁，再启动游戏。无需打开「注入」总开关。全新配置默认关闭两个开关。升级后，旧配置和预设沿用原先实际生效的帧率状态。此后两个开关各自保存，互不影响。
前台目标默认 120 FPS。前后台输入框和悬浮窗滑块都支持 10–240 FPS。后台限帧初始关闭，启用后默认 10 FPS。已有有效数值会保留，超出范围的数值会调整到最近的上下限。
新配置与新预设默认关闭自定义视野和禁用角色虚化，这些旧功能仍由注入总开关控制。单独使用帧率解锁时，启动流程跳过 FullTrust.exe、Snap.ContentDelivery 和 UnlockerIsland_*.dll。
窗口模式、分辨率、显示器和 HDR 可在启动选项或系统设置中调整。第三方工具可能影响游戏兼容性和账号安全，请遵守游戏使用条款。

更新和本地资源
升级后，内置更新日志窗口打开本仓库最新的 GitHub 发布页。若页面加载失败，可以重试、在浏览器中打开，或关闭窗口继续使用工具。
在便携版根目录运行 Update-Portable.cmd 即可更新。启动器和脚本会优先按 GitHub 仓库编号 1508607949 查询，必要时通过以下地址检查更新。
https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest
脚本在安装前核对 SHA-256，缺少校验值或不匹配时停止。增量包复用本地图片和元数据。首次安装或缺少资源时请选择完整包。随包附带 7.3 离线快照，登录、游戏和实时数据仍需联网。
脚本会保留已有的有效组件，从本机常见胡桃目录查找缺失文件，核对复制结果并更新本地 SHA-256 清单。通过 0.2.5 旧脚本升级后，启动器会在首次运行时补做同步。已经是最新版时也可以重新运行脚本重试。
-CheckOnly 仅检查版本，不改动本地文件。-SyncLocalOnly 可离线重试同步。同步不会启动旧程序，也不会从其他仓库获取旧组件。请仅使用可信的旧安装。本机缺少有效副本时无法补齐文件，校验成功也不代表组件与游戏版本兼容。

许可
应用许可证见 LICENSE.txt。独立帧率组件采用 34736384/genshin-fps-unlock v3.6.1，遵循 MIT 许可证。原许可证位于 App\FpsUnlocker\LICENSE-genshin-fps-unlock.txt。
https://github.com/34736384/genshin-fps-unlock/releases/tag/v3.6.1

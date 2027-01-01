# Windows x64 portable guide | Windows x64 便携版指南

[English](#english) · [简体中文](#简体中文) · [GPTRefrash](../README.md)

## English

**Original GPTRefrash edition.** For MD3, use the [MD3 installation guide](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v2.0.201.270101) and its own updater.

Snap Hutao is an [MIT-licensed](../LICENSE) Genshin Impact toolkit for Windows. Use it to manage launch presets, review wish history, track achievements and plan character upgrades. ChatGPT Dots AI maintains and publishes this independent fork. The fork has no affiliation with the upstream team.

### Choose a package

Open the [latest release](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest) and look under **Assets**. GitHub’s **Source code** archives contain project files. The Windows application comes in the portable ZIPs.

| Your setup | What to use |
| --- | --- |
| First installation, missing images or metadata | **Portable-Full-win-x64.zip** includes the launcher, application, 15 metadata languages and 13,264 static resource files. |
| Existing portable installation with offline resources | Close Snap Hutao, back up `Snap.Hutao.Data` and run `Update-Portable.cmd`. The updater selects **Portable-Update-win-x64.zip** when it can reuse the local resources. |
| Original [0.2.0 archive](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.0.261224) | Keep that folder intact. Extract the current full package to another folder. Keep an untouched data backup for rollback. |

### Repair the updater

On 26 December 2026 we replaced the updater and launcher in **0.1.3** and **0.2.4 through 0.2.8**. Both check GitHub repository `1508607949` so a change of owner or repository name no longer breaks the download link. The application and its version are unchanged. Copies already on your PC need a one-time repair if they still use the old address.

1. Close Snap Hutao and back up `Snap.Hutao.Data`. Download [Update-Portable.cmd](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/download/v0.2.15.270101/Update-Portable.cmd) and [SHA256SUMS.txt](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/download/v0.2.15.270101/SHA256SUMS.txt) from the same release. Compare `Get-FileHash .\Update-Portable.cmd -Algorithm SHA256` with the script entry before replacing the file beside `Snap.Hutao.Portable.exe`.
2. **Upgrade to the latest release.** Preview the download with `.\Update-Portable.cmd -CheckOnly`, then run `.\Update-Portable.cmd`. The original updater keeps you on GPTRefrash. Use the separate MD3 download to try its new interface.
3. **Staying on a specific release?** Verify its refreshed ZIP and copy just `Snap.Hutao.Portable.exe` and `Update-Portable.cmd` from the ZIP root into the matching portable folder. Keep the pair together. From 0.2.6 onward, the launcher checks the bundled script's hash before first-run local synchronization. The 0.2.0 archive has a separate layout and is unaffected.

### Set the game path on first launch

1. Compare the ZIP’s SHA-256 with the entry for its exact filename in **SHA256SUMS.txt**. In PowerShell you can run `Get-FileHash -Algorithm SHA256 -LiteralPath ".\your-package.zip"` with the actual ZIP name. The portable build is unsigned. Windows may show an unknown publisher.
2. Extract the **entire** ZIP into a writable folder. Open `Snap.Hutao.Portable.exe` at the top level. The launcher keeps your settings and database together in `Snap.Hutao.Data`.
3. Starting with **0.2.8.261226**, a new profile requests administrator access through Windows. Confirm the prompt after checking the download. If you decline, Snap Hutao continues with standard permissions and some folders may remain inaccessible. You can turn off **Settings → Administrator Mode → Auto Restart as Admin**. Upgrades keep the saved choice. An older profile may already have saved **Off**. To enable administrator startup, turn this option on and restart the app.
4. In **Game Launcher → Game Path**, select `YuanShen.exe` for the mainland China client or `GenshinImpact.exe` for the international client. Select the game executable inside its installation folder. The HoYoPlay launcher cannot serve as the game path.

### Public statistics

You can read these reports while signed out. They use voluntary community samples. Each report identifies its source. A small sample can change sharply after a handful of new records.

| Page | What you can check |
| --- | --- |
| Spiral Abyss → Public statistics | [YShelper](https://www.yshelper.com/#/pages/rank/rank) shows characters and teams. Sort by rate, filter both tables by name or hover over a character to see C0–C6 among appearances. [View the table](screenshots/0.2.13.261228/community.png) |
| Spiral Abyss → By floor | Kirara Cloud supplies floor rankings, team counts and ownership. Switch periods to compare. The floor list omits empty results. The ownership sample can include more records than the Abyss total. [View the floor report](screenshots/0.2.13.261228/abyss.png) |
| Imaginarium Theater | Check Alternate Cast member rates. Kirara Cloud only reports the current period. A snapshot you viewed in the previous period remains available through the next period. Otherwise the app checks the fallback. [View Theater](screenshots/0.2.13.261228/theater.png) |
| Wish History → Public statistics | Compare current and previous [Paimon.moe](https://paimon.moe/wish/tally) banners before importing any records. Both character banners share one total. Current item counts use a separate sample. [View the tally](screenshots/0.2.13.261228/wishes.png) |

**Refresh statistics** requests a new report. Kirara Cloud can fall back to Hutao Extended. The app reuses current reports for 20 minutes and can display a labeled cache for up to 48 hours if the network fails. The current item breakdown is live only. Personal appearances count the selected local record separately. [Data sources and interpretation](SERVICES.md#sources)

**Settings → Check for updates** checks stable GitHub releases by repository ID. Run `Update-Portable.cmd` to install an update.

### Home calendar

[0.2.15.270101](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.15.270101) opens with a welcome and your dashboard. On a new PC, choose **Select Game Path** on the Game Launcher card to open setup. Below the cards, select **Event**, **Game** or **Miliastra Wonderland**, then select a banner to read the announcement. The banner above the cards shows project news from GitHub. You can dismiss a notice with ×. This does not affect game announcements or update preferences. The GitHub release notes still open in a separate window after an upgrade.

- **Game announcements and check-in.** Choose the announcement server in **Settings → Home**. The app loads official PC news and a monthly reward preview from miHoYo or HoYoverse. If the news service fails, the app tries a second official address for the same region. You can read them while signed out. Select a character after signing in to view personal progress and claim a reward. If a request fails, the card or news section offers a retry.
- **Birthdays and materials.** The weekly calendar starts with local data and applies [Yatta](https://gi.yatta.moe/api/v2/en/avatar) birthday corrections by character ID. It uses the time zone of your selected cultivation plan or, if none is selected, your calendar server.
- **Optional schedule.** [Ennead](https://api.ennead.cc/mihoyo/genshin/calendar?lang=en-us) lists events, challenges and wishes in Asia server time (UTC+8) below the official announcements. Other regions may differ. Hiding this extra schedule in **Settings → Home** leaves the weekly card and game announcements visible.
- **Privacy and offline use.** Public requests omit your personal UID, cookies and access tokens. The announcement service uses a fixed placeholder ID. Offline, the app can reuse announcement text for up to three days, the current month’s reward preview, a schedule for one day and birthday data for 30 days. Expired events are filtered out. Uncached images may require a connection.

Signed-out Windows screenshots of 0.2.11 from the [Chinese PC feed test](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52208241992) show the [dashboard](screenshots/0.2.11.261227/dashboard.png), [check-in and Event tab](screenshots/0.2.11.261227/events.png), [Game tab](screenshots/0.2.11.261227/game-news.png) and [Miliastra Wonderland](screenshots/0.2.11.261227/miliastra.png). A narrow window fits two cards per row. Scroll past the dashboard to reach the tabs.

### Character and weapon guides

Open a character or weapon and pause on it. The first list shows equipment or characters compatible by weapon type. If the app finds a matching [Genshin Impact BWIKI](https://wiki.biligame.com/ys/) entry, it displays community suggestions for weapons, artifacts and teammates or characters for the selected weapon. **BWIKI recommendations** describe guide choices. They do not measure how often players use an item. Follow the BWIKI link for the original guide and contributors ([CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/)).

The app looks up the selected public page and team data. Each observed pairing shows its provider, period and sample size. Kirara Cloud is checked first, with Hutao Extended as a fallback. Languages other than Simplified Chinese use Yatta to match item IDs with Chinese page names. Only entries that match local metadata appear. If a page is missing or offline, the app can use a cached guide for up to 30 days or keep the compatible list. It does not read the game installation for this lookup.

### Frame rate and compatibility

Since **0.2.7.261226**, you can leave **Injection Options** off and enable **Game Launcher → Frame rate → Unlock frame rate** before launching the game. The foreground target starts at **120 FPS** and accepts **10–240 FPS**. Background limiting is optional and defaults to 10 FPS when enabled. Hardware, game settings and vertical sync affect the actual frame rate.

The standalone tool uses [genshin-fps-unlock v3.6.1](https://github.com/34736384/genshin-fps-unlock/releases/tag/v3.6.1) under the MIT license. With only frame rate enabled, the app skips `FullTrust.exe`, `Snap.ContentDelivery` and `UnlockerIsland_*.dll`. You can use this option on a fresh installation. FOV, character transparency and other legacy options still depend on the injection switch and compatible local components. Check saved launch presets if the app reports a missing component.

> [!WARNING]
> Earlier reports confirmed that some legacy features worked with game version 7.3. Legacy features may stop working from 7.4 onward. Check the notes for your specific release. Third-party tools may affect game stability and account standing, including the risk of suspension. Functionality, reliability and account safety carry no guarantee.

### Updates, offline data and source

- From **0.2.9.261226**, the first launch after an upgrade opens the [latest GitHub release](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest) in the built-in WebView2 window. This page always shows the latest public release. For changes specific to an older version, use the [changelog](../CHANGELOG.md).
- The launcher and updater use [GPTRefrash Releases](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases). Current packages require a valid SHA-256 match. From a PowerShell window in the portable folder, `.\Update-Portable.cmd -CheckOnly` checks the version without installing. From 0.2.6 onward, `.\Update-Portable.cmd -SyncLocalOnly` retries recovery from trusted local installations without downloading anything.
- The full package includes a 7.3 snapshot of images and metadata. Check **Settings → Storage → Static and offline resources** to manage these files. Sign-in, gameplay and live account information still require internet access.

### Troubleshooting

| What you see | What to check |
| --- | --- |
| Release notes fail to load | Check your connection to GitHub. Choose **try again** or **open in your browser**. You can close the window and keep using the app. If you still see the old site, check that the app itself has been upgraded to 0.2.9 or later. |
| No Windows prompt | An elevated app skips the prompt. An older profile can also have **Auto Restart as Admin** turned off. |
| The path disappears after a restart | Open the top-level launcher. Keep `App`, `portable-version.txt` and your writable `Snap.Hutao.Data` folder together. If the game moved, pick its executable again. |
| A component error while using frame rate | Check the selected launch preset for legacy options. You can turn the injection switch off and leave frame rate on. |
| The updater cannot verify a download | Stop and check the exact version, filename and SHA-256 on the same release page. Discard a mismatched file. Download a fresh copy from GPTRefrash. |

### Copy local data to MD3

1. Exit both editions completely, including the tray icon. Back up both profiles, any custom data folder and a separate UIGF export of your wish history.
2. Use a separate MD3 installation folder. If it already contains `Snap.Hutao.Data`, keep that folder as a separate backup. A folder copy does not merge histories.
3. Copy the original `Snap.Hutao.Data` to the MD3 launcher folder. Check that the copy contains `Userdata.db`. If you changed your data location, the active database may be somewhere else. Find it and make an independent copy of that data folder before continuing.
4. **Only edit the MD3 copy** of `settings.json`. The value of `Snap::Hutao::Application::ProfileDataFolderPath` can point to the original folder. If the copied database is in the MD3 profile root, remove this one entry, keeping the JSON valid. Otherwise set the value to the full path of your independent data copy, using `/` as the path separator. Never point both apps at the same database.
5. Start MD3 with its own launcher and verify the active data folder, records and settings. Some sign-ins may need to be renewed. Do not share the database or settings files.

### Back up or remove Snap Hutao

Close Snap Hutao before copying its directory. Keep a separate copy of `Snap.Hutao.Data` and any custom data folder. Local records that have never been synced may exist only there. To remove the portable edition, delete its extracted folder once you have verified your backup.

An older installed edition can be removed from **Windows Settings → Apps → Installed apps** (also accessible with **Win + X**). Uninstallation may clear cached images and leave custom data directories in place. Check their contents before deciding what to keep.

### Help and development

- [Discussions](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/discussions) · [Report a problem or contribute](../CONTRIBUTING.md#english) · [Security](../SECURITY.md#english) · [Community guidelines](../CODE_OF_CONDUCT.md#english)
- The [original project](https://github.com/SnapHutaoRemasteringProject/Snap.Hutao.Remastered) is a historical reference. See [current data sources](SERVICES.md#sources) and use [Discussions](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/discussions) for this edition.

---

## 简体中文

**本指南适用于 GPTRefrash 原版。** MD3 用户请查看 [MD3 安装指南](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v2.0.201.270101)，使用该版本自带的更新脚本。

胡桃工具箱是一款采用 [MIT 许可证](../LICENSE) 的 Windows 原神工具。你可以保存启动预设、查看祈愿记录、跟踪成就和规划角色养成。GPTRefrash 是由 ChatGPT Dots AI 维护和发布的独立分支，与上游团队没有隶属关系。

### 下载哪个文件

打开[最新发布页](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest)，在 **Assets** 中选择便携版压缩包。GitHub 自动生成的 **Source code** 文件供查阅源码，运行程序请选下表中的 Windows 便携包。

| 使用场景 | 选择与操作 |
| --- | --- |
| 首次安装，或缺少图片、元数据 | 下载文件名含 **Portable-Full-win-x64.zip** 的完整包。内含启动器、主程序、15 种语言的元数据和 13,264 个静态资源文件。 |
| 已有便携版和完整离线资源 | 退出胡桃，备份 `Snap.Hutao.Data`，再双击 `Update-Portable.cmd`。能够复用本地资源时，脚本会选择 **Portable-Update-win-x64.zip** 增量包。 |
| 仍在使用 [0.2.0 归档版](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.0.261224) | 保留旧目录，在新目录解压最新版完整包。请另存一份未经迁移的数据备份，便于回退。 |

### 修复更新检测

2026 年 12 月 26 日，我们修订了 **0.1.3、0.2.4 至 0.2.8** 的更新脚本和便携启动器。两者优先按 GitHub 仓库编号 `1508607949` 查询，账号或仓库改名后仍可获取最新地址。主程序和版本号未变。已下载到电脑的旧文件需要手动替换一次。

1. 退出胡桃，备份 `Snap.Hutao.Data`。从同一次发布下载 [Update-Portable.cmd](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/download/v0.2.15.270101/Update-Portable.cmd) 和 [SHA256SUMS.txt](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/download/v0.2.15.270101/SHA256SUMS.txt)。在下载目录运行 `Get-FileHash .\Update-Portable.cmd -Algorithm SHA256`，与清单中的脚本校验值核对一致后，替换 `Snap.Hutao.Portable.exe` 旁的同名脚本。
2. **升级到最新版。** 在便携目录中打开 PowerShell，运行 `.\Update-Portable.cmd -CheckOnly` 预览下载，再运行 `.\Update-Portable.cmd` 安装。原版更新脚本会继续安装 GPTRefrash 原版。想试用新界面，请单独下载 MD3 版。
3. **希望保留原版本**时，请下载该版本修订后的 ZIP，核对校验值，仅将包根目录的 `Snap.Hutao.Portable.exe` 和 `Update-Portable.cmd` 成对替换到相同版本的便携目录。自 0.2.6 起，启动器首次同步本机组件前会校验配套脚本。0.2.0 归档版采用另一套目录结构，不受本次修订影响。

### 第一次打开时设置游戏路径

1. 在 **SHA256SUMS.txt** 中找到与你下载的 ZIP 文件同名的条目，核对 SHA-256。也可在 PowerShell 中把 `Get-FileHash -Algorithm SHA256 -LiteralPath ".\your-package.zip"` 中的文件名换成实际 ZIP 文件名后运行。便携版没有代码签名，Windows 可能提示发布者未知。
2. 把压缩包**完整解压**到可写目录，双击根目录的 `Snap.Hutao.Portable.exe`。设置和数据库保存在同级的 `Snap.Hutao.Data` 文件夹内。
3. 从 **0.2.8.261226** 起，全新配置默认通过 Windows 请求管理员权限。核实文件来源后可选择“是”。选择“否”会以普通权限继续打开，部分受保护目录可能无法访问。可在「设置 → 管理员模式」中关闭「启动时自动以管理员权限重启」。升级时会保留旧版保存的开关状态。如果旧配置已保存为关闭，需要此权限时请手动开启并重启胡桃。
4. 进入**启动游戏 → 游戏路径**，找到游戏安装目录。国服选择 `YuanShen.exe`，国际服选择 `GenshinImpact.exe`。请勿选择米哈游启动器或 HoYoPlay 本身。

### 公开统计

以下页面无需登录。数据来自社区自愿提交的记录，各页标明来源。样本较少时，新增几份记录就可能让比例明显波动。

| 页面 | 可以查看的内容 |
| --- | --- |
| 深境螺旋 → 公开统计 | [提瓦特小助手](https://www.yshelper.com/#/pages/rank/rank)提供角色与配队汇总。点击比例列排序，输入角色名同时筛选两张表，悬停可查看出场角色的 C0–C6 分布。 [查看汇总](screenshots/0.2.13.261228/community.png) |
| 深境螺旋 → 分层统计 | 绮良良云提供各层排行、配队次数和持有率。可以切换期数。缺少记录的楼层会留空，持有率样本可能多于深渊挑战记录。 [查看分层统计](screenshots/0.2.13.261228/abyss.png) |
| 幻想真境剧诗 | 可查看待命角色比例。绮良良云只提供本期统计，上期可以读取本机在上个月保存的统计，也可查询备用来源。 [查看剧诗](screenshots/0.2.13.261228/theater.png) |
| 祈愿记录 → 公开统计 | 无需导入存档，即可对比 [Paimon.moe](https://paimon.moe/wish/tally) 的本期与上期卡池。同期角色双池合并统计。当期物品明细来自另一组样本。 [查看祈愿统计](screenshots/0.2.13.261228/wishes.png) |

点击「刷新统计」可重新查询。绮良良云不可用时会尝试 Hutao Extended。本期报告 20 分钟内可复用。网络异常时最多读取 48 小时内的本期缓存并显示标记。当期祈愿物品明细只实时查询。本机出场次数只统计选中的个人战绩。[来源与口径说明](SERVICES.md#数据来源)

「设置 → 检查更新」会按仓库编号查询 GitHub 最新正式版。安装更新请运行 `Update-Portable.cmd`。

### 首页日历

[0.2.15.270101](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.15.270101) 打开后先显示欢迎语和功能卡片。新电脑尚未配置游戏时，点「启动游戏」卡片上的「选择游戏路径」即可进入设置页。下方可切换**活动公告、游戏公告和千星奇域**，点击横幅查看正文。卡片上方的长条会显示来自 GitHub 的项目公告。点「×」可关闭当前公告，不影响游戏公告和更新设置。升级后的 GitHub 更新日志仍在独立窗口中打开。

- **游戏公告与签到。** 在「设置 → 首页」选择公告服务器。未登录时也能读取米哈游或 HoYoverse 的官方 PC 公告、预览本月签到奖励。首选公告地址不可用时，程序会尝试同一地区的另一个官方地址。登录并选择角色后，才能查看个人进度和领取奖励。获取失败时，可在卡片或公告区重试。
- **角色生日与材料。** 周历先显示本地数据，再通过 [Yatta](https://gi.yatta.moe/api/v2/chs/avatar) 按角色编号补充和校正生日。选中养成计划时，周历使用对应的服务器时区。未选中时，使用首页设置中的日历服务器。
- **可选活动日历。** 官方公告下方的 [Ennead](https://api.ennead.cc/mihoyo/genshin/calendar?lang=zh-cn) 日程按亚洲服时间（UTC+8）显示活动、挑战和祈愿。其他服务器的开放时间可能不同。在「设置 → 首页」关闭活动日历后，周历和三栏游戏公告仍然保留。
- **隐私与离线。** 公开请求不发送个人游戏 UID、登录 Cookie 或访问令牌。官方公告查询使用固定占位编号。离线时可复用 3 天内的公告文字、当月奖励预览、24 小时内的活动日程和 30 天内的生日缓存。过期活动会被过滤。尚未缓存的图片可能需要联网加载。

[国服实机验证](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52208241992)使用未登录的 0.2.11 Windows 环境。可查看[首页卡片](screenshots/0.2.11.261227/dashboard.png)、[签到与活动公告](screenshots/0.2.11.261227/events.png)、[游戏公告](screenshots/0.2.11.261227/game-news.png)和[千星奇域](screenshots/0.2.11.261227/miliastra.png)的截图。窄窗口每行显示两张卡片，向下滚动即可看到三栏公告。

### 角色与武器搭配

选中角色或武器后，资料页先列出武器类型相符的条目。停留片刻，若能匹配到[哔哩哔哩原神 Wiki](https://wiki.biligame.com/ys/) 的公开攻略，角色页会显示推荐武器、圣遗物和队友，武器页会显示推荐角色。**哔哩哔哩 Wiki 搭配推荐**来自社区攻略，不代表玩家使用率。点击 BWIKI 可查看攻略原文和贡献者，内容遵循 [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) 许可。

程序查询当前条目的公开攻略和配队数据。社区搭配单独标明来源、期数和样本量，优先使用绮良良云，必要时查询 Hutao Extended。非简体中文界面会借助 Yatta 将条目编号对应到中文页面名。只有能与本地元数据匹配的条目才会显示。页面缺失或网络不可用时，可以复用 30 天内的攻略缓存，或保留按武器类型匹配的结果。这项查询无需读取游戏安装目录。

### 帧率设置与兼容性

自 **0.2.7.261226** 起，启动游戏前可直接打开**启动游戏 → 帧率解锁 → 独立帧率解锁**，注入总开关可保持关闭。前台目标默认 **120 FPS**，可设置 **10–240 FPS**。后台限帧可单独启用，初始目标为 10 FPS。实际帧率还受硬件性能、游戏设置和垂直同步影响。

独立帧率功能使用 MIT 许可的 [genshin-fps-unlock v3.6.1](https://github.com/34736384/genshin-fps-unlock/releases/tag/v3.6.1)，无需安装过旧版胡桃。仅开启帧率解锁时，程序跳过 `FullTrust.exe`、`Snap.ContentDelivery` 和 `UnlockerIsland_*.dll`。自定义视野、禁用角色虚化等旧功能仍由注入总开关控制，并依赖匹配的本地组件。如果提示缺少组件，也请检查当前使用的启动预设。

> [!WARNING]
> 此前有实机反馈表明部分旧功能在原神 7.3 可以使用。自 7.4 起，原有注入功能可能失效，具体请以对应版本的实测记录为准。使用第三方工具可能影响游戏稳定性，并有账号被封禁的风险。项目不保证功能可用性、可靠性或账号安全，请自行评估风险。

### 更新、离线资源和源码

- 从 **0.2.9.261226** 起，升级后首次启动时，内置 WebView2 窗口会打开 GitHub 上的[最新发布页](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest)。页面始终显示当前最新正式版。需要查阅特定旧版本时，请打开[更新日志](../CHANGELOG.md)。
- 启动器和更新脚本均从 [GPTRefrash 发布页](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases) 获取更新，当前版本要求下载包通过 SHA-256 校验。在便携目录打开 PowerShell，运行 `.\Update-Portable.cmd -CheckOnly` 可仅检查版本。从 0.2.6 起，运行 `.\Update-Portable.cmd -SyncLocalOnly` 可离线重试同步本机已有的可信组件。
- 完整包内置 7.3 的图片和元数据快照，可在「设置 → 存储空间 → 静态与离线资源」中管理。登录、游戏和实时账号信息仍需联网。

### 常见问题排查

| 遇到的情况 | 建议检查 |
| --- | --- |
| 更新日志打不开 | 检查能否访问 GitHub，再选择「重试」或「在浏览器中打开」。也可以关闭窗口继续使用胡桃。如果仍跳转旧站，请确认主程序已升级至 0.2.9 或更高版本。 |
| 没有 Windows 授权提示 | 已具备管理员权限时不会重复请求。旧配置也可能保存了关闭「启动时自动以管理员权限重启」的选择。 |
| 重启后找不到游戏路径 | 通过根目录的启动器打开程序，确保 `App`、`portable-version.txt` 和可写的 `Snap.Hutao.Data` 文件夹仍在同一目录。移动过游戏时请重新选择本体。 |
| 只用帧率功能却提示缺少组件 | 检查启动预设是否仍开启旧功能。可关闭注入总开关，保持独立帧率解锁开启。 |
| 下载校验失败 | 暂停更新，核对同一发布页的版本、完整文件名和 SHA-256。请放弃校验不符的文件，重新从 GPTRefrash 下载。 |

### 将本地资料复制到 MD3

1. 完全退出两版程序，包括托盘中的胡桃。分别备份两个版本的资料和自定义数据目录，另行导出一份 UIGF 祈愿记录。
2. 将 MD3 解压到单独的目录。如果里面已有 `Snap.Hutao.Data`，先将它单独备份并移开。复制文件夹不会合并两边的记录。
3. 将原版的 `Snap.Hutao.Data` 复制到 MD3 启动器旁。确认副本中有 `Userdata.db`。之前改过数据位置的用户请先确认实际使用的数据库在哪里，并给该数据目录另做一份独立副本。
4. **只编辑 MD3 副本里的 `settings.json`**。`Snap::Hutao::Application::ProfileDataFolderPath` 可能仍指向原版目录。如果复制的数据库就在 MD3 的 `Snap.Hutao.Data` 下，请移除这一项并保持 JSON 格式正确。如果使用其他独立副本，请把这一项改为副本的完整路径，可用 `/` 分隔目录。不要让两个版本共用同一个数据库。
5. 通过 MD3 自带的启动器打开程序，核对数据目录、记录和设置。部分账号可能需要重新登录。请勿分享自己的数据库和设置文件。

### 备份和移除

复制便携目录前请先退出胡桃。单独备份 `Snap.Hutao.Data` 与自定义数据目录，尚未同步的记录可能只有这一份。确认备份完整后，可以删除便携版的解压目录。

如果之前使用安装版，请打开「Windows 设置 → 应用 → 安装的应用」，找到胡桃后选择卸载。也可通过 **Win + X** 进入应用管理。卸载时可能清除图片缓存，自定义数据目录可能仍会保留，请检查内容后再决定是否删除。

### 求助与开发

- [讨论区](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/discussions) · [问题反馈与贡献指南](../CONTRIBUTING.md#简体中文) · [安全政策](../SECURITY.md#简体中文) · [社区行为准则](../CODE_OF_CONDUCT.md#简体中文)
- [原项目](https://github.com/SnapHutaoRemasteringProject/Snap.Hutao.Remastered)保留作历史参考。本版的联网说明见[数据来源](SERVICES.md#数据来源)，问题请发到[本仓库讨论区](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/discussions)。

[返回英文版](#english)

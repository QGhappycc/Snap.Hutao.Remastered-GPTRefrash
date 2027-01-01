# Online features and troubleshooting · GPTRefrash 0.2.15.270101

[简体中文](#中文说明) · [Download the portable edition](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.15.270101) · [Discussions](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/discussions)

### Sources

Open **Spiral Abyss → Public statistics** to see the provider, period, sample size and character rates. This view works while signed out. The original Hutao Passport and cloud backup services remain offline. Back up your wish records locally before changing computers.

| Feature | Data source and fallback |
| --- | --- |
| Abyss characters and teams | [YShelper](https://www.yshelper.com/#/pages/rank/rank) publishes aggregate counts at `api.yshelper.com`. Only character names, counts and constellation shares are shown. |
| Abyss by floor, Theater, current wish items and equipment pairings | [Kirara Cloud](https://homa.snapgenshin.cn/doc/index.html) at `homa.snapgenshin.cn`. A matching [Hutao Extended](https://github.com/SnapHutaoExtended/Snap.Hutao.Extended.Server) report at `hutao.dakang233.com` can fill in if Kirara cannot supply a usable report. |
| Public wish totals | [Paimon.moe Wish Tally](https://paimon.moe/wish/tally) at `api.paimon.moe`. The app reads the dates from the [public banner list](https://github.com/MadeBaruna/paimon-moe/blob/main/src/data/banners.js) on GitHub as text, with [jsDelivr](https://cdn.jsdelivr.net/gh/MadeBaruna/paimon-moe@main/src/data/banners.js) as a mirror. It never runs the script. |
| Game data, images and guides | `static-hutao.dakang233.com` serves game metadata and assets. The [wangdage12 server](https://github.com/wangdage12/Snap.Server) at `htserver.wdg12.work` is a fallback for individual game PNG files. The metadata catalog includes community GitHub mirrors. |
| Project notices | [GitHub](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/blob/main/announcements/home.json) provides the Home banner. The app sends no account details or cookies. Offline, the last valid notices can appear for up to 24 hours, within their scheduled display times. |
| Home | miHoYo and HoYoverse supply game news and monthly check-in rewards. Ennead supplies event dates, and Yatta supplements birthdays and names. |
| Characters and weapons | Local game metadata, [Genshin Impact BWIKI](https://wiki.biligame.com/ys/), community pairings and guide links. |
| Backgrounds and portraits | Bing and HoYoPlay provide wallpapers. The daily selection rotates through launcher images. Public showcase lookups use Enka directly. |

#### Source checks on 28–29 December 2026

We tested the public API used by [wangdage12’s client](https://github.com/wangdage12/Snap.Hutao/blob/699623204f830095c9760ebf2158f024ec112a69/src/Snap.Hutao/Snap.Hutao/Core/IO/Http/HutaoHostHandler.cs). Game images loaded. On the same server, `Statistics/Overview`, the character rates, team combinations and Theater statistics returned HTTP 404. Character and weapon pairings returned empty lists. This edition uses that server as an image fallback and checks each statistics provider separately. The portable updater still reads releases from this repository.

On our [Windows test network](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52432032015), Hutao Extended still returned HTTP 403. Kirara Cloud and Paimon.moe both responded with public data. The client leaves HTTPS certificate and server access checks in place. Availability varies by network.

| Source | Observed coverage at the time of the check |
| --- | --- |
| YShelper | 67,431 valid records for 16 December and 55,386 for 16 November. These are overall samples. |
| Kirara Cloud · Abyss | Period #126 had 36 Abyss records out of 52 ownership records. Period #125 had 34 out of 47. Floors 10–12 had entries in both periods. The API listed floor 9 with empty rankings. |
| Kirara Cloud · Theater | 21 records and 48 Alternate Cast members for period #32. No separate previous period was available. |
| Paimon.moe | 13,523,625 wishes from 109,165 contributors on the character banners and 4,136,578 from 66,201 on the weapon banner. The same person may appear in both groups. |
| Kirara Cloud · wish items | 265 current-event pulls. The service also reports a much larger all-time count, which the app excludes. |

Counts change over time. The app cannot recover floor-level results from a global leaderboard or a missing season from an older ranking. It keeps the two Abyss views separate.

### Abyss

**Public statistics** opens [YShelper](https://www.yshelper.com/#/pages/rank/rank). Select a rate heading to sort. Enter a character name to filter both characters and teams. Hover over a character for appearances, owners, valid records and C0–C6. Constellations cover only characters who appeared. The team table separates first-half and second-half counts.

| Column | Calculation using this source alone |
| --- | --- |
| Usage | Character appearances divided by records owning that character |
| Appearance | Character or team uses divided by valid records |
| Ownership | Records owning the character divided by valid records |

The client calculates the displayed percentages from counts. Rounding can differ from the provider's website. Team icons in the feed are matched as identifiers. The app uses local portraits and omits lineups it cannot identify.

**By floor** checks Kirara Cloud first. The summary, usage, appearances, ownership, constellation breakdown and teams all come from one provider for that period. Team numbers are battle counts. For each floor the provider calculates usage among owners and appearances among records for that floor. Its overall ownership figure includes records without a matching Abyss run. The app only shows a change when it can match the same provider, consecutive periods, floor and character.

The period changes on the 16th at 04:00 UTC+8. **Previous** switches the period and **Refresh statistics** requests a new report. The app checks the reported start date for YShelper and schedule IDs for Kirara Cloud and Hutao Extended. Reports with 1–29 records carry a small-sample warning. None of these samples covers every player.

A local summary on By floor counts characters in your selected personal record, at most once per battle. It lists up to four characters and identifies the record's own period.

The app can reuse a report for 20 minutes. When a request fails, it can show a labeled cache from the same period for up to 48 hours. If the service reports no samples, the page says so. If the request fails or the period is invalid, check the PC clock and network, then refresh. A blank floor or a missing comparison cannot establish a zero usage rate.

### Theater

The period starts on the 1st at 04:00 UTC+8. Kirara Cloud returns the current period even when asked for a previous one. **Previous** checks the snapshot you saved by opening this page last month. It checks the schedule and timestamp, and only shows that snapshot during the immediately following period. Check the timestamp for how far the period had progressed. Otherwise the app checks Hutao Extended. Without the requested period it shows an empty or unavailable status. The personal summary counts appearances by round in your selected local record.

### Wishes

Open **Wish History → Public statistics** with or without a local archive. The [Paimon.moe table](https://paimon.moe/wish/tally) shows the number of contributors, pulls and five-star items, plus the average and median pull count for a five-star. Both concurrent character banners share one row. The weapon and Chronicled rows have separate totals. Each row shows its own dates in UTC+8 and update time in your local time.

**Previous** selects the last banner in each category that ended within the past 45 days. This can include a recent Chronicled Wish even if none is currently open. The app checks the banner dates against the daily series. Only the matching banner ID can reuse a cached tally for up to 48 hours. An unavailable pool cannot silently take another pool's place.

Kirara Cloud or Hutao Extended supplies current item details in a separate section. This response has no reliable banner ID. The app fetches it live and hides it when you select the previous period. The samples may overlap. They cannot predict your next pull. The old personal pull predictor still lacks a compatible distribution.

Import, refresh and export personal history separately. Keep a private UIGF backup. The retired cloud service cannot restore a lost archive.

### Accounts

Use the account selector to sign in to miHoYo or HoYoLAB and select the correct server and character. Hutao Passport, remote wish backups, record uploads and old account benefits have no compatible replacement here. There is no account transfer. Keep older local data until you have checked your imports.

### Home

Select the server in Home settings. Event, Game and Miliastra Wonderland tabs open official announcements. The banner above the cards shows project news from GitHub. You can dismiss a notice with ×. This does not affect game announcements or update preferences. The weekly card uses local data first. Ennead follows the Asia schedule, which can differ from your server. Without a selected character, the check-in tile previews rewards only.

### Launch

Extract the whole Full ZIP. Run `Snap.Hutao.Portable.exe` and select `YuanShen.exe` or `GenshinImpact.exe` in Game Launcher. Frame-rate unlock works independently of Injection Options. The default target is 120 FPS and the accepted range is 10–240. Other optional game changes can require additional components and carry account and compatibility risks.

### Achievements

Choose the correct archive before importing achievements. Export a backup first. An unavailable legacy upload service does not remove your local archive.

### Notes

Select a game account and enable the required record visibility in the official service. If daily notes stop refreshing, check the selected character, sign-in status and the official service first.

### Characters

Personal data follows the selected account. A public Enka showcase lookup needs the player's UID and can only return information the player made visible. The reference pages also work without an account.

### Planning

Add characters and weapons from the reference pages. Check target levels and owned materials before relying on a cost estimate. Refresh game metadata if a newly released item is missing.

### Wiki

The equipment list starts with local compatibility. BWIKI guides and observed community pairings have separate sources. Refer to the linked guide for its author and context. [BWIKI contributors](https://wiki.biligame.com/ys/) publish under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).

### Settings

Use Settings to check language, data location and administrator preferences. **Check for updates** shows the latest original edition on GitHub with a published Full ZIP. It does not install an update. The data source link opens this guide. If a service fails, record the page, period, region, time and whether a cache label appeared. Leave TLS verification enabled.

### Updates

Close the app, copy `Snap.Hutao.Data` to a safe place, then use `Update-Portable.cmd` from that edition's own folder. For new installations use the Full ZIP. Compare the download's SHA-256 with `SHA256SUMS.txt` on the [release page](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases). The binaries are unsigned. Only elevate an installation you trust.

### Loopback

If an official sign-in page cannot reach its local callback, check the system proxy, firewall and WebView2 installation. Use the built-in account flow. Never paste a sign-in URL or token into a public report.

### Terms

This is a community-maintained Windows tool. The repository's [MIT license](../LICENSE) covers the code it identifies. Third-party services, game content and bundled components retain their respective terms. Review the game's conditions before using optional features.

### Privacy

The public statistics reader sends no player UID, account cookies, authorization token or personal record. Service operators can see ordinary request information such as your IP address. Official account features use the selected account. Enka showcase requests include a UID. External links open the selected site. Other app functions can use local caches and diagnostic reporting. Protect your data folder, crash reports and exported files.

### Feedback

Search the local help titles in Feedback or open [GitHub Discussions](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/discussions). Include the portable version and reproduction steps. Remove UIDs, passwords, cookies, QR codes, tokens, personal paths and private logs.

### Support

Use the [release history](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases) to identify your version. Reports with the exact sample label and floor help distinguish a network failure from an empty period. This build does not sell access to legacy services.

## 中文说明

[回到英文说明](#sources) · [下载便携版](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.15.270101) · [讨论区](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/discussions)

### 数据来源

打开「深境螺旋 → 公开统计」，无需登录即可查看来源、期数、样本量与角色比例。原胡桃通行证和云备份仍不可用，换电脑前请先导出本机祈愿记录。

| 功能 | 来源与备用方案 |
| --- | --- |
| 深境螺旋的角色与配队汇总 | [提瓦特小助手](https://www.yshelper.com/#/pages/rank/rank)通过 `api.yshelper.com` 提供社区样本统计。 |
| 深境螺旋分层统计、幻想真境剧诗、当期祈愿物品与装备搭配 | 优先查询[绮良良云](https://homa.snapgenshin.cn/doc/index.html)（`homa.snapgenshin.cn`）。需要备用报告时再查询 [Hutao Extended](https://github.com/SnapHutaoExtended/Snap.Hutao.Extended.Server)（`hutao.dakang233.com`）。 |
| 祈愿汇总 | [Paimon.moe Wish Tally](https://paimon.moe/wish/tally)（`api.paimon.moe`）。客户端从 GitHub [公开卡池目录](https://github.com/MadeBaruna/paimon-moe/blob/main/src/data/banners.js)中提取日期，可回退到 [jsDelivr](https://cdn.jsdelivr.net/gh/MadeBaruna/paimon-moe@main/src/data/banners.js) 镜像。只按文本读取，不执行脚本。 |
| 游戏数据、图片与攻略 | `static-hutao.dakang233.com` 提供元数据和静态资源。单张游戏 PNG 可从 [wangdage12 的服务端](https://github.com/wangdage12/Snap.Server) `htserver.wdg12.work` 补取，元数据目录也收录了 GitHub 社区镜像。 |
| 项目公告 | 首页长条读取 [GitHub](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/blob/main/announcements/home.json) 上的公开公告，不附带账号信息或 Cookie。离线时最多使用 24 小时内的有效缓存，过期公告自动隐藏。 |
| 首页 | 米哈游和 HoYoverse 提供游戏公告及月度签到奖励，Ennead 提供活动日历，Yatta 补充生日和名称。 |
| 角色与武器资料 | 本地元数据、[原神 BWIKI](https://wiki.biligame.com/ys/)、社区搭配样本与攻略链接。 |
| 背景与头像 | 必应和米哈游启动器提供壁纸，每日图片从启动器图片中轮换。查询公开角色展柜时直连 Enka。 |

#### 2026 年 12 月 28 日至 29 日换源验证

我们按 [wangdage12 客户端的配置](https://github.com/wangdage12/Snap.Hutao/blob/699623204f830095c9760ebf2158f024ec112a69/src/Snap.Hutao/Snap.Hutao/Core/IO/Http/HutaoHostHandler.cs)查询了它使用的公开接口。游戏图片可以下载，同一服务的 `Statistics/Overview`、角色比例、队伍组合和剧诗统计均返回 HTTP 404，角色与武器搭配返回空列表。本版保留它作为图片备用源，统计数据按功能单独选源。便携版仍从本仓库检查更新。

[Windows 测试机](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/actions/runs/52432032015)访问 Hutao Extended 时仍收到 HTTP 403，同一网络能正常读取绮良良云和 Paimon.moe。客户端保留 HTTPS 证书校验并遵守服务器访问限制。不同网络上的实际可用情况可能不同。

| 数据源 | 验证时的覆盖情况 |
| --- | --- |
| 提瓦特小助手 | 12 月 16 日、11 月 16 日开始的两期分别有 67,431 和 55,386 份有效记录，覆盖整体汇总。 |
| 绮良良云 · 深渊 | 第 126 期有 36 份深渊记录、52 份持有率样本，第 125 期分别为 34 份和 47 份。两期都有第 10 至 12 层数据。接口列出了第 9 层，但排行为空。 |
| 绮良良云 · 剧诗 | 第 32 期有 21 份记录、48 名待命角色。没有单独的上期统计。 |
| Paimon.moe | 同期角色双池有 109,165 名参与者、13,523,625 抽。武器池有 66,201 名参与者、4,136,578 抽。同一人可以同时参与两组统计。 |
| 绮良良云 · 祈愿物品 | 当期合计 265 抽。接口还返回了更大的历史总抽数，程序只统计当期物品数量。 |

以上是查询时的快照，数字会随时间变化。客户端将两种深渊统计分开展示，不从全服排行推算单层数据，也不会用其他期数填补缺失的报告。

### 深境螺旋

**公开统计**显示[提瓦特小助手](https://www.yshelper.com/#/pages/rank/rank)的汇总样本。点击比例列名可排序，输入角色名称可同时筛选角色和队伍。鼠标悬停在角色行上可查看出场数、持有数、有效样本量和 C0–C6 分布。命座分布只计算出场角色。队伍页单列上半和下半次数。

| 列名 | 同一来源内的计算方式 |
| --- | --- |
| 使用率 | 角色出场数 ÷ 持有该角色的记录数 |
| 出场率 | 角色或队伍出场数 ÷ 有效样本量 |
| 持有率 | 持有该角色的记录数 ÷ 有效样本量 |

程序按原始次数计算百分比，四舍五入后可能和原站略有差异。配队中的头像地址仅用来匹配角色，展示时使用本机图标，无法识别的队伍会跳过。

**分层统计**优先查询绮良良云。每一期的概览、使用率、出场率、持有率、命座分布和配队来自同一来源。配队数字表示上场次数。分层使用率的分母为该层的角色持有记录数，分层出场率的分母为该层总记录数。整体持有率样本还包括没有相应深渊战绩的记录。只有数据源相同、期数相邻且楼层和角色能对应时，才显示分层比例的变化。

统计期数按北京时间每月 16 日 04:00 切换。点击「上期」可比较不同期数，点击「刷新统计」重新获取。提瓦特小助手按起始日期核对期数，绮良良云和 Hutao Extended 按期号核对。样本量在 1 至 29 份之间时会显示提示。各组统计均无法代表全部玩家。

分层统计页的本机摘要按所选个人战绩单独计算，标有对应期数，最多显示四名角色。每名角色每场战斗最多计一次。

20 分钟内可复用已获取的报告。联网失败时可回退到 48 小时内的同一期缓存，页面会标明缓存状态。“暂无公开样本”表示服务返回空数据。若提示获取失败，请先核对电脑日期、网络，再点击刷新。缺失数据不能解读成使用率为零。

### 幻想真境剧诗

每月 1 日北京时间 04:00 切换统计期数。绮良良云收到上期查询时仍会返回本期。点击「上期」时，会先检查上月打开此页面时自动保存的快照。快照的期号和时间必须同时匹配，且只在紧接着的下一期作为历史数据展示。请留意时间戳，近期保存的快照也可能缺少后续记录。若没有可用快照，再尝试 Hutao Extended。未取得对应报告时会显示空样本或暂时不可用。本机摘要按所选战绩的每一幕统计角色出场次数。

### 祈愿记录

无论是否已有本地存档，都可以打开「祈愿记录 → 公开统计」。[Paimon.moe 表格](https://paimon.moe/wish/tally)展示参与人数、祈愿总次数、五星数量，以及获得五星所需抽数的平均值和中位数。同期角色双池共用一行，武器与集录祈愿分别统计。卡池日期按 UTC+8 显示，更新时间使用电脑本地时间。

「上期」分别选择各类卡池在最近 45 天内结束的最后一期。即便当前没有集录祈愿，上期仍可能显示最近的集录祈愿。程序会对照每日统计检查卡池日期，只复用同一卡池编号的缓存，最长 48 小时。部分卡池不可用时，其他卡池仍可单独显示。

当期物品明细单独来自绮良良云或 Hutao Extended。该接口没有可靠的卡池标识，程序只实时查询，切到上期即隐藏。两组样本的参与者可能重叠，不能据此推算下次出货概率。原有的个人抽卡预测仍然缺少兼容的抽数分布。

个人记录的导入、刷新和导出独立进行。请妥善保管 UIGF 备份，停用的旧云服务无法恢复本机丢失的存档。

### 账号与云服务

从账号选择器登录米游社或 HoYoLAB，核对区服和角色。胡桃通行证、祈愿云备份、战绩上传和旧账号权益暂时没有兼容的替代服务，本版不会迁移账号。确认新存档完整后再处理旧数据。

### 首页与签到

在首页设置中选择区服。活动公告、游戏公告和千星奇域使用官方公告。卡片上方的长条会显示来自 GitHub 的项目公告。点「×」可关闭当前公告，不影响游戏公告和更新设置。每周卡片优先使用本地数据。Ennead 采用亚洲时区，其他区服请以游戏内时间为准。未选角色时，签到卡片仅预览奖励。

### 启动游戏

完整解压 Full 包并运行 `Snap.Hutao.Portable.exe`。在启动游戏页选择 `YuanShen.exe` 或 `GenshinImpact.exe`。独立帧率解锁无需开启注入总开关，前台默认 120 帧，可设 10–240 帧。其他可选功能可能需要额外组件，并有兼容性和账号风险。

### 成就管理与实时便笺

导入成就前选对存档并先导出备份。旧上传服务停用不会删除本机存档。实时便笺需要选择角色并在官方服务中开放相应记录。刷新异常时请核对角色、登录状态和官方服务。

### 我的角色与养成计划

个人数据跟随所选账号。Enka 查询需要 UID，只能获取已公开的角色展柜信息。未登录也能查看资料页并将角色、武器加入计划。核对目标等级和已有材料后再查看预计消耗。缺少新物品时先检查游戏元数据。

### 资料与攻略

装备列表优先展示本地可用项。BWIKI 攻略和社区搭配样本来源不同，攻略作者与适用条件请看原文。[原神 BWIKI 贡献者](https://wiki.biligame.com/ys/)采用 [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) 许可。

### 设置与更新

在设置中检查语言、数据目录和管理员启动偏好。点击「检查更新」只查询 GitHub 上的原版更新，并确认完整包已上传。此按钮只显示检查结果，不会自动安装。联网异常时请记录页面、期数、区服、时间和缓存提示，保持 TLS 校验开启。关闭程序并备份 `Snap.Hutao.Data` 后，在对应版本的便携目录中运行 `Update-Portable.cmd`。首次安装请用 Full 包，对照[发布页](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases)的 `SHA256SUMS.txt` 校验下载文件。程序未签名，请只给可信副本授予管理员权限。

### 本机回环与登录

官方登录页面无法回到客户端时，检查系统代理、防火墙和 WebView2。请使用内置账号流程，切勿在公开反馈中粘贴登录链接或令牌。

### 使用条款与隐私

本工具由社区维护。仓库中的 [MIT 许可证](../LICENSE)适用于其涵盖的代码，第三方服务、游戏内容与附带组件各有使用条款。使用可选功能前请阅读游戏相关规定。

公开统计读取不会附带玩家 UID、账号 Cookie、授权令牌或个人战绩。服务提供方可见 IP 地址等常规网络信息。官方账号功能会使用所选账号，Enka 公开展柜请求会携带 UID。外部链接会打开相应网站。程序其他功能可能使用本机缓存和诊断上报，请妥善保管数据目录、崩溃报告与导出文件。

### 反馈与支持

在反馈中心搜索本机帮助标题，或前往[本仓库讨论区](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/discussions)。请写明[版本](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases)、复现步骤、样本提示及楼层。请遮盖 UID、密码、Cookie、二维码、令牌、个人路径与私密日志。本版不售卖旧服务的访问权限。

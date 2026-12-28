# Online features and troubleshooting · GPTRefrash 0.2.12.261228

[简体中文](#中文说明) · [Download the portable edition](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.12.261228) · [Discussions](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/discussions)

### Sources

Open **Spiral Abyss → Statistics** to see the provider, period, sample size and available floors. This view works while signed out. The original Hutao Passport and cloud backup services remain offline. Back up your wish records locally before changing computers.

| Feature | Data source and fallback |
| --- | --- |
| Abyss, Theater, current wish event and optional equipment pairings | The [Hutao Extended server](https://github.com/SnapHutaoExtended/Snap.Hutao.Extended.Server) at `hutao.dakang233.com` provides community aggregates. Availability varies by period. |
| Game data, images and guides | `static-hutao.dakang233.com` serves game metadata and assets. The [wangdage12 server](https://github.com/wangdage12/Snap.Server) at `htserver.wdg12.work` is a fallback for individual game PNG files. The metadata catalog includes community GitHub mirrors. |
| Home | miHoYo and HoYoverse supply game news and monthly check-in rewards. Ennead supplies event dates, and Yatta supplements birthdays and names. |
| Characters and weapons | Local game metadata, [Genshin Impact BWIKI](https://wiki.biligame.com/ys/), community pairings and guide links. |
| Backgrounds and portraits | Bing and HoYoPlay provide wallpapers. The daily selection rotates through launcher images. Public showcase lookups use Enka directly. |

We checked the [wangdage12 client](https://github.com/wangdage12/Snap.Hutao) and its server. The image service worked, but a successful image request did not establish coverage of the statistics APIs. Public feeds are selected separately for each feature. Changing a source for data leaves the portable update repository unchanged.

### Abyss

1. Select the current or previous period. **Refresh** requests a new report. The server changes Abyss periods on the 16th at 04:00 UTC+8.
2. Check the sample count. A warning appears below 30 positive samples. The sample consists of community records and can be heavily biased. An omitted floor has no usable rows. No previous row means no change can be calculated.
3. Usage divides records using a character on that floor by records on that floor owning the character. Appearance divides by all records on that floor. Ownership and constellation shares describe the provider's sample. Team counts distinguish the two halves.
4. A local summary counts appearances in the selected personal record, at most once per battle. It lists up to four characters and has its own period label. These counts stay separate from the public rankings.

The app can reuse a report for 20 minutes. When a request fails, it can show a labeled cache from the same period for up to 48 hours. If the service reports no samples, the page says so. If the request fails or the period is invalid, check the PC clock and network, then refresh. A blank floor or a missing comparison cannot establish a zero usage rate.

### Theater

The period starts on the 1st at 04:00 UTC+8. The same refresh and cache rules apply to public backup character rates. The local summary counts appearances by round. Your own records still require the appropriate game account.

### Wishes

Import, refresh and export your personal history from Wish History. Keep a private copy in UIGF format. The public statistics tab can be empty even when your own history is complete. Current-event statistics have no reliable banner identifier, so the app does not reuse an older result after reopening the view. The retired cloud service cannot restore a missing local archive.

### Accounts

Use the account selector to sign in to miHoYo or HoYoLAB and select the correct server and character. Hutao Passport, remote wish backups, record uploads and old account benefits have no compatible replacement here. There is no account transfer. Keep older local data until you have checked your imports.

### Home

Select the server in Home settings. Event, Game and Miliastra Wonderland tabs open official announcements. The toolbox's temporary announcement is disabled. The weekly card uses local data first. Ennead follows the Asia schedule, which can differ from your server. Without a selected character, the check-in tile previews rewards only.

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

Use Settings to check language, data location and administrator preferences. **Check for updates** requests the latest stable release from GitHub using repository ID `1508607949`. It checks for an uploaded Full ZIP and displays the result without installing it. The data source link opens this guide. If a service fails, record the page, period, region, time and whether a cache label appeared. Leave TLS verification enabled.

### Updates

Close the app, copy `Snap.Hutao.Data` to a safe place, then use `Update-Portable.cmd` from the portable folder. For new installations use the Full ZIP. Compare the download's SHA-256 with `SHA256SUMS.txt` on the [release page](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases). The binaries are unsigned. Only elevate an installation you trust.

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

[回到英文说明](#sources) · [下载便携版](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.12.261228) · [讨论区](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/discussions)

### 数据来源

打开**深境螺旋**的统计页签，无需登录即可查看来源、期数、样本量和有记录的楼层。原胡桃通行证和云备份仍不可用，换电脑前请先导出本机祈愿记录。

| 功能 | 来源与备用方案 |
| --- | --- |
| 深境螺旋、幻想真境剧诗、当期祈愿与部分装备搭配 | [Hutao Extended 服务端](https://github.com/SnapHutaoExtended/Snap.Hutao.Extended.Server)的 `hutao.dakang233.com` 提供社区汇总数据，各期样本量会有差异。 |
| 游戏数据、图片与攻略 | `static-hutao.dakang233.com` 提供元数据和静态资源。单张游戏 PNG 可从 [wangdage12 的服务端](https://github.com/wangdage12/Snap.Server) `htserver.wdg12.work` 补取，元数据目录也收录了 GitHub 社区镜像。 |
| 首页 | 米哈游和 HoYoverse 提供游戏公告及月度签到奖励，Ennead 提供活动日历，Yatta 补充生日和名称。 |
| 角色与武器资料 | 本地元数据、[原神 BWIKI](https://wiki.biligame.com/ys/)、社区搭配样本与攻略链接。 |
| 背景与头像 | 必应和米哈游启动器提供壁纸，每日图片从启动器图片中轮换。查询公开角色展柜时直连 Enka。 |

本版参考了 [wangdage12 的客户端](https://github.com/wangdage12/Snap.Hutao)和服务端。实测其图片可用，深渊统计接口缺失，因此按功能分别选源。便携版更新继续使用本仓库。

### 深境螺旋

1. 可以切换本期和上期，点击**刷新**可重新请求。统计服务按北京时间每月 16 日 04:00 切换期数。
2. 先看样本量。有数据但不足 30 份时页面会提示样本较少。社区样本可能偏向特定玩家，不能推算全服情况。缺少记录的楼层不生成排行，缺少上期数据时不计算涨跌。
3. 使用率的分母是该层持有该角色的记录数，出场率的分母是该层全部记录数，分子都是该层使用过该角色的记录数。持有率和命座分布以数据源的样本为准，配队次数按上半、下半区分。
4. 本机摘要按所选个人战绩单独统计，标有对应期数，最多显示四位角色。每名角色每场战斗最多计一次，本机结果不会混入社区排名。

20 分钟内可复用已获取的报告。联网失败时可回退到 48 小时内的同一期缓存，页面会标明缓存状态。“暂无公开样本”表示服务返回空数据。若提示获取失败，请先核对电脑日期、网络，再点击刷新。缺失数据不能解读成使用率为零。

### 幻想真境剧诗

每月 1 日北京时间 04:00 切换统计期数。公开的后备角色统计沿用深渊的刷新和缓存规则。本机摘要按幕统计出场次数。查看自己的战绩仍需选择对应游戏账号。

### 祈愿记录

在祈愿记录页导入、刷新或导出个人记录，建议单独保存 UIGF 备份。即便个人记录完整，公开统计也可能暂无样本。当期统计缺少可靠的卡池标识，重新进入后不会复用旧卡池的缓存。旧云端无法恢复丢失的本机存档。

### 账号与云服务

从账号选择器登录米游社或 HoYoLAB，核对区服和角色。胡桃通行证、祈愿云备份、战绩上传和旧账号权益暂时没有兼容的替代服务，本版不会迁移账号。确认新存档完整后再处理旧数据。

### 首页与签到

在首页设置中选择区服。活动公告、游戏公告和千星奇域使用官方公告，工具箱临时公告仍关闭。每周卡片优先使用本地数据。Ennead 采用亚洲时区，其他区服请以游戏内时间为准。未选角色时，签到卡片仅预览奖励。

### 启动游戏

完整解压 Full 包并运行 `Snap.Hutao.Portable.exe`。在启动游戏页选择 `YuanShen.exe` 或 `GenshinImpact.exe`。独立帧率解锁无需开启注入总开关，前台默认 120 帧，可设 10–240 帧。其他可选功能可能需要额外组件，并有兼容性和账号风险。

### 成就管理与实时便笺

导入成就前选对存档并先导出备份。旧上传服务停用不会删除本机存档。实时便笺需要选择角色并在官方服务中开放相应记录。刷新异常时请核对角色、登录状态和官方服务。

### 我的角色与养成计划

个人数据跟随所选账号。Enka 查询需要 UID，只能获取已公开的角色展柜信息。未登录也能查看资料页并将角色、武器加入计划。核对目标等级和已有材料后再查看预计消耗。缺少新物品时先检查游戏元数据。

### 资料与攻略

装备列表优先展示本地可用项。BWIKI 攻略和社区搭配样本来源不同，攻略作者与适用条件请看原文。[原神 BWIKI 贡献者](https://wiki.biligame.com/ys/)采用 [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) 许可。

### 设置与更新

在设置中检查语言、数据目录和管理员启动偏好。点击「检查更新」会使用仓库编号 `1508607949` 查询 GitHub 最新正式版，并确认完整包已上传。此按钮只显示检查结果，不会自动安装。联网异常时请记录页面、期数、区服、时间和缓存提示，保持 TLS 校验开启。关闭程序并备份 `Snap.Hutao.Data` 后，在便携版目录运行 `Update-Portable.cmd`。首次安装请用 Full 包，对照[发布页](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases)的 `SHA256SUMS.txt` 校验下载文件。程序未签名，请只给可信副本授予管理员权限。

### 本机回环与登录

官方登录页面无法回到客户端时，检查系统代理、防火墙和 WebView2。请使用内置账号流程，切勿在公开反馈中粘贴登录链接或令牌。

### 使用条款与隐私

本工具由社区维护。仓库中的 [MIT 许可证](../LICENSE)适用于其涵盖的代码，第三方服务、游戏内容与附带组件各有使用条款。使用可选功能前请阅读游戏相关规定。

公开统计读取不会附带玩家 UID、账号 Cookie、授权令牌或个人战绩。服务提供方可见 IP 地址等常规网络信息。官方账号功能会使用所选账号，Enka 公开展柜请求会携带 UID。外部链接会打开相应网站。程序其他功能可能使用本机缓存和诊断上报，请妥善保管数据目录、崩溃报告与导出文件。

### 反馈与支持

在反馈中心搜索本机帮助标题，或前往[本仓库讨论区](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/discussions)。请写明[版本](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases)、复现步骤、样本提示及楼层。请遮盖 UID、密码、Cookie、二维码、令牌、个人路径与私密日志。本版不售卖旧服务的访问权限。

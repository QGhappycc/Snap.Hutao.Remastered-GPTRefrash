> [!WARNING]
> **About Snap Hutao Remastered · GPTRefrash**
>
> Snap Hutao brings game launch presets, wish history, achievements and character planning together in a portable Windows x64 app.
>
> - **Who maintains this fork?** ChatGPT Dots AI maintains and publishes GPTRefrash independently of the original Snap Hutao team. Third-party tools can affect the game and put your account at risk. Use them at your own discretion.
> - **Which files should I use?** Choose the full ZIP for a new installation. Existing users can back up `Snap.Hutao.Data` and run `Update-Portable.cmd`. Check the SHA-256 before opening the unsigned app. Starting with **0.2.8.261226**, new profiles request administrator access to help you set the game path. Windows handles consent. Your saved choice survives an upgrade.
> - **Where are the public statistics?** In [0.2.13.261228](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.13.261228), open **Spiral Abyss → Public statistics** for the YShelper overview. **By floor** and **Imaginarium Theater** check Kirara Cloud first. They show their own sample sizes and periods. [Sources and coverage](./docs/SERVICES.md#sources)
> - **Do I need to import my wishes?** You can open **Wish History → Public statistics** without an archive. Compare current and previous [Paimon.moe](https://paimon.moe/wish/tally) banners. The current item breakdown uses a separate sample. [Windows screenshot](./docs/screenshots/0.2.13.261228/wishes.png)
> - **Which services are still offline?** The old Hutao Passport, cloud wish backups and record uploads remain unavailable. Keep a private UIGF export. No account migration is required for public data.
> - **What appears on Home?** Home shows the welcome, dashboard and official Event, Game and Miliastra Wonderland tabs. You can preview monthly check-in rewards without signing in. Temporary toolbox notices stay off. The [calendar](./docs/PORTABLE.md#home-calendar) still shows birthdays and materials.
> - **How do equipment suggestions work?** Character and weapon pages match [BWIKI guides](https://wiki.biligame.com/ys/) to the bundled game data. The [guide](./docs/PORTABLE.md#character-and-weapon-guides) explains the difference between a recommendation and an item that fits the weapon type.
> - **Where are the release notes?** From **0.2.9.261226**, the update window opens the [latest GPTRefrash release](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest) on GitHub. If the page fails to load, retry or open it in your browser. If an older installation stopped finding updates after the rename, [replace its updater once](./docs/PORTABLE.md#repair-the-updater).
> - **What works without legacy components?** Turn on **Unlock frame rate** while leaving **Injection Options** off. The foreground target starts at **120 FPS** and accepts **10–240 FPS**. The portable build includes [genshin-fps-unlock v3.6.1](https://github.com/34736384/genshin-fps-unlock/releases/tag/v3.6.1). Earlier tests covered legacy features on game version **7.3**. Those features may stop working from **7.4** onward. This fork focuses on standalone frame rate support. Compatibility and account safety remain unverified for later game versions.
> - **Where is the source?** `main` preserves the application code archived on 23 December 2026. The `release/` branches contain the portable changes. You may fork the [MIT-licensed source](./LICENSE). Some releases also use a private snapshot. GPTRefrash follows **`0.2.x.YYMMDD`**.
>
> [Download for Windows x64](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest) · [Portable guide](./docs/PORTABLE.md#english) · [Changelog](./CHANGELOG.md) · [Discussions](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/discussions)
>
> **关于胡桃工具箱 GPTRefrash 分支**
>
> 胡桃工具箱把游戏启动预设、祈愿记录、成就管理和角色养成规划集中在一个 Windows x64 便携程序里。
>
> - **由谁维护？** GPTRefrash 由 ChatGPT Dots AI 独立维护和发布，与原胡桃团队无隶属关系。使用第三方工具可能影响游戏运行并带来账号风险，请自行评估。
> - **该下载哪个文件？** 新用户请选择完整包。已有便携版的用户可先备份 `Snap.Hutao.Data`，再运行 `Update-Portable.cmd`。程序未签名，打开前请核对 SHA-256。从 **0.2.8.261226** 起，新配置默认通过 Windows 请求管理员权限，方便首次设置游戏路径。升级会保留之前的选择。
> - **在哪里看公开统计？** 在 [0.2.13.261228](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v0.2.13.261228) 打开「深境螺旋 → 公开统计」查看提瓦特小助手的汇总。「分层统计」和「幻想真境剧诗」优先查询绮良良云，各自标明样本量和期数。[来源与覆盖范围](./docs/SERVICES.md#数据来源)
> - **需要先导入祈愿存档吗？** 无需存档即可打开「祈愿记录 → 公开统计」，比较 [Paimon.moe](https://paimon.moe/wish/tally) 的本期与上期卡池。当期物品明细另用一组样本。 [Windows 实机截图](./docs/screenshots/0.2.13.261228/wishes.png)
> - **哪些功能仍不可用？** 原胡桃通行证、云端祈愿备份和战绩上传仍不可用。请自行保管 UIGF 备份。查看公开数据无需迁移账号。
> - **首页现在显示什么？** 首页保留欢迎语、功能卡片和官方的「活动公告」「游戏公告」「千星奇域」。未登录也能预览当月签到奖励。临时工具公告保持关闭，[每周日历](./docs/PORTABLE.md#首页日历)保留角色生日和材料排期。
> - **搭配推荐从哪里来？** 角色和武器资料页将 [BWIKI 攻略](https://wiki.biligame.com/ys/)中的名称与本地数据核对。网络不可用时仍可查看缓存或按武器类型匹配的条目，详见[资料页说明](./docs/PORTABLE.md#角色与武器搭配)。
> - **在哪里查看更新日志？** 从 **0.2.9.261226** 起，升级后首次启动时，内置窗口会打开 GitHub 上的[最新发布页](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest)。若加载失败，可重试或在浏览器中打开。旧版因仓库改名检测不到更新时，请按[修复说明](./docs/PORTABLE.md#修复更新检测)替换一次更新脚本。
> - **没有旧版组件能用什么？** 注入总开关可以保持关闭，单独开启帧率解锁即可。前台默认 **120 FPS**，可设为 **10–240 FPS**。便携版内置 [genshin-fps-unlock v3.6.1](https://github.com/34736384/genshin-fps-unlock/releases/tag/v3.6.1)。旧版注入功能的实机反馈来自原神 **7.3**，从 **7.4** 起这些功能可能失效。后续维护以独立帧率解锁为重点，项目不保证兼容性或账号安全。
> - **源码在哪里？** `main` 保留 2026 年 12 月 23 日归档的程序源码，便携版改动在 `release/` 分支中维护。欢迎按 [MIT 许可证](./LICENSE) Fork 和构建公开源码。部分发行版另用了私有快照。GPTRefrash 继续采用 **`0.2.x.年月日`**，日期固定为六位数字。
>
> [下载 Windows x64 便携版](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest) · [安装与升级](./docs/PORTABLE.md#简体中文) · [更新日志](./CHANGELOG.md) · [讨论区](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/discussions)

---

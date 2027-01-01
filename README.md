> [!WARNING]
> **About Snap Hutao Remastered · GPTRefrash**
>
> ChatGPT Dots AI maintains and publishes GPTRefrash independently of the original Snap Hutao team. Third-party tools can affect game stability and **put your account at risk of suspension**. We cannot guarantee that features will work reliably or that your account will remain safe. Use them at your own discretion.
>
> Earlier tests covered some legacy injection features on Genshin Impact **7.3**. These features may stop working from **7.4** onward. You can use **Unlock frame rate** with **Injection Options** turned off.
>
> **关于胡桃工具箱 GPTRefrash 分支**
>
> GPTRefrash 由 ChatGPT Dots AI 独立维护和发布，与原胡桃团队无隶属关系。使用第三方工具可能影响游戏稳定性，并有**账号被封禁的风险**。项目不保证功能可用性、可靠性或账号安全，请自行评估风险。
>
> 此前的实机反馈表明，部分旧版注入功能在原神 **7.3** 中可以使用，从 **7.4** 起可能失效。如只需解锁帧率，可保持注入总开关关闭，单独开启「帧率解锁」。

# Snap Hutao Remastered · GPTRefrash

[English](#english) · [简体中文](#简体中文)

## English

Launch Genshin Impact, check daily tasks, review wish history and achievements, or plan character upgrades in one portable Windows x64 app.

| Choose an edition | What you get |
| --- | --- |
| **[GPTRefrash · Recommended](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest)** | The original interface and standard updates. Start here if you already use Snap Hutao. |
| **[Hutao GPT MD3](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v2.0.201.270101)** | An alternative layout with grouped navigation, a new dashboard and light or dark panels over your wallpaper. |

### Get started

1. Open **Assets** and download the ZIP ending in `Portable-Full-win-x64.zip` and `SHA256SUMS.txt` from the same release. Compare the ZIP's SHA-256 with the listed value using PowerShell `Get-FileHash`. These builds are unsigned.
2. Extract everything into a writable folder. **Keep each edition in its own folder.** Run `Snap.Hutao.Portable.exe` from the top level. Windows may ask for administrator access on first launch.
3. In **Game Launcher → Game Path**, select `YuanShen.exe` (mainland China) or `GenshinImpact.exe` (international).
4. In MD3, use the top of the side menu for launching and daily tasks. Expand the menu to see labels. Open **Settings → Appearance → Wallpaper Image** to select Bing Daily Wallpaper, Genshin Official Launcher Wallpaper or Local Random Image. Put just one picture in that folder for a fixed background. If the image stays the same, restart the app.

<details>
<summary>Where to change the MD3 theme and wallpaper</summary>

![MD3 Appearance settings with a local wallpaper in light mode](docs/screenshots/2.0.200.261231/appearance-en.png)

</details>

### Updates and backups

[Copy local records to MD3](docs/PORTABLE.md#copy-local-data-to-md3) using a separate data folder. A copied profile can still point to your original database.

Close the app, back up `Snap.Hutao.Data`, then run the `Update-Portable.cmd` in that edition's folder. To switch editions, close the running instance and open the other folder's launcher. Keep private UIGF exports of your wishes. Legacy cloud backups are unavailable.

[Portable guide for the original edition](docs/PORTABLE.md#english) · [Data sources](docs/SERVICES.md#sources) · [All releases](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases) · [License](LICENSE)

---

## 简体中文

胡桃工具箱是一款 Windows x64 便携应用，可以启动原神、查看实时便笺、管理祈愿和成就记录，也可以规划角色养成。

| 选择版本 | 适合谁 |
| --- | --- |
| **[GPTRefrash 原版 · 推荐](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/latest)** | 保留熟悉的操作布局，适合日常使用和原版用户升级。 |
| **[Hutao GPT MD3重构版](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases/tag/v2.0.201.270101)** | 想体验分组导航、新首页和随明暗主题变化的壁纸衬底，可以选择这个版本。 |

### 初次使用

1. 展开发布页的 **Assets**，下载文件名以 `Portable-Full-win-x64.zip` 结尾的完整包和同页的 `SHA256SUMS.txt`。程序未签名，请先用 PowerShell 的 `Get-FileHash` 核对压缩包的 SHA-256。
2. 将完整包解压到可写目录，**两个版本请分开存放**。双击根目录的 `Snap.Hutao.Portable.exe`。首次运行时，Windows 可能会询问是否授予管理员权限。
3. 打开「启动游戏 → 游戏路径」，国服选择 `YuanShen.exe`，国际服选择 `GenshinImpact.exe`。
4. 在 MD3 版中，侧栏顶部可以进入游戏启动和实时便笺，展开侧栏可查看完整名称。进入「设置 → 外观 → 背景图片」选择「必应每日一图」「官方启动器壁纸」或「本地随机图片」。想固定一张图，只需在所选文件夹中放入这一张图片。若背景没有立即切换，请重启程序。

<details>
<summary>查看 MD3 主题和背景图片的设置位置</summary>

![MD3 深色模式下的外观设置与本地壁纸选项](docs/screenshots/2.0.200.261231/appearance-zh.png)

</details>

### 更新和备份

[把本地记录迁移到 MD3](docs/PORTABLE.md#将本地资料复制到-md3) 时请单独核对数据目录。复制后的配置可能仍指向原版数据库。

退出程序，备份 `Snap.Hutao.Data`，再运行对应目录里的 `Update-Portable.cmd`。要切换版本，先退出当前程序，再打开另一目录的启动器。旧云备份服务已停用，建议单独导出并妥善保管 UIGF 祈愿记录。

[原版便携指南](docs/PORTABLE.md#简体中文) · [数据来源](docs/SERVICES.md#数据来源) · [所有版本](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/releases) · [许可证](LICENSE)

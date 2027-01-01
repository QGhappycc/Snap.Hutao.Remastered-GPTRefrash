# Home notices · 首页公告维护

[English](#english) · [简体中文](#简体中文)

## English

[Edit home.json on main](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/edit/main/announcements/home.json) and commit the change to `main`. No app release or tag is needed. The file is public. Never add credentials, private links or account data.

- **Send a notice** by inserting a new item at the top of `announcements`. Use a new `id` for each announcement. Keep the same ID for a typo fix to respect previous dismissals.
- **Choose an audience** with `target`. Use `all` for both editions, `original` for GPTRefrash, or `md3` for MD3. The first active item that matches wins. Closing it hides that item without showing the next one immediately.
- **Schedule or stop** with optional `startTime` and `endTime` in ISO 8601, including an offset or `Z`. The start is inclusive and the end exclusive. Set an item's `enabled` to `false` to skip it, or the top-level `enabled` to `false` to hide the whole banner. Keep the file in place.
- **Check delivery** on Home after reopening the app. The client checks on first opening Home and every 30 minutes while on Home. Returning to Home checks if a refresh is due. GitHub caches can delay updates. If the file is unreachable or invalid, a valid cached copy can be used for up to 24 hours. Expired notices are hidden locally.
- **Roll back** by restoring a known good version of this file from its GitHub history. Updating the feed changes neither the installed edition nor its update source.

### Example

```json
{
  "enabled": true,
  "announcements": [
    {
      "id": "guide-01",
      "target": "all",
      "type": "info",
      "message": {
        "en": "Find setup tips and answers in the guide.",
        "zh-CN": "安装和使用遇到问题，可以查看使用指南。"
      },
      "buttonText": { "en": "Open guide", "zh-CN": "查看指南" },
      "url": "https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash#readme",
      "dismissible": true
    }
  ]
}
```

## 简体中文

[点这里编辑 main 分支的 home.json](https://github.com/QGhappycc/Snap.Hutao.Remastered-GPTRefrash/edit/main/announcements/home.json)，编辑完成后点 **Commit changes**，提交到 `main` 即可。无需重新编译、发版或改标签。文件公开可读，请勿写入账号、密钥或私人链接。

1. **发新公告**。在 `announcements` 数组最前面插入一条，使用新的 `id`。只改错别字时沿用旧 ID，已经关闭过的用户就不会被重复打扰。
2. **选版本**。`target` 填 `all` 两版都能看，填 `original` 仅 GPT 原版，填 `md3` 仅 MD3。按从上到下的顺序显示第一条符合条件的公告。用户点「×」后不会立刻弹出下一条。
3. **定时切换**。`startTime` 和 `endTime` 可省略。请带时区，例如 `2027-01-08T00:00:00+08:00` 表示北京时间 1 月 8 日零点。到开始时间显示，到结束时间隐藏，再按顺序选择下一条。
4. **撤下公告**。将单条的 `enabled` 改为 `false` 可以略过该条。将文件最外层的 `enabled` 改为 `false` 可以隐藏整个横幅。保留文件，删除文件会使离线回退生效。
5. **确认效果**。重新打开应用进入首页。首页首次打开时会检查，停留期间每 30 分钟检查一次，返回首页时如已到期也会检查。GitHub 的缓存可能带来几分钟延迟。离线或文件格式错误时，最多使用 24 小时内的有效缓存，过期公告仍会自动隐藏。
6. **恢复旧公告**。到文件的 History 中找到上一次正确内容，复制回来重新提交。改公告不会改变版本更新渠道。

### 字段速查

| 字段 | 写法 |
| --- | --- |
| `id` | 每条唯一，1 至 64 个英文字母、数字、点、下划线或短横线。每个版本在本地保留最近 32 条关闭记录。 |
| `type` | `info` 普通提示、`warning` 提醒、`update` 更新、`celebration` 节庆。各有对应图标。 |
| `title` 和 `message` | 至少填一个，限 80 和 320 个字符。可以直接写字符串，也可以像[上面的示例](#example)一样按语言填写。建议提供 `zh-CN`、`zh-Hant` 和 `en`。 |
| `url` 和 `buttonText` | 要么一起填，要么一起省略。按钮文字限 32 个字符。只支持本仓库的 HTTPS 首页、Releases 列表或标签页、Issues、Discussions 以及 main 下的 README 和 docs 文档。可带锚点，不接受查询参数和直接下载地址。 |
| `dismissible` | 默认为 `true`。设为 `false` 时不显示关闭按钮。 |

使用 UTF-8 JSON，最多 20 条、总计不超过 64 KiB。只写纯文本，不要加注释或行尾逗号。只发一条时，也可把该条的字段直接放在文件最外层。

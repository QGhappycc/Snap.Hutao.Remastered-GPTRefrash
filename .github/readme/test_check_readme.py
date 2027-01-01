import unittest

from check_readme import ReadmeError, check_readme


GFU = "[GFU](https://github.com/34736384/genshin-fps-unlock)"
EN = f"""> **About this fork**
>
> - Your account may be at risk.
> - Build from source.
> - Injection and frame rate compatibility with {GFU}.
> - ChatGPT Dots AI reviews the packages."""
ZH = f"""> **关于本分支仓库的声明**
>
> - 提醒账号风险。
> - 从源码构建。
> - 注入与帧率兼容性及 {GFU}。
> - ChatGPT Dots AI 负责审核。"""
WARNING = f"> [!WARNING]\n{EN}\n>\n{ZH}"
NAV = "[English](#english) · [简体中文](#简体中文)"
GUIDE = "## English\n\nDownload the portable app.\n\n## 简体中文\n\n下载便携版。"
README = f"{WARNING}\n\n# Snap Hutao\n\n{NAV}\n\n{GUIDE}\n"


class ReadmeTests(unittest.TestCase):
    def test_valid_edits(self):
        check_readme(README)
        check_readme(README.replace("\n", "\r\n").replace("Download", "Install"))
        check_readme(README.replace("下载便携版。", "下载 GPT 或 MD3 便携版。"))
        check_readme(README + "\n<details>\n\n## English\n\n</details>\n")

    def test_missing_or_hidden_warning(self):
        for example in ("", "# Title\n" + README, README.replace(WARNING, ""),
                        README.replace("WARNING", "NOTE"), f"<details>\n{README}\n</details>",
                        README.replace("> **关于", "\n> **关于"), README.replace(ZH, "")):
            with self.subTest(example=example[:40]), self.assertRaises(ReadmeError):
                check_readme(example)

    def test_warning_order_and_content(self):
        for example in (README.replace(EN + "\n>\n" + ZH, ZH + "\n>\n" + EN),
                        README.replace(EN, EN + "\n>\n" + EN),
                        README.replace("> - 从源码构建。", ">"),
                        README.replace("Your account may be at risk.", "提醒账号风险。"),
                        README.replace(GFU, "GFU", 1), README.replace("ChatGPT Dots AI", "Anyone")):
            with self.subTest(example=example[:60]), self.assertRaises(ReadmeError):
                check_readme(example)

    def test_body_order_and_content(self):
        for guide in ("", "## 简体中文\n下载\n## English\nDownload",
                      "## English\n下载\n## 简体中文\nDownload",
                      "## English\nDownload\n## 简体中文\n",
                      GUIDE + "\n## English", f"~~~\n{GUIDE}\n~~~",
                      f"<!--\n{GUIDE}\n-->", f"<details>\n{GUIDE}\n</details>"):
            with self.subTest(guide=guide), self.assertRaises(ReadmeError):
                check_readme(README.replace(GUIDE, guide))

    def test_swapped_translations_have_a_specific_message(self):
        swapped = "## English\n下载 MD3 便携版。\n## 简体中文\nDownload the portable app."
        with self.assertRaisesRegex(ReadmeError, "正文语言可能互换"):
            check_readme(README.replace(GUIDE, swapped))

    def test_navigation_order(self):
        with self.assertRaises(ReadmeError):
            check_readme(README.replace(NAV, "[简体中文](#简体中文) · [English](#english)"))

    def test_annotation_line(self):
        with self.assertRaises(ReadmeError) as caught:
            check_readme(README.replace(GFU, "GFU", 1))
        self.assertEqual(caught.exception.line, 6)
        with self.assertRaises(ReadmeError) as caught:
            check_readme(README.replace("下载便携版。", ""))
        self.assertEqual(caught.exception.line, README.splitlines().index("## 简体中文") + 1)

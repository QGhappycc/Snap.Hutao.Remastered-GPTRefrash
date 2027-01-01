"""Check this repository's visible, English-first README structure with Python 3."""

from pathlib import Path
import re


class ReadmeError(ValueError):
    def __init__(self, line, message):
        super().__init__(message)
        self.line = line


def visible(lines):
    """Ignore examples and collapsed sections without shifting annotation lines."""
    end = None
    for line in lines:
        if not end:
            fence = re.match(r"^ {0,3}(`{3,}|~{3,})", line)
            if fence:
                end = fence[1]
                yield ""
                continue
            if "<!--" in line:
                end = "-->"
            elif re.search(r"<details\b", line, re.I):
                end = "</details>"
        if end:
            if end in line.lower():
                end = None
            yield ""
        elif line.startswith(("    ", "\t")):
            yield ""
        else:
            yield line.strip()


def sections(lines, start, stop, titles, label):
    found = [i for i in range(start, stop) if lines[i] in titles]
    if [lines[i] for i in found] != list(titles):
        line = next((i for index, i in enumerate(found)
                     if index >= len(titles) or lines[i] != titles[index]), None)
        if line is None:
            line = found[-1] if found else min(start, len(lines) - 1)
        raise ReadmeError(line + 1, f"{label}须先英文后简体中文，且各出现一次。请依次使用 {titles[0]} 和 {titles[1]}。")
    return found


def check_warning(lines):
    if not lines or lines[0].rstrip() != "> [!WARNING]":
        raise ReadmeError(1, "第一行必须是 > [!WARNING]，完整警告框应置于项目标题之前。")

    end = 1
    while end < len(lines) and lines[end].startswith(">"):
        end += 1
    quoted = [""] + list(visible(line[1:].removeprefix(" ") for line in lines[1:end]))
    en, zh = sections(quoted, 1, end, ("**About this fork**", "**关于本分支仓库的声明**"), "置顶警告")
    if any(quoted[1:en]) or (end < len(lines) and lines[end].strip()):
        raise ReadmeError(1, "置顶声明须以英文标题开头，英中两段在同一警告框内，框后留一个空行。")

    # Stable terms identify the four topics without pinning game versions or exact prose.
    for start, stop, terms in (
        (en, zh, (r"account", r"source", r"injection", r"ChatGPT Dots AI")),
        (zh, end, (r"账[号户]|帐号", r"源码|源代码", r"注入", r"ChatGPT Dots AI")),
    ):
        items = [i for i in range(start + 1, stop) if re.match(r"[-*+] +", quoted[i])]
        if len(items) < 4:
            raise ReadmeError(start + 1, "每种语言须保留四个警告主题，检查列表及每行开头的 >。")

        # Compatibility can span several bullets, with the GFU link in a later one.
        # Keep the first two topics and the final maintenance notice separate.
        for i, next_i in zip(items[2:-1], items[3:]):
            part = " ".join(quoted[i:next_i])
            if not re.search(r"\b(?:GFU|FPS|injection|frame[ -]?rate)\b|注入|帧率", part, re.I):
                raise ReadmeError(i + 1, "兼容性说明的各项应与注入、帧率解锁或 GFU 相关。")

        topics = items[:3] + items[-1:]
        for j, (i, next_i) in enumerate(zip(topics, topics[1:] + [stop])):
            item = " ".join(quoted[i:next_i])
            if not re.search(terms[j], item, re.I):
                raise ReadmeError(i + 1, "请按对应语言依次保留账号风险、源码构建、注入与帧率兼容性、维护审核说明。")
            if j == 2 and not re.search(r"\]\(https://github\.com/34736384/genshin-fps-unlock/?\)", item):
                raise ReadmeError(i + 1, "兼容性说明缺少 GFU 上游链接。")
    return end


def check_readme(text):
    lines = text.splitlines()
    end = check_warning(lines)
    lines[end:] = list(visible(lines[end:]))
    en, zh = sections(lines, end, len(lines), ("## English", "## 简体中文"), "README 正文")
    nav = [(i, name) for i in range(end, en)
           for name in re.findall(r"\[(English|简体中文)\]\(", lines[i])]
    if len(nav) >= 2 and nav[0][1] != "English":
        raise ReadmeError(nav[0][0] + 1, "语言导航应将 English 放在简体中文之前。")

    # Check the text as well as the headings. Ignore URLs, inline code and filenames.
    def language_counts(rows):
        prose = re.sub(r"\]\([^)]*\)|`[^`]*`|<[^>]+>", " ", "\n".join(rows))
        return len(re.findall(r"[a-zA-Z]{2,}", prose)), len(re.findall(r"[\u3400-\u9fff]", prose))

    english, en_han = language_counts(lines[en + 1:zh])
    zh_words, chinese = language_counts(lines[zh + 1:])
    if en_han and zh_words and english * chinese <= en_han * zh_words:
        raise ReadmeError(en + 1, "正文语言可能互换。英文内容应在 English 下，中文内容应在简体中文下。")
    if not english:
        raise ReadmeError(en + 1, "English 标题下缺少英文正文。")
    if not chinese:
        raise ReadmeError(zh + 1, "简体中文标题下缺少中文正文。")


if __name__ == "__main__":
    try:
        check_readme(Path("README.md").read_text(encoding="utf-8-sig"))
    except (OSError, UnicodeError):
        print("::error file=README.md,line=1::请保留根目录 README.md，并使用 UTF-8 编码。")
        raise SystemExit(1)
    except ReadmeError as error:
        print(f"::error file=README.md,line={error.line}::{error}")
        raise SystemExit(1)
    print("README OK: bilingual warning (four topics per language), English before Simplified Chinese.")

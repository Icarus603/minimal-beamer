# minimal-beamer

![License](https://img.shields.io/github/license/Icarus603/minimal-beamer?style=flat-square)
![Skill](https://img.shields.io/badge/Skill-Agent-111111?style=flat-square)
![LaTeX](https://img.shields.io/badge/LaTeX-Beamer-008080?style=flat-square)
![Claude Code](https://img.shields.io/badge/Claude%20Code-Plugin-6B5B95?style=flat-square)

> 🌏 **English: [README.md](./README.md)** · **繁體中文: [README.zh-TW.md](./README.zh-TW.md)**

一个给 coding agent 用的技能：**以一份固定的极简模板生成 LaTeX Beamer 演示文稿**。它会先问清楚再动手，自己编译、自己检查，并持续修改直到*你*说完成为止。

适合需要真正 PDF 的场合（论文答辩、会议报告、课堂讲授），也适合受够了 AI 演示文稿满是彩色提示框和缩小字号的人。

![示例演示文稿](assets/sample-deck.png)

*用本技能做出的示例演示文稿：[`examples/self-attention/`](examples/self-attention/)（[PDF](examples/self-attention/main.pdf)）。纯列表、统一字号、没有彩色框。*

## 它做什么

- **先澄清再动手**：Quick 档（6 个问题）或 Full 档（约 15–20 个字段、多轮）。不凭猜测写任何一页。
- **看了再选**：风格从三份渲染好的预览中挑，不用靠文字描述。
- **模板为唯一标准**：只用 `itemize` / `enumerate`、统一字号、不用彩色区块，未经询问不加宏包。
- **自动编译**：自动选 `pdflatex` 或 `xelatex`（中日韩），通过 `latexmk` 多轮编译，产物都放在 `build/`。
- **自我检查**：`lint.sh` 用脚本强制执行规则，并从日志找溢出和豆腐块；之后 agent 再逐页看渲染图。
- **修订闭环**：第一版 PDF 只是草稿，每一轮都以提问结束，直到你确认为止。
- **不绑定特定 agent**：有结构化提问工具就用，没有就用编号文字问题，无人可答时退回 Quick 档。

![三种风格预览](assets/style-variants.png)

*`classic` / `mono` / `warm`：同一页在 `variants.sh` 渲染的三种外观下的样子，供你挑选。*

## 安装

**Claude Code**（CLI / 桌面版 / VS Code / JetBrains），分两条消息发送：

```text
/plugin marketplace add https://github.com/Icarus603/minimal-beamer
```

```text
/plugin install minimal-beamer
```

请用 HTTPS 地址；`owner/repo` 的简写可能会走 SSH，在没有 `known_hosts` 记录时失败。

**其他 agent**（Codex、Gemini CLI、OpenCode 等）：把仓库 clone 到 agent 的 skills 目录，并让它读 `SKILL.md`。

```bash
git clone https://github.com/Icarus603/minimal-beamer.git ~/.claude/skills/minimal-beamer
```

`SKILL.md` 用 `${CLAUDE_SKILL_DIR}/scripts/...` 指代脚本，Claude Code 会自动替换成技能所在文件夹。在其他 agent 中，请告诉它这个路径就是 clone 下来的文件夹。

## 使用

直接说你要什么：

```text
Make me a deck about diffusion models for a 20-minute lab meeting.
做一份关于 Transformer 的演示文稿，给大三机器学习课，30 分钟。
帮我做硕士论文答辩的幻灯片。
```

“PPT”默认视为 Beamer，除非你明确要 PowerPoint。

### 流程

| 步骤 | 内容 |
|---|---|
| 0 | `check_env.sh` 检查 LaTeX、`latexmk`、`xelatex`、Poppler |
| 1 | 需求澄清（Quick 或 Full） |
| 2 | 调研：只在你把内容交给它查时进行，且来源可追溯 |
| 3 | 复制 `assets/template/` 并填内容；用 `variants.sh` 选风格 |
| 4 | `build.sh`，接着 `lint.sh` |
| 5 | `preview.sh` 转成 PNG，agent 逐页检查 |
| 6 | 交付：PDF 路径、它替你做的所有默认选择，以及一个收尾问题。重复直到你确认 |

## 环境要求

需要 `pdflatex`（英文）或 `xelatex`（中日韩 / fontspec），另需 `latexmk`（建议）和 Poppler 的 `pdftoppm`（页面预览）。

- **macOS**：`brew install --cask mactex poppler`
- **Linux**：`sudo apt install texlive-full latexmk poppler-utils`
- **Windows**：[MiKTeX](https://miktex.org/download) 或 TeX Live，加上 [Poppler](https://github.com/oschwartz10612/poppler-windows/releases)

首次使用时会自动检查，缺什么就列出对应的安装命令。

## 目录结构

```text
SKILL.md                     流程与硬性规则（agent 读这个）
assets/template/             唯一的模板：main.tex、figures/、tables/
assets/optional/             可选的 references.bib 与参考文献页
references/                  版式示例、提问手册、编译疑难排查
scripts/
  check_env.sh|.ps1          步骤 0
  build.sh|.ps1              步骤 4，编译到 build/
  lint.sh                    步骤 4，规则与日志检查（仅 bash）
  variants.sh                步骤 3，三种渲染好的风格（仅 bash）
  preview.sh|.ps1            步骤 5，PDF 转 PNG
  clean.sh|.ps1              清除 build/
```

## Windows

除 `lint.sh` 和 `variants.sh` 外，每个脚本都有 `.sh`（macOS / Linux / WSL / Git Bash）和 `.ps1`（原生 PowerShell）两个版本。`.ps1` 测试较少，出问题请改用 WSL。

## 常见问题

**问题太多。** 这是有意的：猜错一个默认值要重写，问一个问题只需点一下。你可以说“你决定”（或选 Quick 档），它会替剩下的字段选默认值，并在交付时全部列出。

**我需要引用文献。** 默认是关的。说一声，它就会把 `assets/optional/references.bib` 和参考文献页放进你的演示文稿。

**可以换主题吗？** 从三种渲染好的预览挑一个，或直接指定主题。否则模板保持原样。

**中文显示成方块。** 必须用 `xelatex` 加 `xeCJK` 编译；skill 看到中日韩内容时会自动处理。若手动编辑，请见 `references/compile-troubleshooting.md`。

## 许可证

MIT

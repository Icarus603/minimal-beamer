# minimal-beamer

![License](https://img.shields.io/github/license/Icarus603/minimal-beamer?style=flat-square)
![Skill](https://img.shields.io/badge/Skill-Agent-111111?style=flat-square)
![LaTeX](https://img.shields.io/badge/LaTeX-Beamer-008080?style=flat-square)
![Claude Code](https://img.shields.io/badge/Claude%20Code-Plugin-6B5B95?style=flat-square)

> 🌏 **繁體中文：[README.zh-TW.md](./README.zh-TW.md)** · **简体中文：[README.zh-CN.md](./README.zh-CN.md)**

A coding-agent skill that builds **LaTeX Beamer decks from one fixed, minimal template**. It asks before it writes, compiles for you, checks its own output, and keeps revising until *you* say the deck is done.

It is for people who need a real PDF (thesis defense, conference talk, course lecture), not a web page, and who are tired of AI decks full of colored callout boxes and shrunken fonts.

![Sample deck](assets/sample-deck.png)

*A sample deck built with this skill: [`examples/self-attention/`](examples/self-attention/) ([PDF](examples/self-attention/main.pdf)). Plain lists, one font size, no colored boxes.*

## What it does

- **Clarify first** — Quick tier (6 questions) or Full tier (~15–20 fields over several rounds). No frame is written on a guess.
- **Show, don't tell** — pick the look from three rendered variants, not from a description.
- **Template is the source of truth** — plain `itemize` / `enumerate`, uniform font size, no colored blocks, no extra packages without asking.
- **Compiles for you** — auto-picks `pdflatex` or `xelatex` (CJK), multi-pass via `latexmk`, all artifacts kept in `build/`.
- **Checks itself** — `lint.sh` mechanically enforces the rules and reads the log for overflow and tofu; the agent then looks at every rendered page.
- **Revision loop** — the first PDF is a draft. The skill ends each turn with a question until you approve.
- **Agent-agnostic asking** — uses a structured-question tool when there is one, plain numbered questions otherwise, and a Quick-tier fallback when nobody can answer.

![Three style variants](assets/style-variants.png)

*`classic` / `mono` / `warm`: the same slide in the three looks `variants.sh` renders for you to choose from.*

## Install

**Claude Code** (CLI / desktop / VS Code / JetBrains). Run these as two separate messages:

```text
/plugin marketplace add https://github.com/Icarus603/minimal-beamer
```

```text
/plugin install minimal-beamer
```

Use the HTTPS URL; the short `owner/repo` form may try SSH and fail without a `known_hosts` entry.

**Other agents** (Codex, Gemini CLI, OpenCode, …): clone the repo into the agent's skills directory and point it at `SKILL.md`.

```bash
git clone https://github.com/Icarus603/minimal-beamer.git ~/.claude/skills/minimal-beamer
```

`SKILL.md` refers to scripts as `${CLAUDE_SKILL_DIR}/scripts/...`, which Claude Code fills in with the skill's folder. In other agents, tell it that path is the cloned folder.

## Use

Just say what you want:

```text
Make me a deck about diffusion models for a 20-minute lab meeting.
做一份關於 Transformer 的簡報，給大三機器學習課，30 分鐘。
帮我做硕士论文答辩的幻灯片。
```

"PPT" is treated as Beamer unless you explicitly ask for PowerPoint.

### Workflow

| Step | What happens |
|---|---|
| 0 | `check_env.sh` verifies LaTeX, `latexmk`, `xelatex`, Poppler |
| 1 | Clarification (Quick or Full tier) |
| 2 | Research, only if you delegated content, with sources you can trace |
| 3 | Copy `assets/template/`, fill in content; `variants.sh` for style choice |
| 4 | `build.sh` then `lint.sh` |
| 5 | `preview.sh` renders PNGs; the agent inspects each page |
| 6 | Handoff: PDF path, every default it chose, and a closing question. Repeats until you approve |

## Prerequisites

You need `pdflatex` (English) or `xelatex` (CJK / fontspec), plus `latexmk` (recommended) and `pdftoppm` from Poppler (page previews).

- **macOS**: `brew install --cask mactex poppler`
- **Linux**: `sudo apt install texlive-full latexmk poppler-utils`
- **Windows**: [MiKTeX](https://miktex.org/download) or TeX Live, plus [Poppler](https://github.com/oschwartz10612/poppler-windows/releases)

The skill checks this on first use and prints the exact install command if something is missing.

## Layout

```text
SKILL.md                     workflow and hard rules (the agent reads this)
assets/template/             the one template: main.tex, figures/, tables/
assets/optional/             opt-in references.bib + References frame
references/                  frame patterns, question playbook, troubleshooting
scripts/
  check_env.sh|.ps1          Step 0
  build.sh|.ps1              Step 4, compile into build/
  lint.sh                    Step 4, rule + log checks (bash only)
  variants.sh                Step 3, three rendered style options (bash only)
  preview.sh|.ps1            Step 5, PDF to PNG
  clean.sh|.ps1              remove build/
```

## Windows

Every script except `lint.sh` and `variants.sh` has a `.sh` (macOS / Linux / WSL / Git Bash) and a `.ps1` (native PowerShell) variant. The `.ps1` versions are less tested; if one fails, use WSL.

## FAQ

**It asks a lot of questions.** By design: a wrong default costs a rewrite, a question costs a click. Say "use your judgment" (or choose the Quick tier) and it defaults the rest and lists every default at handoff.

**I need citations.** They are off by default. Say so and it copies `assets/optional/references.bib` and the References frame into your deck.

**Can I change the theme?** Pick one of the three rendered variants, or name a specific theme. Without that, the template stays untouched.

**Chinese text shows boxes.** The deck must build with `xelatex` and `xeCJK`; the skill does this automatically when it sees CJK. If you edit by hand, see `references/compile-troubleshooting.md`.

## License

MIT

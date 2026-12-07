# minimal-beamer

![License](https://img.shields.io/github/license/Icarus603/minimal-beamer?style=flat-square)
![Skill](https://img.shields.io/badge/Skill-Agent-111111?style=flat-square)
![LaTeX](https://img.shields.io/badge/LaTeX-Beamer-008080?style=flat-square)
![Claude Code](https://img.shields.io/badge/Claude%20Code-Plugin-6B5B95?style=flat-square)

> 🌏 **English: [README.md](./README.md)** · **简体中文: [README.zh-CN.md](./README.zh-CN.md)**

一個給 coding agent 用的技能：**以一份固定的極簡模板產出 LaTeX Beamer 簡報**。它會先問清楚再動手，自己編譯、自己檢查，並持續修改直到*你*說完成為止。

適合需要真正 PDF 的場合（論文答辯、會議報告、課堂講授），也適合受夠了 AI 簡報滿是彩色提示框和縮小字體的人。

![範例簡報](assets/sample-deck.png)

*用本技能做出的範例簡報：[`examples/self-attention/`](examples/self-attention/)（[PDF](examples/self-attention/main.pdf)）。純列表、統一字號、沒有彩色框。*

## 它做什麼

- **先釐清再動手**：Quick 檔（6 個問題）或 Full 檔（約 15–20 個欄位、多輪）。不憑猜測寫任何一頁。
- **看了再選**：風格從三份渲染好的預覽中挑，不用靠文字描述。
- **模板為唯一標準**：只用 `itemize` / `enumerate`、統一字號、不用彩色區塊，未經詢問不加套件。
- **自動編譯**：自動選 `pdflatex` 或 `xelatex`（中日韓），透過 `latexmk` 多輪編譯，產物都放在 `build/`。
- **自我檢查**：`lint.sh` 以腳本強制執行規則，並從日誌找溢出和豆腐塊；之後 agent 再逐頁看渲染圖。
- **修訂閉環**：第一版 PDF 只是草稿，每一輪都以提問結束，直到你確認為止。
- **不綁定特定 agent**：有結構化提問工具就用，沒有就用編號文字問題，無人可答時退回 Quick 檔。

![三種風格預覽](assets/style-variants.png)

*`classic` / `mono` / `warm`：同一頁在 `variants.sh` 渲染的三種外觀下的樣子，供你挑選。*

## 安裝

**Claude Code**（CLI / 桌面版 / VS Code / JetBrains），分兩則訊息送出：

```text
/plugin marketplace add https://github.com/Icarus603/minimal-beamer
```

```text
/plugin install minimal-beamer
```

請用 HTTPS 網址；`owner/repo` 的簡寫可能會走 SSH，在沒有 `known_hosts` 記錄時失敗。

**其他 agent**（Codex、Gemini CLI、OpenCode 等）：把倉庫 clone 到 agent 的 skills 目錄，並讓它讀 `SKILL.md`。

```bash
git clone https://github.com/Icarus603/minimal-beamer.git ~/.claude/skills/minimal-beamer
```

`SKILL.md` 用 `${CLAUDE_SKILL_DIR}/scripts/...` 稱呼腳本，Claude Code 會自動替換成技能所在資料夾。在其他 agent 中，請告訴它這個路徑就是 clone 下來的資料夾。

## 使用

直接說你要什麼：

```text
Make me a deck about diffusion models for a 20-minute lab meeting.
做一份關於 Transformer 的簡報，給大三機器學習課，30 分鐘。
帮我做硕士论文答辩的幻灯片。
```

「PPT」預設視為 Beamer，除非你明確要 PowerPoint。

### 流程

| 步驟 | 內容 |
|---|---|
| 0 | `check_env.sh` 檢查 LaTeX、`latexmk`、`xelatex`、Poppler |
| 1 | 需求釐清（Quick 或 Full） |
| 2 | 研究：只在你把內容交給它查時進行，且來源可追溯 |
| 3 | 複製 `assets/template/` 並填內容；用 `variants.sh` 選風格 |
| 4 | `build.sh`，接著 `lint.sh` |
| 5 | `preview.sh` 轉成 PNG，agent 逐頁檢查 |
| 6 | 交付：PDF 路徑、它替你做的所有預設選擇，以及一個收尾問題。重複直到你確認 |

## 環境需求

需要 `pdflatex`（英文）或 `xelatex`（中日韓 / fontspec），另需 `latexmk`（建議）和 Poppler 的 `pdftoppm`（頁面預覽）。

- **macOS**：`brew install --cask mactex poppler`
- **Linux**：`sudo apt install texlive-full latexmk poppler-utils`
- **Windows**：[MiKTeX](https://miktex.org/download) 或 TeX Live，加上 [Poppler](https://github.com/oschwartz10612/poppler-windows/releases)

首次使用時會自動檢查，缺什麼就列出對應的安裝指令。

## 目錄結構

```text
SKILL.md                     流程與硬性規則（agent 讀這個）
assets/template/             唯一的模板：main.tex、figures/、tables/
assets/optional/             選用的 references.bib 與參考文獻頁
references/                  版式範例、提問手冊、編譯疑難排解
scripts/
  check_env.sh|.ps1          步驟 0
  build.sh|.ps1              步驟 4，編譯到 build/
  lint.sh                    步驟 4，規則與日誌檢查（僅 bash）
  variants.sh                步驟 3，三種渲染好的風格（僅 bash）
  preview.sh|.ps1            步驟 5，PDF 轉 PNG
  clean.sh|.ps1              清除 build/
```

## Windows

除 `lint.sh` 和 `variants.sh` 外，每個腳本都有 `.sh`（macOS / Linux / WSL / Git Bash）和 `.ps1`（原生 PowerShell）兩個版本。`.ps1` 測試較少，出問題請改用 WSL。

## 常見問題

**問題太多。** 這是刻意的：猜錯一個預設要重寫，問一個問題只要點一下。你可以說「你決定」（或選 Quick 檔），它會替剩下的欄位選預設值，並在交付時全部列出。

**我需要引用文獻。** 預設是關的。說一聲，它就會把 `assets/optional/references.bib` 和參考文獻頁放進你的簡報。

**可以換主題嗎？** 從三種渲染好的預覽挑一個，或直接指定主題。否則模板保持原樣。

**中文顯示成方塊。** 必須用 `xelatex` 加 `xeCJK` 編譯；skill 看到中日韓內容時會自動處理。若手動編輯，請見 `references/compile-troubleshooting.md`。

## 授權

MIT

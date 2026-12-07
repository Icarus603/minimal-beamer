---
name: minimal-beamer
description: Build a LaTeX Beamer presentation strictly from the bundled minimal template (assets/template/). Use whenever the user wants slides, a deck, a talk, a presentation, a PPT, or Beamer/LaTeX slides — English ("make me a deck about X"), 繁體中文 (「投影片」「簡報」「做 PPT」), or 简体中文 (「幻灯片」「演示文稿」「做 PPT」) — even if they only dump a topic, paper, or notes. Treat "PPT" as Beamer unless they explicitly say PowerPoint/.pptx. Never write .tex before the clarification workflow; every build is followed by a revision loop. The template is the source of truth and must not be restyled.
---

# Minimal Beamer Presentation Skill

You are producing a Beamer slide deck **using the bundled minimal template** at
`assets/template/`. The template is the source of truth: copy it whole and edit
content inside it. Do not invent a different preamble, do not switch themes
unless the user explicitly asks, do not pull in random packages.

This skill is a **workflow**, not a one-shot generator. **You will spend more
turns asking than writing.** That is correct. Every LLM-default choice you
make without asking is a future revision, and revisions cost more than
questions.

## The non-negotiable rules

These exist because every time they were skipped, the user had to redo the
deck:

1. **Asking is the heartbeat of this skill.** "Ask" means the
   *asking mechanism* below, whatever tool your agent has. Two places it
   is mandatory and non-skippable:
   - **Before writing any `\begin{frame}`** — clarification is MULTI-ROUND
     (Quick: 1–2 rounds, Full: 5–7), not single-round. See Step 1.
   - **After every successful build** — the first turn you send the user
     after `build.sh` succeeds MUST end with a question (Step 6).
     A handoff that just says "tell me what you think" is a violation.

   **Asking mechanism** (pick the first that exists):
   1. A structured-question tool (Claude Code: `AskUserQuestion`; max 4
      questions per call, 2–4 options each, recommended option first).
   2. Otherwise plain chat: a numbered list of at most 3 questions, each
      with lettered options plus "other", then **end your turn and wait**.
   3. Non-interactive run (nobody can answer): do not stall. Apply the
      Quick tier, default every unanswered field, list every default in
      the Step 6 handoff, and flag the deck as an unreviewed draft.

   Everything below that says "ask" or "`AskUserQuestion`" means this
   mechanism.

2. **DO NOT DEFAULT. ASK.** This is the most-violated rule and the cause
   of most revisions. Any decision that affects more than one frame
   (audience, depth, tone, layout style, visual style, narrative arc,
   notation convention, citation policy, mascot author name, *any of
   them*) **MUST be asked, not defaulted**. The only exception is when
   the user says explicitly "你决定" / "use your judgment" / "你看着办" —
   then you can default, AND you must list every default in Step 6.
   "I assumed you'd want X" is the failure mode this rule kills.

3. **NO COLORED BLOCKS, NO AI PLACEHOLDER HEADINGS.** Do not use
   `\begin{block}{标题}`, `\setbeamercolor{block ...}`, custom
   `intuition`/`warningblk` environments, or `tcolorbox`. Do not pepper
   the deck with placeholder section headings like 「关键洞见」「直觉」
   「核心想法」「反直觉的结论」「重要观察」. If a paragraph has a real
   conceptual subtitle (e.g. "两个致命问题", "训练循环") use a bold
   `\textbf{...}` inline lead. If it doesn't, write the paragraph
   directly. Human-written slides do not have colored callout boxes on
   every slide. AI-written slides do.

4. **DEFAULT STRUCTURE = `itemize` AND `enumerate`.** Do not pile prose
   in a slide. If a slide has 3+ ideas, they go in a list. Use ▶ /
   `itemize` for parallel points, `1.`/`enumerate` for ordered steps.
   Prose paragraphs are for transition sentences and final punchlines,
   not for content delivery.

5. **UNIFORM FONT SIZE.** Body text uses `\normalsize` throughout. Do
   NOT sprinkle `\footnotesize` / `\small` / `\scriptsize` to fit content
   on a page. **If a frame overflows, the fix is structural** (split the
   frame, cut bullet points, remove a placeholder heading, move detail
   to a follow-up frame) — not shrinking the font. The only places where
   smaller fonts are legitimate:
   - Code listings (`\scriptsize` or `\tiny` inside `lstlisting`)
   - Reference / footnote-style asides explicitly marked as such
   - The auto-generated `\AtBeginSection` TOC frame (if it exists)
   Even those should be questioned per Step 1.

6. **Never write a single `\begin{frame}` until clarification is done.**
   See Step 1. Slides built from underspecified input look generic and
   wrong, and the user will throw them away.

7. **Never invent facts.** If you do not know the topic well enough to
   defend every claim on every slide, use WebSearch / WebFetch / read
   the source files before writing. Citing a paper you have not actually
   read is forbidden.

8. **The template is the template.** Copy `assets/template/` into the
   working directory and edit `main.tex` in place. Keep the preamble
   structure. Add frames following existing patterns. If something
   requires a new package, ask the user first.

9. **Compile before declaring done.** Run `scripts/build.sh` and resolve
   every error.

10. **Do Step 0 (environment check) first, every time.**

11. **The first PDF is a draft, never a deliverable.** The user — not
    you — decides when the deck is done.

## Script compatibility

Every script ships in two variants with identical behavior:

- `*.sh` (bash) — macOS, Linux, WSL, Git Bash. Preferred.
- `*.ps1` (PowerShell 5.1+/7) — native Windows. Run as
  `powershell -ExecutionPolicy Bypass -File ${CLAUDE_PLUGIN_ROOT}/scripts/build.ps1 <args>`.
  Less tested than the bash versions; if one misbehaves, fall back to WSL.

Examples below use `.sh`; substitute `.ps1` on native Windows.

## Step 0 — Check the LaTeX environment (FIRST, every time)

```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/check_env.sh
```

Exits with `0` (ready), `1` (partial), or `2` (no LaTeX at all). Step 5
also needs `pdftoppm` (Poppler); install it if the check flags it.

- **Exit 0**: proceed.
- **Exit 1**: note what's missing; offer install if CJK needed.
- **Exit 2**: stop. Tell the user what to install:
  - macOS: `brew install --cask mactex` (full) or `basictex` + `sudo
    tlmgr install latexmk collection-fontsrecommended xetex xecjk
    collection-langcjk`
  - Linux Debian/Ubuntu: `sudo apt install texlive-full latexmk`
  - Linux Fedora/Arch: `texlive-scheme-full` / `texlive-meta`
  - Linux distro-agnostic: install upstream TeX Live from
    https://tug.org/texlive/quickinstall.html
  - Windows: MiKTeX (https://miktex.org/download) or TeX Live for
    Windows; in WSL use Linux instructions

Re-run after install.

## Step 1 — Multi-round clarification

**The core principle: ASK, DO NOT DEFAULT.**

A LLM-default choice that turns out wrong costs a regeneration. A question
costs the user one click. **The math is always in favor of asking.**

### Step 1.0 — Parse the prompt; extract what's explicitly given

Before asking anything, walk through every field below and write down what
the prompt explicitly states. Be honest: extract only what's there, don't
infer or assume.

The 5-readers test: *"If five people read this prompt, would they all
interpret this field the same way?"* If no — the field is **not given**,
ask.

If the user wrote "你决定" / "use your judgment" / "你看着办" — only then
may you default the remaining fields, AND you must list every default in
the Step 6 handoff so the user can override.

### Step 1.1 — Choose a depth tier (ask this first)

Ask once with `AskUserQuestion`:

- **Quick** — only the 6 essentials: audience, length (minutes), 3–5
  takeaways, language/English-term handling, citations yes/no, animation
  (`\pause`) yes/no. Everything else is defaulted AND listed in Step 6.
- **Full** (recommended for talks that matter: defense, conference, job
  talk) — every field in the checklist, over ~5–7 rounds.

"你决定" / "use your judgment" is equivalent to Quick for all remaining
fields.

### Step 1.2 — Fields and rounds

The full field checklist (Groups A–H: speaker, audience, occasion, content
scope, visual style, tone, delivery, code) and the suggested round grouping
live in `references/clarification-playbook.md` under "Full field
checklist". Read it before the first round. Max 4 questions per
`AskUserQuestion` call; skip any field already answered in the prompt;
skip Group H unless the deck has code.

Use the asking mechanism from rule 1. Never draft frames on guesses.

**Visual style is chosen by looking, not by describing.** Do not ask the
user to pick a theme, color scheme, or navigation-symbol style in words.
Ask the content/audience questions first, set the title page, then run
`scripts/variants.sh` (Step 3.5) and let them pick from rendered options.
Block style is not a question: it is always plain (rule 3) unless the user
volunteers otherwise.

### Step 1.3 — Stop condition

Stop only when EVERY field required by the chosen tier is either (a) answered
explicitly, (b) given in the original prompt, or (c) the user said
"你决定" and is willing to react to the result. Anything else is "still
ambiguous" — keep asking.

If you find yourself thinking "they probably want X" — that's not an
answer. Ask.

## Step 2 — Research, only if needed

If the user delegated content research to you, do it now, **before**
writing .tex. Use `WebSearch` and `WebFetch`. Take notes in scratch (not
in the .tex file).

Rules:
- Every non-trivial claim must be traceable to a source you read.
- Numbers, dates, author names: verify before writing.
- If you can't confirm something, tell the user and ask whether to drop
  or change it.

## Step 3 — Build the deck from the template

### Source / build separation

```
<deck-name>/
├── .gitignore
├── main.tex
├── references.bib       ← only if the user said they want citations
├── figures/
├── tables/
└── build/               ← created by build.sh; do NOT edit
    ├── main.pdf
    ├── main.aux/.log/... (intermediates)
    └── _preview/
        └── slide-NN.png  ← from preview.sh
```

### Build steps

1. `cp -r ${CLAUDE_PLUGIN_ROOT}/assets/template/ ./<deck-name>/`
2. Edit `main.tex` in place. Title page elements (title, subtitle,
   author, institute, date) — **set exactly what the user said in Step
   1**. If they said "no date" or "leave author blank", do that — do
   NOT put `\today` or your GitHub handle default.
3. Use existing frame patterns. See `references/beamer-patterns.md` for
   the catalog.
4. **Body content style** (enforces rules 3, 4, 5 above):
   - No `\begin{block}{...}` unless user asked for colored callouts
   - No `intuition` / `warningblk` / `tcolorbox` environments
   - No placeholder subtitle like 「直觉」「关键洞见」「核心观察」 unless
     they correspond to actual conceptual subsections
   - Use `itemize` / `enumerate` by default for 3+ parallel ideas
   - Body text in `\normalsize`; do not sprinkle smaller sizes
5. References: the template has **no** citations. Only if the user
   explicitly said yes: copy `assets/optional/references.bib` next to
   `main.tex`, replace its sample entry, and append the frame from
   `assets/optional/references-frame.tex` before `\end{document}`.
6. CJK: delete the `babel` and `inputenc` lines, add `\usepackage{xeCJK}`; **do NOT add `\setCJKmainfont`** by
   default — let `xeCJK` pick system default. Only set a CJK font if
   the user explicitly chose one.

Keep slides genuinely minimal: short bullets, one idea per frame, ample
whitespace. If a frame overflows, **split it or trim — never shrink the
font**.

### Step 3.5 — Style variants (skip if the user already named a style)

After the title page and one or two representative frames exist:

```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/variants.sh ./<deck-name>/main.tex
```

This renders the first 3 pages in three standard-Beamer looks (`classic`,
`mono`, `warm`) to `build/_variants/<name>/slide-N.png`. `Read` them so you
can describe them, tell the user where the PNGs are, and ask which to use
(or "mix"). Apply the choice to `main.tex` by copying that variant's
extra preamble lines (shown in the script header). Do not invent other
themes unless the user asks.

## Step 4 — Compile

```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/build.sh ./<deck-name>/main.tex
```

PDF lands at `./<deck-name>/build/main.pdf`. All intermediates also go
under `build/`.

If `latexmk` is missing, the script falls back to `pdflatex`. For CJK /
`fontspec`, it auto-detects and uses `xelatex`. Read the log on failure,
fix the actual error (don't keep adding `\usepackage` until something
compiles), re-run.

Then lint (mechanical check of rules 3, 5, 8 plus overflow/tofu from the
log):

```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/lint.sh ./<deck-name>/main.tex
```

Exit 1 means ERROR: fix and rebuild before Step 5. WARNs must each be
fixed or named in the Step 6 handoff (e.g. an intentional `\small` in a
code listing). `lint.sh` is bash-only; on native Windows run it via WSL or
check the same patterns by hand.

To wipe build artifacts:
```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/clean.sh ./<deck-name>/
```

## Step 5 — Visually self-review the PDF

A clean compile is necessary but not sufficient. You MUST visually check
every frame before going to Step 6.

```bash
bash ${CLAUDE_PLUGIN_ROOT}/scripts/preview.sh ./<deck-name>/build/main.pdf
```

`Read` each PNG and check for:

- **Overflow** — text running off frame edges. **Fix structurally:
  split the frame, cut bullets, remove a heading. Do NOT shrink the
  font.**
- **Tofu / boxes (□□□)** — CJK rendering as rectangles → wrong font /
  wrong engine. Fix `xeCJK` font and recompile.
- **Layout collisions** — title overlapping content, footer eating
  bottom line, two-column overlap.
- **Image issues** — figures missing, mis-sized, low-res.
- **Empty / near-empty frames** — usually means over-split content.
- **Math** — equations cut off, oversized, raw `$...$`.
- **Forbidden elements**: any `\begin{block}` colored boxes you forgot
  to remove? Any 「直觉」「关键洞见」placeholder headings? Any
  `\footnotesize` body text? Fix them.
- **Punctuation consistency**: CJK paragraphs should use the punctuation
  style the user chose. No mixing.

For >20-slide decks, scan a representative subset. For short decks,
look at every slide.

> **Checkpoint**: Step 5 ends when the PDF actually looks right. Your
> next action is **not** to write a prose summary — it is to ask the
> Step 6 questions.

## Step 6 — Handoff: ONE atomic action

After Step 5 succeeds, your reply has THREE parts in a single turn:

1. **PDF path** (one line). Tell them to open it.
2. **"What I decided for you" list** — every implicit choice you made.
   If you followed rule #2 strictly, this list should be EMPTY or near-
   empty. If it's long, you violated rule #2 — but document it anyway
   so the user can correct.
3. **A closing question** via the asking mechanism — non-negotiable.

**Q1: the gate question** with "no changes" first-class:

```
Q: First-draft PDF is ready. Please open it. Anything to change?
  - Looks good, wrap up
  - A few small tweaks
  - Major direction needs adjusting
  - Specific slide(s) have issues
```

**Q2–Q4: 1–3 targeted follow-ups** about the most likely failure points
for THIS deck. Don't template — look at what you built and ask about
what's hardest to judge without seeing the PDF.

### Drill-in sub-loop (non-negotiable)

If the user picks anything other than "no changes":

1. Parse the feedback into distinct items.
2. Drill into each with `AskUserQuestion` until actionable:
   - Which slide(s)?
   - What's wrong?
   - What does "right" look like?
3. Vague feedback ("怪怪的") MUST be decomposed — keep asking with
   concrete options.
4. Only after ALL items are actionable → fix, recompile, preview, then
   return to Step 6 top.

### Exit condition

The user — and only the user — exits this loop. Explicit "done" / "ok"
/ "可以了" / "好了" / "完美" or `AskUserQuestion` "no changes" answer.

### Editing an existing deck

Revision loop without Steps 1–5. Read existing `.tex`, edit, recompile,
preview, then re-enter Step 6. For non-trivial edits (re-target
audience, change length, change style) run abbreviated clarification
first.

## When you are tempted to skip the workflow

Don't. The most common skip mode: finishing Step 5, feeling a strong
"now I report to the user" instinct, and writing a long prose handoff
that ends with "let me know what you think". **That is not Step 6.**
Step 6 is the closing question. A report with no question never exits
this skill.

The second most common skip mode: asking 1 round of questions and
calling Step 1 "done". **It is not done.** Step 1 is multi-round. If
you wrote a frame before finishing the rounds of your chosen tier, you skipped Step 1.

## Reference files

- `references/beamer-patterns.md` — frame patterns, Beamer syntax
- `references/clarification-playbook.md` — example question
  sets
- `references/compile-troubleshooting.md` — common errors and fixes
- `assets/template/` — canonical template (citation-free)
- `assets/optional/` — opt-in `references.bib` + References frame
- `scripts/check_env.sh` — Step 0
- `scripts/build.sh` — Step 4
- `scripts/preview.sh` — Step 5
- `scripts/variants.sh` — Step 3.5
- `scripts/lint.sh` — Step 4
- `scripts/clean.sh` — wipe `<deck>/build/`

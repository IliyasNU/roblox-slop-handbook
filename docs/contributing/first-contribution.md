---
title: Your first contribution
status: NAVIGATION
updated: 2026-12-13
---

# Your first contribution

You do not need to be a senior developer—or even know Git—to make a real contribution to this handbook. Fixing a typo, flagging a confusing step, or updating a broken link helps every learner who reads that page after you.

## Option 1: Edit one file on GitHub (no local tools)

If you spotted a typo, a broken link, or a confusing sentence in a Markdown page, you can fix it completely in your browser:

1. Open the Markdown file on GitHub.
2. Click the **Edit this file** (pencil) button in the top-right corner of the file viewer.
3. If you have not edited this repository before, GitHub automatically creates a **fork**—your own personal copy of the repository—behind the scenes.
4. Make your edit.
5. Click **Commit changes...**, write a short summary of what you fixed, and click **Propose changes** (GitHub automatically puts your edit on a new branch in your fork).
6. Fill in the short pull request checklist and click **Create pull request**.

That is enough for a small documentation fix. You do not need to install Python, Git, or Roblox Studio tooling for a one-line text fix.

## Option 2: Make a larger change locally

If you are editing multiple files, adding an example, or updating Luau code, work on a local copy so you can run the repository checks before opening a pull request.

Three Git terms you will see below:

- **Fork:** your own copy of the repository under your GitHub account.
- **Branch:** a separate workspace inside your copy so your change stays isolated from `main`.
- **Pull request (PR):** a request asking maintainers to review your branch and merge it into the handbook.

### Step by step

1. Click **Fork** at the top of the GitHub repository page to create your copy.
2. Clone your fork to your computer and move into the folder:

```bash
git clone https://github.com/YOUR_USERNAME/roblox-slop-handbook.git
cd roblox-slop-handbook
```

3. Create a focused branch with a short descriptive name:

```bash
git switch -c fix-coin-tutorial-wording
```

4. Make your edits, then run the checks that apply to your change (see [Local setup](local-setup.md)):

```bash
python3 scripts/check.py
```

5. Stage, commit, and push your branch to your fork:

```bash
git add -A
git commit -m "Clarify where CoinService belongs in Explorer"
git push -u origin fix-coin-tutorial-wording
```

6. Open your fork on GitHub and click **Compare & pull request**. Explain what changed, why it helps, and which checks you actually ran.

## Finding a good first task

Look for issues labeled `good first issue`, `documentation`, `help wanted`, or `beginner-friendly`.

If you got stuck on a tutorial and do not know how to fix it yourself, open an issue with the **Beginner question** or **Documentation problem** form. Telling us where a lesson stopped making sense is a valid contribution on its own.

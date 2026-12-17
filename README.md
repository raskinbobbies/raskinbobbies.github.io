# Task & Focus — Windows Download Hub

Two calm, local-first Windows companion apps built for work laptops. Nothing ever leaves your PC.

- **Task** — turns Classic Outlook emails, calendar meetings, and Copilot Teams summaries into a one-task-at-a-time list using a local AI model.
- **Focus** — groups each task's apps, browser tabs, and Outlook emails into one clean workspace.

---

## Quick Install (1 line in PowerShell — works on work laptops)

No admin rights required. Downloads the latest releases from GitHub, verifies `SHA256SUMS.txt`, skips any app already at the latest version, installs silently per-user, and cleans up temp files automatically.

1. Press **`Win + X`** and click **Terminal** (or **Windows PowerShell**).
2. Copy and paste one of the commands below, then press **Enter**:

**Install both Task + Focus (recommended):**
```powershell
irm https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/install.ps1 | iex
```

**Install Task only:**
```powershell
irm https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/install-task.ps1 | iex
```

**Install Focus only:**
```powershell
irm https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/install-focus.ps1 | iex
```

3. Open **Task** or **Focus** from the Windows Start Menu.

> **Updating later:** You don't need to re-run the command — both apps have built-in 1-click updates under **Settings → Updates** (or re-run the command anytime; it skips whichever app is already up to date).

---

## Manual Downloads

Prefer downloading files directly? Grab the latest builds from GitHub Releases:

- **Combined Bundle (`Task-and-Focus-win-x64.zip`):** [Latest Bundle Releases](https://github.com/raskinbobbies/raskinbobbies.github.io/releases)
- **Task only (`TaskSetup-0.1.0.exe` / zip):** [Latest Task Releases](https://github.com/raskinbobbies/task-app/releases)
- **Focus only (`Focus-win-x64.zip`):** [Latest Focus Releases](https://github.com/raskinbobbies/focus-app/releases)

*(If your network allows GitHub Pages, the visual hub page is also at [https://raskinbobbies.github.io/](https://raskinbobbies.github.io/).)*

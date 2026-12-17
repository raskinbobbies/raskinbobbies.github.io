# Task & Focus — Local-first Windows companion apps

Two calm, local-first Windows companion apps built for work laptops. Triage email asks one at a time in **Task**, then open that task's apps, browser tabs, and emails together in **Focus**. Built-in scanning, AI extraction, and storage run 100% locally on your PC (with an optional, manual copy/paste workflow if you also want to pull in Microsoft 365 Copilot results).

*(Web download hub: [https://raskinbobbies.github.io/](https://raskinbobbies.github.io/) — this README has the exact same guides and install commands for work laptops where `*.github.io` is blocked.)*

---

## Quick Install (1 line in PowerShell — works on work laptops)

No admin rights required. Downloads the latest releases directly from GitHub, verifies `SHA256SUMS.txt`, skips any app already at the latest version, installs silently per-user, and cleans up temp files automatically.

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

> **Updating later:** Both apps have built-in 1-click updates under **Settings → Updates** (or re-run the command anytime — it skips whichever app is already up to date).

### Manual Downloads
- **Combined Bundle (`Task-and-Focus-win-x64.zip`):** [Latest Bundle Releases](https://github.com/raskinbobbies/raskinbobbies.github.io/releases)
- **Task only (`TaskSetup-0.1.0.exe` / zip):** [Latest Task Releases](https://github.com/raskinbobbies/task-app/releases)
- **Focus only (`Focus-win-x64.zip`):** [Latest Focus Releases](https://github.com/raskinbobbies/focus-app/releases)

---

## How Task & Focus work together

Both apps work great standalone. Turn on the optional local bridge in **Settings** (off by default in both apps) and they talk over a private, current-user-only pipe on your PC:

1. **Triage in Task:** New asks from Outlook appear one at a time beside a live email preview. Decide in seconds — **Keep**, **Tomorrow**, **Done**, **Dismiss**, or **Not for me**.
2. **Press Launch in Focus → Focus opens:** Launching a task opens (or creates) its workspace in Focus with the email ready as a tab, plus a slim Task bar leading with a bold timer badge and **Done**, **Snooze**, **Note**, or **Keep going**.
3. **Stay in flow all day:** Right-click any tab or email in Focus to **Make this a task**, let Task's local AI **Suggest name** for views, and keep light/dark theme in sync automatically.

### See Task & Focus in action (16-second ads)

| 01 · From inbox noise to one calm workspace | 02 · Built for work laptops. Local by design. |
| --- | --- |
| [![Ad 1: From inbox noise to one calm workspace](https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/ads/task-focus-ad-workflow.png)](https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/ads/task-focus-ad-workflow.mp4)<br>[▶ Watch 16s ad (MP4)](https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/ads/task-focus-ad-workflow.mp4) | [![Ad 2: Built for work laptops. Local by design.](https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/ads/task-focus-ad-work-laptop.png)](https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/ads/task-focus-ad-work-laptop.mp4)<br>[▶ Watch 16s ad (MP4)](https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/ads/task-focus-ad-work-laptop.mp4) |

Full setup and bridge details: [Using Focus and Task together →](https://github.com/raskinbobbies/task-app/blob/main/docs/FOCUS-AND-TASK.md)

---

## Companion App 1: Task — Turn a noisy inbox into one clear thing to do next

Built for an ADHD workstyle and anyone whose day is driven by email and meetings. Task reads Classic Outlook locally on your PC, pulls out asks and follow-ups, and keeps everything else out of the way until you ask for it.

### How it works — end-to-end example
1. **Email arrives in Outlook:** Alex sends *"Can you review the Q3 budget draft and send feedback by Thursday?"* Task reads the email locally via Classic Outlook COM, and the on-device **Qwen3-4B** model identifies it as a direct ask (ignoring FYIs, newsletters, and automated alerts), extracting the title, requester, and due date into **Triage**.
2. **Triage in seconds:** Open **Triage**, glance at *"Review Q3 budget draft"* beside the live email preview, and click **Keep** (or **Tomorrow**, **Done**, **Dismiss**, or **Not for me**, which teaches Task locally to skip similar asks).
3. **Work on one thing in Now:** Task picks one hero task for **Now** by ranking overdue/due-soon items, chased threads, and your Contact priority (`Top` / `High` / `Normal` / `Low`) — and you can click **Done for now**, **Tomorrow**, or any item in **Today's plan** / **All tasks** to switch anytime. Open the email or click **Launch in Focus** to work with your spreadsheet and tabs beside it.
4. **Complete & track follow-ups:** Click **Done** in Task (or Focus's Task bar) to log it under **Done today** and move on. If your reply asked Alex for updated numbers, Task's local **Sent Items** scan automatically adds that follow-up to **Waiting on**.

> **Does Task change anything in Outlook?** **No — read-only by default.** Keeping, snoozing, completing, or dismissing a task only updates Task's local database; Task never sends, replies to, edits, moves, or deletes emails. The only optional Outlook write is **"Mark email as read in Outlook"** when you triage or act on a task, which is **off by default** and opt-in under **Settings → Mail**.

### 1. Focus on one thing — with Today's plan beside it
**Now** pairs your current hero task on the left — with a live in-memory Outlook email preview (plus an optional 1–2 sentence local Qwen **AI summary**, never stored on disk), **Launch in Focus**, **Done**, **Done for now**, **Tomorrow** & **Not for me**, crisp utility icon actions, a quiet daily **Copilot check-in banner**, and **Done today** + **Wrap up** underneath — with **Today's plan** (shaded calendar meetings, drag-to-reorder task slots, and Won't-fit) on the right.

![Task Now screen in light mode](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-now-light.png?v=8c1f3b5)

### 2. Triage
Open **Triage** from the sidebar (with a live count badge) or from the cobalt banner on **Now**. Sort Outlook email asks one at a time beside a live preview — **Keep**, **Tomorrow**, **Done**, **Dismiss** (drop once without changing learning), or **Not for me** (drop & teach Task to skip similar asks without muting future emails on the thread) — with chased items first and a **Refresh** button (`F5`).

![Task Triage screen in light mode](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-triage-light.png?v=8c1f3b5)

### 3. All tasks, Waiting on & Contacts
- **All tasks** shows both active and snoozed tasks, color-codes urgency (red/amber left bars) and closed state (emerald **Done**, muted rose **Dropped** / **Not for me**), puts your clickable **Category** pill right in the top header (which local Qwen learns to auto-assign from your past examples), supports **Fold into…** to merge duplicate/sub-tasks with Undo, an **Asked again** filter chip, and a vertical-rail timeline.
- **Waiting on** scans **Sent Items** to track things you asked others for, with live sent-email previews and **Still waiting** nudges.
- **Contacts** organizes people by email domain / Outlook GAL team or topic in both a compact **List** view (with personal memos and cobalt open-task pills) and a zoomable top-to-bottom **Org Chart Map**.

![Task All tasks split view in light mode](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-alltasks-light.png?v=8c1f3b5)

![Task Waiting on view in light mode](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-waiting-light.png?v=8c1f3b5)

![Task Contacts view in light mode](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-contacts-light.png?v=8c1f3b5)

### 4. This week & two-second capture
- **This week** centers the displayed week between `<` and `>` navigation arrows, with emerald Done checkmarks, Slipped & Owed columns, and every task clickable.
- **Quick capture anywhere:** `Ctrl+Alt+Space` to type a task, `Ctrl+Alt+V` from clipboard, and a post-meeting popup with optional local Whisper voice-to-text.

![Task This week view in light mode](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-week-light.png?v=8c1f3b5)

### 5. Ask Copilot (optional, manual clipboard bridge)
Because Teams chats and meeting transcripts aren't available through local Outlook COM, **Ask Copilot** offers an optional manual bridge in the sidebar: pick a date, click **1. Copy prompt**, paste it yourself into your own Microsoft 365 Copilot window (it also asks for each person's email so Task can link them in Contacts), then click **2. Paste reply** to review proposed tasks one by one (`1 / N`). Task never connects to Copilot or Microsoft Graph — you choose if and when to use your organization's Copilot, separate from Task's 100% local email scanning.

![Task Ask Copilot review card in light mode](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-copilot-light.png?v=8c1f3b5)

---

## Companion App 2: Focus — Keep every window, web page, and email for one task together

Group native Windows apps, browser tabs, and Outlook emails for one project into a single named **focus view**. Switch views and Focus hides the other projects' windows and suspends their web tabs; close a tab or quit Focus and every app returns to your desktop untouched.

### 1. One view per project — with split panes and Outlook beside your work
Put a spreadsheet, Word doc, browser tabs, and the project's Outlook email panel into one view, then split side-by-side or top-to-bottom whenever you need to compare things. Park finished views without losing their tabs or split layout.

![Focus split-pane view in light mode](https://raw.githubusercontent.com/raskinbobbies/focus-app/main/docs/screenshots/workspace-split-light.png?v=b6906ca)

### 2. Drag windows in, and stay in flow with the slim Task bar
Drag any open window by its title bar to drop it onto a view (or **+ New view**). Press `Ctrl+T` for a new web tab inside the view, or `Ctrl+W` to return a window tab to your desktop without closing the app. When paired with Task, a slim bar at the top shows your running task, timer, and **Done** / **Snooze** / **Note** actions.

![Focus workspace in light mode with Task bar](https://raw.githubusercontent.com/raskinbobbies/focus-app/main/docs/screenshots/workspace-light.png?v=b6906ca)

### 3. Switch projects in a second
- **`Ctrl+Alt+Space`** opens the **Quick switcher** (customizable in Settings).
- **`Alt+Q`** opens the **All Views overview**.
- **`Alt+\``** cycles recent views, **`Ctrl+Alt+1…9`** jumps directly, and the optional **floating switcher pill** puts views and your running Task timer one click away.

![Focus Quick switcher and floating pill in light mode](https://raw.githubusercontent.com/raskinbobbies/focus-app/main/docs/screenshots/quick-switcher-light.png?v=b6906ca)

### 4. Hands off games and full-screen apps
Focus never touches full-screen apps or anything on your **Hands off** list (such as games and anti-cheat software) — never inspecting their process, watching them, or drawing over them.

![Focus Settings with Hands off exclusions in light mode](https://raw.githubusercontent.com/raskinbobbies/focus-app/main/docs/screenshots/settings-handsoff-light.png?v=b6906ca)

---

## Privacy & Requirements (IT & Security overview)

- **Local desktop Outlook COM (read-only by default):** Task never connects to Microsoft 365 cloud servers, never uses Microsoft Graph or Entra/Azure app registrations, and never asks for passwords or OAuth tokens. It talks to the Classic Outlook desktop app already open on your PC via standard Windows COM Automation. Actions in Task never send, edit, move, or delete emails; the only optional write is **"Mark email as read in Outlook"** on triage/action, which is **off by default** in **Settings → Mail**.
- **100% on-device AI & local storage:** Task runs Qwen3-4B (for email ask detection, optional live summaries, and category suggestions) and optional Whisper directly on your laptop's CPU/RAM (staying paused on battery until plugged in or you click *Read now*). Email bodies are never saved to disk — live previews stay strictly in memory. No accounts, cloud sync, analytics, or crash uploads.
- **Separate optional Ask Copilot flow (manual copy/paste):** Task itself never sends data to Copilot or any cloud AI. If you choose to use **Ask Copilot**, you manually copy a prompt into your own Microsoft 365 Copilot window and paste the reply back; any data you paste into Microsoft 365 Copilot is handled under your own organization's M365 tenant policy.
- **Minimal, verifiable network traffic:** Only user-triggered model downloads and GitHub Releases update checks (fixed URLs, SHA-256 verified). Windows 10/11 (64-bit), no admin rights required, MIT open source ([raskinbobbies/task-app](https://github.com/raskinbobbies/task-app) · [raskinbobbies/focus-app](https://github.com/raskinbobbies/focus-app)).

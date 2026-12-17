# Task & Focus

Two local-first Windows apps for work laptops. **Task** pulls email asks out of Classic Outlook so you can work on one thing at a time. **Focus** groups the windows, browser tabs, and emails for one project into a single view.

*(Web download page: [raskinbobbies.github.io](https://raskinbobbies.github.io/). This README has the same install commands and videos for work laptops where `*.github.io` is blocked.)*

[![Watch the Task & Focus workflow video](https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/ads/task-focus-combined-poster.png)](https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/ads/task-focus-combined.mp4)
[Watch Task & Focus together (25s MP4)](https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/ads/task-focus-combined.mp4) · [Task only (20s MP4)](https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/ads/task-standalone.mp4) · [Focus only (30s MP4)](https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/ads/focus-standalone.mp4)

## Install (PowerShell, no admin rights)

Downloads the latest GitHub release, checks `SHA256SUMS.txt`, skips whichever app is already current, installs per-user, and removes temp files.

1. Press **`Win + X`** and open **Terminal** (or **Windows PowerShell**).
2. Run one of these commands:

**Task + Focus:**
```powershell
irm https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/install.ps1 | iex
```

**Task only:**
```powershell
irm https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/install-task.ps1 | iex
```

**Focus only:**
```powershell
irm https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/install-focus.ps1 | iex
```

3. Launch **Task** or **Focus** from the Start Menu. Both apps update in one click under **Settings → Updates**.

Manual downloads: [Combined bundle](https://github.com/raskinbobbies/raskinbobbies.github.io/releases) · [Task releases](https://github.com/raskinbobbies/task-app/releases) · [Focus releases](https://github.com/raskinbobbies/focus-app/releases)

## How the two apps connect

Both apps work on their own. Turn on the optional local bridge in **Settings** in either app (off by default; toggling it in one app automatically enables or disables it in the other via `%LOCALAPPDATA%\TaskFocus\bridge.json`) and they talk over a private, current-user-only named pipe on your PC:

1. An email ask arrives in Classic Outlook and shows up in **Task → Triage**. You click **Keep**.
2. On **Task → Now**, you click **Launch in Focus**. Task sends the task ID, title, and Outlook email ID over the local pipe.
3. **Focus** opens that project's view with your apps, browser tabs, Outlook email tab/popup, and an inline top timer with **Done**, **Snooze**, and **Note**.
4. When you click **Done** in Focus, Task logs it under **Done today** and moves to the next item.

Setup details: [Using Focus and Task together](https://github.com/raskinbobbies/task-app/blob/main/docs/FOCUS-AND-TASK.md).

## Task

Built for people whose workday comes from email and meetings. Task reads Classic Outlook locally, uses on-device Qwen3-4B to separate direct asks from FYIs and newsletters, and surfaces one task at a time.

Actions in Task do not change your Outlook inbox by default. Task never sends, edits, moves, or deletes mail. The only optional write is **Mark email as read in Outlook** when you triage or act on a task, which is off by default under **Settings → Mail**.

### Now & Today's plan

**Now** puts one task on the left (ranked by due date, chased threads, and contact priority) beside **Today's plan** on the right (Outlook meetings and draggable task slots). Live email previews stay in memory and are never written to disk. Click **Done for now**, **Tomorrow**, or any row in **Today's plan** to switch tasks anytime.

![Task Now screen in light mode](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-now-light.png?v=8c1f3b5)

### Triage

New asks from Outlook appear one at a time beside a live preview. Choose **Keep**, **Tomorrow**, **Done**, **Dismiss** (drop once), or **Not for me** (drop and teach the local filter to skip similar asks without muting future mail on the thread).

![Task Triage screen in light mode](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-triage-light.png?v=8c1f3b5)

### All tasks, Waiting on, Contacts & This week

- **All tasks** lists active and snoozed tasks with urgency bars, clickable header categories (learned locally by Qwen3-4B), **Fold into…** to merge duplicates, and a timeline.
- **Waiting on** reads **Sent Items** to track replies you asked other people for.
- **Contacts** groups people by email domain or Outlook team in a list view (with personal memos) and a zoomable org chart.
- **This week** shows finished tasks, slipped items, and people you owe. Quick capture works anywhere with `Ctrl+Alt+Space`, `Ctrl+Alt+V`, or the post-meeting popup (with optional local Whisper voice-to-text).

![Task All tasks view](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-alltasks-light.png?v=8c1f3b5)

![Task Waiting on view](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-waiting-light.png?v=8c1f3b5)

![Task Contacts view](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-contacts-light.png?v=8c1f3b5)

![Task This week view](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-week-light.png?v=8c1f3b5)

### Ask Copilot (optional, manual clipboard bridge)

Teams chats and meeting transcripts are not exposed through local Outlook COM. **Ask Copilot** lets you copy a prompt, paste it yourself into your organization's Microsoft 365 Copilot window, and paste the reply back to review proposed tasks one by one. Task never connects to Copilot or Microsoft Graph.

![Task Ask Copilot review card](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-copilot-light.png?v=8c1f3b5)

## Focus

Focus groups native Windows apps, browser tabs, and Outlook emails for one project into a named view. Switching views hides the other projects' windows and suspends their web tabs. Closing a tab or quitting Focus returns every app to your desktop untouched.

### Split panes & tabs

Keep a spreadsheet, document, browser tabs, and Outlook emails in one view, split side-by-side or top-to-bottom. Park finished views to store their layout out of your active list.

![Focus split-pane view](https://raw.githubusercontent.com/raskinbobbies/focus-app/main/docs/screenshots/workspace-split-light.png?v=b6906ca)

### Drag windows in & inline Task controls

Drag any open window by its title bar onto a view (or **+ New view**). Press `Ctrl+T` for a web tab or `Ctrl+W` to release a window back to the desktop without closing the app. When paired with Task, the top bar shows your active task timer with **Done**, **Snooze**, and **Note**.

![Focus workspace with Task bar](https://raw.githubusercontent.com/raskinbobbies/focus-app/main/docs/screenshots/workspace-light.png?v=b6906ca)

### Fast switching & Hands off

Switch views with `Ctrl+Alt+Space`, open the overview with `Alt+Q`, cycle recent views with `Alt+\``, or jump directly with `Ctrl+Alt+1…9`. Focus ignores full-screen apps and anything on your **Hands off** list (games, anti-cheat software) without inspecting or drawing over them.

![Focus Quick switcher](https://raw.githubusercontent.com/raskinbobbies/focus-app/main/docs/screenshots/quick-switcher-light.png?v=b6906ca)

![Focus Settings Hands off](https://raw.githubusercontent.com/raskinbobbies/focus-app/main/docs/screenshots/settings-handsoff-light.png?v=b6906ca)

## Privacy & requirements

- **Local Outlook COM (read-only by default):** Task connects to the Classic Outlook desktop app already open on your PC via Windows COM Automation. No Microsoft Graph, Entra app registration, passwords, or OAuth tokens.
- **On-device AI & local storage:** Qwen3-4B and optional Whisper run on your laptop's CPU/RAM (paused on battery unless you click *Read now*). Email bodies stay in memory and are never saved to disk. No accounts, telemetry, or crash uploads.
- **Manual Ask Copilot:** Task never sends data to Copilot. Anything you choose to paste into Microsoft 365 Copilot is governed by your own organization's M365 policy.
- **Network & system:** Only user-triggered model downloads and GitHub Releases update checks (fixed URLs, SHA-256 verified). Requires Windows 10/11 (64-bit), no admin rights. MIT open source ([task-app](https://github.com/raskinbobbies/task-app) · [focus-app](https://github.com/raskinbobbies/focus-app)).

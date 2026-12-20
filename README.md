# Task & Focus

Two local-first Windows apps for work laptops. **Task** pulls email asks out of Classic Outlook so you can work on one thing at a time. **Focus** groups the windows, browser tabs, and emails for one project into a single view.

*(Web download page: [raskinbobbies.github.io](https://raskinbobbies.github.io/). This README has the same install commands and videos for work laptops where `*.github.io` is blocked.)*

### Task (20s)

https://github.com/user-attachments/assets/56a8821d-0f6d-45ff-8ab4-a9057ba10c95

Can't see the video? [Open task-standalone.mp4](https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/ads/task-standalone.mp4)

### Focus (30s)

https://github.com/user-attachments/assets/a5feb60c-cb44-4bb9-8b58-15ea27d464a9

Can't see the video? [Open focus-standalone.mp4](https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/ads/focus-standalone.mp4)

### Task + Focus (25s)

https://github.com/user-attachments/assets/6372b60c-0fd6-44a1-9aea-bdd71979c0af

Can't see the video? [Open task-focus-combined.mp4](https://raw.githubusercontent.com/raskinbobbies/raskinbobbies.github.io/main/ads/task-focus-combined.mp4)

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

3. Launch **Task** or **Focus** from the Start Menu. Update in one click under **Settings → Updates & Setup** (Task) or **Settings → Updates** (Focus).

Manual downloads: [Combined bundle](https://github.com/raskinbobbies/raskinbobbies.github.io/releases) · [Task releases](https://github.com/raskinbobbies/task-app/releases) (`TaskSetup-*.exe`) · [Focus releases](https://github.com/raskinbobbies/focus-app/releases)

**For IT reviewers:** [inspect `install.ps1` first](install.ps1). It checks every downloaded release file against `SHA256SUMS.txt` before running or extracting it, but the one-liner itself fetches the script from `main`. To avoid that, replace `main` in the URL with a commit SHA you have reviewed, or download from the release pages above. To build from source, see [Task: Build and test](https://github.com/raskinbobbies/task-app#build-and-test) and [Focus: Build, test, and publish](https://github.com/raskinbobbies/focus-app#build-test-and-publish). `TASK_FOCUS_FORCE=1` reinstalls even when the installed version is current.

The bundle and Focus zip include `FocusHelper.exe`, an optional helper that is off by default and only needed if you want Focus to manage windows of apps running as administrator.

## Before you start

- **Classic Outlook required for Task.** Task reads mail from the Classic Outlook desktop app. The new Outlook for Windows is not supported.
- **Unsigned preview builds.** SmartScreen may say "Windows protected your PC". Click **More info → Run anyway**, or first check the file against `SHA256SUMS.txt` on the release page.
- **First run of Task.** Open **Settings** and download the local AI model once (about 2.5 GB). While it reads mail it uses about 2–4 GB of RAM, then unloads when idle.

## How the two apps connect

Both apps work on their own. Turn on the optional local bridge (off by default) with **Connect with Task** in Focus **Settings → General**, or the matching switch in Task's Settings; the choice is shared through `%LOCALAPPDATA%\TaskFocus\bridge.json`. The two apps then talk over a private, current-user-only named pipe on your PC:

1. An email ask arrives in Classic Outlook and shows up in **Task → Triage**. You click **Keep**.
2. On **Task → Now**, you click **Launch in Focus**. Task sends the task ID, title, and Outlook email ID over the local pipe.
3. **Focus** opens that project's view and always opens or brings forward the task's email, with your apps and browser tabs beside it. The top bar shows the running timer and a compact **Task actions** menu (Done, Snooze, Keep going, Note).
4. When you pick **Done** in Focus, Task logs it under **Done today** and moves to the next item. **Reply with files…** opens an unsent Outlook reply with the view's Word, Excel, or PowerPoint files attached.

Setup details: [Using Focus and Task together](https://github.com/raskinbobbies/task-app/blob/main/docs/FOCUS-AND-TASK.md).

## Task

Built for people whose workday comes from email and meetings. Task reads Classic Outlook locally, uses on-device Qwen3-4B to separate direct asks from FYIs and newsletters, and surfaces one task at a time.

Task never sends, moves, or deletes mail. Keeping, snoozing, completing, or dismissing a task changes only Task's local database. A few optional actions you trigger yourself do touch Outlook: **Mark email as read in Outlook** (off by default under **Settings → Mail**), and **Reply with files…** or **Schedule meeting…**, which open a pre-filled, **unsent** Outlook reply or meeting invite for you to review and send.

### Now & Today's plan

**Now** puts one task on the left (ranked by due date, chased threads, and contact priority) beside **Today's plan** on the right (Outlook meetings and draggable task slots). Each task shows a one-sentence local AI summary under its title (saved locally, so it shows at once even when Outlook is closed) above a live email preview. Use **Done ▾** (`Done`, `Pause & pick up later…`, `Tomorrow`), **Dismiss**, or any row in **Today's plan** to move through your day. Source pills (`Outlook`, `Teams`, `Meeting`, `Note`, `Voice`, `Screen`, `Copilot`) show where each task came from.

![Task Now screen in light mode](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-now-light.png?v=900ebb9)

### Triage

New asks from Outlook appear one at a time beside a live preview, with `1 of N` and **↻** inside the card header. Choose **Keep**, **Tomorrow**, **Done**, or **Dismiss** (`K / S / D / N`, `F5` to refresh).

![Task Triage screen in light mode](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-triage-light.png?v=900ebb9)

### All tasks, Waiting on, Contacts & This week

- **All tasks** lists active and snoozed tasks with full unwrapped titles, source labels, urgency bars, clickable header categories (with inline **+ New category…** and local Qwen3-4B auto-tagging), **Schedule meeting…** and **Fold into…** (merge duplicates) in the **⋯** menu, a unified action bar, and inline **Edit** for your timeline notes.
- **Waiting on** reads **Sent Items** to track replies you asked other people for.
- **Contacts** groups people by email domain or Outlook team in a list view (with personal memos and priority tiers) and a zoomable org chart.
- **This week** shows finished tasks, slipped items, and people you owe.
- **Quick capture & Your work:** Capture anywhere with `Ctrl+Alt+Space` (with local Whisper hold-`Space` voice-to-text), clipboard capture with `Ctrl+Alt+V` (Task detects where the text came from, such as Teams or Outlook, and local Qwen3-4B pulls out a title, requester, and due date while keeping the full text in notes), `Win+Shift+A` screen-region OCR, or the post-meeting popup. Under **Settings → You**, set **My role**, **Usually mine**, and **Usually not mine** chips (or click **Draft from my recent emails**) to guide local Qwen3-4B.

![Task All tasks view](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-alltasks-light.png?v=900ebb9)

![Task Waiting on view](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-waiting-light.png?v=900ebb9)

![Task Contacts view](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-contacts-light.png?v=900ebb9)

![Task This week view](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-week-light.png?v=900ebb9)

### Ask Copilot (optional, manual clipboard bridge)

**Ask Copilot** on any task is one click: it copies a full prompt about that task for you to paste into Microsoft 365 Copilot. **Summarize for Copilot** copies your done tasks for a month, quarter, year, or all time, ready for a status report. Both only copy to the clipboard.

Teams chats and meeting transcripts are not exposed through local Outlook COM. **Ask Copilot** lets you copy a prompt, paste it yourself into your organization's Microsoft 365 Copilot window, and paste the reply back (or click **Paste reply →** on **Now** to jump straight into review) to **Keep**, mark **Done**, or **Dismiss** proposed tasks one by one. Task never connects to Copilot or Microsoft Graph.

![Task Ask Copilot review card](https://raw.githubusercontent.com/raskinbobbies/task-app/main/docs/screenshots/wide-copilot-light.png?v=900ebb9)

## Focus

Focus groups native Windows apps, browser tabs, and Outlook emails for one project into a named view. Switching views hides the other projects' windows and suspends their web tabs. Closing a tab or quitting Focus returns every app to your desktop untouched.

### Split panes, tabs & compact email popups

Keep a spreadsheet, document, and browser tabs in one view, split side-by-side or top-to-bottom. Project emails from Classic Outlook sit as compact icon tabs on the right side of the top bar (hover for the full subject, click to toggle a floating popup, or right-click **Dock in view**). Park finished views to store their layout out of your active list, or use **Close view and windows** to close a view and its apps cleanly (keeping Save prompts safe).

![Focus split-pane view](https://raw.githubusercontent.com/raskinbobbies/focus-app/main/docs/screenshots/workspace-split-light.png?v=b9c1f77)

### Drag windows in & inline Task controls

Drag any open window by its title bar onto a view (or **+ New view**). Press `Ctrl+T` for a web tab or `Ctrl+W` (or **Pop out**) to release a window back to the desktop without closing the app. An empty view shows a **Launchpad** (a mini desktop of your shortcuts plus your default browser's bookmarks). When paired with Task, the top bar shows your active task timer and a compact **Task actions** menu, and **Reply with files…** attaches the view's Office files to an unsent Outlook reply.

![Focus workspace with Task bar](https://raw.githubusercontent.com/raskinbobbies/focus-app/main/docs/screenshots/workspace-light.png?v=b9c1f77)

### Fast switching & Hands off

Switch views with `Ctrl+Alt+K`, open the overview with `Alt+Q`, cycle recent views with `` Alt+` ``, or jump directly with `Ctrl+Alt+1…9`. Hover Focus on the Windows taskbar to see a thumbnail for each view and click one to switch. Focus ignores full-screen apps and anything on your **Hands off** list (games, anti-cheat software) without inspecting or drawing over them.

![Focus Quick switcher](https://raw.githubusercontent.com/raskinbobbies/focus-app/main/docs/screenshots/quick-switcher-light.png?v=b9c1f77)

![Focus Settings Hands off](https://raw.githubusercontent.com/raskinbobbies/focus-app/main/docs/screenshots/settings-handsoff-light.png?v=b9c1f77)

## Privacy & requirements

- **Local Outlook COM:** Task connects to the Classic Outlook desktop app already open on your PC via Windows COM Automation. No Microsoft Graph, Entra app registration, passwords, or OAuth tokens. It never sends, moves, or deletes mail (see the optional actions above).
- **On-device AI & local storage:** Qwen3-4B and optional Whisper run on your laptop's CPU and RAM (paused on battery unless you click *Read now*). While a new email waits for the local model, its body is queued briefly in local `pipeline.db` and purged (`secure_delete`) as soon as it is read. Task's main SQLite database (`task.db`) never stores email bodies — only your tasks, notes, contacts, and cached one-sentence AI summaries of mails (up to 1,000). No accounts, telemetry, or crash uploads.
- **Manual Ask Copilot:** Task never sends data to Copilot. **Ask Copilot** and **Summarize for Copilot** only copy a prompt to your clipboard; anything you paste into Microsoft 365 Copilot follows your organization's Microsoft 365 policy.
- **Network:** Task and Focus check GitHub Releases for updates (turn this off in **Settings → Updates & Setup** in Task, or **Settings → Updates** in Focus). Task downloads its local models from Hugging Face only when you ask. Focus's web tabs (WebView2) browse the web like any browser. No telemetry, no Microsoft Graph, no OAuth.
- **System:** Windows 10/11 (64-bit), no admin rights. MIT open source ([task-app](https://github.com/raskinbobbies/task-app) · [focus-app](https://github.com/raskinbobbies/focus-app)).

## Where data lives & uninstall

- Task: `%LOCALAPPDATA%\Task`. Focus: `%LOCALAPPDATA%\Focus`. Bridge setting: `%LOCALAPPDATA%\TaskFocus\bridge.json`.
- **Uninstall Task** from **Settings → Apps → Installed apps** (it asks whether to delete its data).
- **Uninstall Focus** by quitting it from the tray, then deleting `%LOCALAPPDATA%\Programs\Focus` and its Start Menu shortcut (`Focus.lnk`), and optionally `%LOCALAPPDATA%\Focus`.

# Claude Code Notify

Sound + popup notifications for [Claude Code](https://docs.anthropic.com/en/docs/claude-code) so you never miss when a task finishes or a decision is needed.

> **Read this before installing.**
>
> Two of the files involved — `settings.json` and `CLAUDE.md` — are shared config
> that Claude Code and other tools also write to. This repo will never overwrite
> them for you: the setup scripts install the notification script and the
> `/notify` command, then print the two snippets for you to **merge** by hand.
>
> If you manage your dotfiles with chezmoi, Nix, stow or similar, treat this repo
> as a **reference implementation** and let your dotfile manager own the live
> config. Running an installer that writes `~/.claude/` directly will fight your
> manager and can silently drop hooks you depend on.

## Features

- **Glass sound** (macOS) / **System asterisk sound** (Windows) plays immediately
- **Popup dialog** shows the project name and task context (e.g. "[My Project] Auth module refactored -- ready for review")
- **Auto-navigate back to Cursor** after clicking "Got it" (macOS) or "OK" (Windows)
- Works with Claude Code hooks (`permission_prompt`) for automatic notifications
- Works with the `/notify` slash command for on-demand notifications

## Prerequisites

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) installed and working
- macOS: Python 3 (pre-installed on modern macOS)
- Windows: PowerShell 5.1+ (pre-installed on Windows 10/11)

## Installation

### macOS

**Option A: Automated setup**

```bash
cd /path/to/claude-code-notify
chmod +x setup-macos.sh
./setup-macos.sh
```

Then open Claude Code and run `/hooks` to verify the hook is registered.

**Option B: Manual setup**

1. Copy the two files that are safe to copy:

```bash
mkdir -p ~/.claude/commands
cp macos/notify.sh ~/.claude/notify.sh
cp macos/commands/notify.md ~/.claude/commands/notify.md
chmod +x ~/.claude/notify.sh
```

2. **Merge** the hook from `macos/settings.json` into the `"hooks"` object of
   your existing `~/.claude/settings.json`. Do not copy the file over the top —
   yours likely contains other hooks, permissions and a model setting:

```json
"Notification": [
  {
    "matcher": "permission_prompt",
    "hooks": [
      { "type": "command", "command": "~/.claude/notify.sh" }
    ]
  }
]
```

3. **Append** the contents of `macos/CLAUDE.md` to your existing
   `~/.claude/CLAUDE.md`. Again, append rather than replace — that file usually
   holds global instructions unrelated to notifications.

4. Open Claude Code and run `/hooks` to verify the hook is registered.

### Windows

**Option A: Automated setup**

Open PowerShell and run:

```powershell
cd \path\to\claude-code-notify
.\setup-windows.ps1
```

Then open Claude Code and run `/hooks` to verify the hook is registered.

**Option B: Manual setup**

1. Copy the two files that are safe to copy:

```powershell
New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.claude\commands"
Copy-Item windows\notify.ps1 "$env:USERPROFILE\.claude\notify.ps1"
Copy-Item windows\commands\notify.md "$env:USERPROFILE\.claude\commands\notify.md"
```

2. **Merge** the hook from `windows\settings.json` into the `"hooks"` object of
   your existing `%USERPROFILE%\.claude\settings.json`. Do not copy the file
   over the top — yours likely contains other hooks, permissions and a model
   setting:

```json
"Notification": [
  {
    "matcher": "permission_prompt",
    "hooks": [
      { "type": "command", "command": "powershell -ExecutionPolicy Bypass -File \"%USERPROFILE%\\.claude\\notify.ps1\"" }
    ]
  }
]
```

3. **Append** the contents of `windows\CLAUDE.md` to your existing
   `%USERPROFILE%\.claude\CLAUDE.md`. Again, append rather than replace.

4. Open Claude Code and run `/hooks` to verify the hook is registered.

## Usage

Append `/notify` to any instruction in Claude Code:

```
refactor the auth module /notify
fix the failing tests in user-service /notify
update the API docs for v2 endpoints /notify
```

Claude will complete all the requested work, then play a sound and show a popup with context about what was done.

Notifications also fire automatically whenever Claude Code hits a permission prompt (configured via the `permission_prompt` hook).

## How It Works

This package uses two Claude Code mechanisms:

1. **Hooks** (`settings.json`): The `permission_prompt` hook runs the notification script whenever Claude Code pauses to ask for permission. This gives you an audible + visual alert so you can switch back to approve or deny.

2. **Slash command** (`commands/notify.md` + `CLAUDE.md`): The `/notify` command instructs Claude to run the notification script as its very last step after completing all work. The `CLAUDE.md` file teaches Claude how to use the script and format contextual messages.

The notification script itself reads a JSON message from stdin, extracts the project name from the current working directory, plays a system sound, and shows a dialog. When you dismiss the dialog, it brings Cursor back to the foreground.

## Automated Setup

You can paste the following prompt directly into Claude Code to have it set everything up for you:

```
Set up Claude Code notifications for me from the repo at: [PATH_TO_REPO]

Copy ONLY these two files into my Claude config directory (~/.claude/ on macOS,
%USERPROFILE%\.claude\ on Windows):
  - notify.sh   (macOS)  /  notify.ps1 (Windows)   -> the config dir root
  - commands/notify.md                             -> the commands/ subdirectory
On macOS, chmod +x the notify script.

Do NOT overwrite settings.json or CLAUDE.md. Both are shared config that
already contain unrelated hooks, permissions, model settings and instructions.
Instead:
  - MERGE the "Notification" hook from the repo's settings.json into the
    "hooks" object of my existing settings.json, leaving every other key intact.
  - APPEND the repo's CLAUDE.md content to the end of my existing CLAUDE.md.
If either file does not exist yet, create it from the repo copy.

Show me the diff for those two merges before writing them. Then run /hooks.
```

Replace `[PATH_TO_REPO]` with the actual path to this repository on your machine.

The "do not overwrite" wording matters: an earlier version of this prompt just
said *copy the notification files to `~/.claude/`*, which an agent can
reasonably read as "copy all five," wiping a populated `settings.json` and
`CLAUDE.md` in one step.

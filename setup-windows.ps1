# Automated setup for Claude Code Notify (Windows)
#
# This installs the notification payload ONLY.
#
# It deliberately does not write settings.json or CLAUDE.md. On any machine
# you have been using for a while, those files already hold hooks, permissions,
# model choices and instructions that have nothing to do with notifications,
# and copying over them destroys all of it. The snippets you need to MERGE
# into those two files are printed at the end of this run.

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ClaudeDir = Join-Path $env:USERPROFILE ".claude"
$CommandsDir = Join-Path $ClaudeDir "commands"

Write-Host "Setting up Claude Code Notify for Windows..."

New-Item -ItemType Directory -Force -Path $CommandsDir | Out-Null

# Back up anything we are about to replace.
foreach ($target in @((Join-Path $ClaudeDir "notify.ps1"), (Join-Path $CommandsDir "notify.md"))) {
    if (Test-Path $target) {
        Copy-Item $target "$target.bak" -Force
        Write-Host "  backed up $(Split-Path -Leaf $target) -> $(Split-Path -Leaf $target).bak"
    }
}

Copy-Item (Join-Path $ScriptDir "windows\notify.ps1") (Join-Path $ClaudeDir "notify.ps1") -Force
Copy-Item (Join-Path $ScriptDir "windows\commands\notify.md") (Join-Path $CommandsDir "notify.md") -Force

Write-Host "  installed notify.ps1"
Write-Host "  installed commands\notify.md"
Write-Host ""
Write-Host "=================================================================="
Write-Host " 2 MANUAL STEPS REMAIN - both are merges, not overwrites"
Write-Host "=================================================================="
Write-Host ""
Write-Host "[1/2] Add this hook to the `"hooks`" object in:"
Write-Host "        $ClaudeDir\settings.json"
Write-Host "      If that file already exists, merge this in. Do NOT replace it."
Write-Host ""
Get-Content (Join-Path $ScriptDir "windows\settings.json") | ForEach-Object { Write-Host "      $_" }
Write-Host ""
Write-Host "[2/2] Append the contents of windows\CLAUDE.md to:"
Write-Host "        $ClaudeDir\CLAUDE.md"
Write-Host "      Append, do not overwrite - that file often holds unrelated"
Write-Host "      global instructions that must survive."
Write-Host ""
Write-Host "Then open Claude Code and run /hooks to verify the hook is registered."

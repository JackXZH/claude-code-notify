#!/bin/bash
# Automated setup for Claude Code Notify (macOS)
#
# This installs the notification payload ONLY.
#
# It deliberately does not write settings.json or CLAUDE.md. On any machine
# you have been using for a while, those files already hold hooks, permissions,
# model choices and instructions that have nothing to do with notifications,
# and copying over them destroys all of it. The snippets you need to MERGE
# into those two files are printed at the end of this run.

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
COMMANDS_DIR="$CLAUDE_DIR/commands"

echo "Setting up Claude Code Notify for macOS..."

mkdir -p "$COMMANDS_DIR"

# Back up anything we are about to replace.
for target in "$CLAUDE_DIR/notify.sh" "$COMMANDS_DIR/notify.md"; do
  if [ -e "$target" ]; then
    cp "$target" "$target.bak"
    echo "  backed up $(basename "$target") -> $(basename "$target").bak"
  fi
done

cp "$SCRIPT_DIR/macos/notify.sh" "$CLAUDE_DIR/notify.sh"
cp "$SCRIPT_DIR/macos/commands/notify.md" "$COMMANDS_DIR/notify.md"
chmod +x "$CLAUDE_DIR/notify.sh"

echo "  installed notify.sh"
echo "  installed commands/notify.md"
echo ""
echo "=================================================================="
echo " 2 MANUAL STEPS REMAIN - both are merges, not overwrites"
echo "=================================================================="
echo ""
echo "[1/2] Add this hook to the \"hooks\" object in:"
echo "        $CLAUDE_DIR/settings.json"
echo "      If that file already exists, merge this in. Do NOT replace it."
echo ""
sed 's/^/      /' "$SCRIPT_DIR/macos/settings.json"
echo ""
echo "[2/2] Append the contents of macos/CLAUDE.md to:"
echo "        $CLAUDE_DIR/CLAUDE.md"
echo "      Append, do not overwrite - that file often holds unrelated"
echo "      global instructions that must survive."
echo ""
echo "Then open Claude Code and run /hooks to verify the hook is registered."

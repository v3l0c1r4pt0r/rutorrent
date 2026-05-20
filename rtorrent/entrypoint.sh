#!/bin/sh
set -e

SESSION_NAME="rtorrent"

# Ensure session and download directories exist with proper permissions
mkdir -p /session /downloads

# Start rtorrent inside a detached tmux session
tmux new-session -d -s "$SESSION_NAME" "rtorrent"

echo "rtorrent started in tmux session '${SESSION_NAME}'."
echo "Attach with: tmux attach -t ${SESSION_NAME}"

# Keep the container alive and tail tmux output
exec tail -f /dev/null

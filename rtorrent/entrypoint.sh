#!/bin/sh
set -e

mkdir -p /session /downloads

# Remove stale lockfile if container was killed uncleanly
rm -f /session/rtorrent.lock

tmux new-session -d -s rtorrent "rtorrent"

echo "rtorrent started — SCGI on :8080"
echo "Attach: docker exec -it rtorrent tmux attach -t rtorrent"

exec tail -f /dev/null

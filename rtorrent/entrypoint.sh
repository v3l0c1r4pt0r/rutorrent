#!/bin/sh
set -e

mkdir -p /session /downloads

# Start rtorrent in tmux
tmux new-session -d -s rtorrent "rtorrent"

echo "Waiting for SCGI socket at /tmp/rtorrent.sock..."
for i in $(seq 1 30); do
  [ -S /tmp/rtorrent.sock ] && break
  sleep 1
  echo "  ...${i}s"
done

if [ ! -S /tmp/rtorrent.sock ]; then
  echo "ERROR: SCGI socket not created after 30s — check rtorrent logs" >&2
  tmux pipe-pane -t rtorrent -o "cat >> /tmp/rtorrent-tmux.log"
  cat /tmp/rtorrent-tmux.log 2>/dev/null || true
  exit 1
fi

# World-readable so lighttpd (different user) can connect
chmod 666 /tmp/rtorrent.sock

echo "Socket ready, starting lighttpd..."
lighttpd -D -f /etc/lighttpd/lighttpd.conf &

echo ""
echo "rtorrent  : running in tmux session 'rtorrent'"
echo "XMLRPC    : http://localhost:8080/RPC2"
echo "Attach    : docker exec -it rtorrent tmux attach -t rtorrent"

exec tail -f /dev/null

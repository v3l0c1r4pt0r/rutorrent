#!/bin/sh
set -e

# Ensure directories exist
mkdir -p /session /downloads

# Fix socket permissions so lighttpd can read it after rtorrent creates it
# We start rtorrent first, wait for socket, then start lighttpd

tmux new-session -d -s rtorrent "rtorrent"

echo "Waiting for SCGI socket..."
for i in $(seq 1 30); do
  [ -S /tmp/rtorrent.sock ] && break
  sleep 1
done

if [ ! -S /tmp/rtorrent.sock ]; then
  echo "ERROR: rtorrent SCGI socket not created after 30s" >&2
  exit 1
fi

chmod 660 /tmp/rtorrent.sock

lighttpd -D -f /etc/lighttpd/lighttpd.conf &

echo "rtorrent running in tmux session 'rtorrent'"
echo "XMLRPC endpoint: http://localhost:8080/RPC2"
echo "Attach with: tmux attach -t rtorrent"

exec tail -f /dev/null

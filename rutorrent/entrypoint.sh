#!/bin/sh
set -e

mkdir -p /tmp/rutorrent-logs
chown -R nginx:nginx /tmp/rutorrent-logs /var/www/rutorrent

rm -rf /var/www/rutorrent/plugins/rss

php-fpm83 -D
exec nginx -g "daemon off;"

FROM alpine:3.21

RUN apk add --no-cache \
    rtorrent \
    tmux \
    && mkdir -p /session /downloads

COPY rtorrent.rc /root/.rtorrent.rc

VOLUME ["/session", "/downloads"]

EXPOSE 6881/tcp 6881/udp 8080

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]

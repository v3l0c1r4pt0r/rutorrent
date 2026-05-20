FROM alpine:3.21

RUN apk add --no-cache \
    nginx \
    php83 \
    php83-fpm \
    php83-curl \
    php83-json \
    php83-mbstring \
    php83-xml \
    php83-zip \
    php83-session \
    php83-sockets \
    php83-ctype \
    php83-phar \
    curl \
    git \
    && ln -sf /usr/bin/php83 /usr/bin/php

# Download ruTorrent
ARG RUTORRENT_VERSION=4.3.3
RUN curl -fsSL \
    "https://github.com/Novik/ruTorrent/archive/refs/tags/v${RUTORRENT_VERSION}.tar.gz" \
    | tar -xz -C /var/www/ \
    && mv /var/www/ruTorrent-${RUTORRENT_VERSION} /var/www/rutorrent \
    && chown -R nginx:nginx /var/www/rutorrent

COPY nginx.conf       /etc/nginx/nginx.conf
COPY php-fpm.conf     /etc/php83/php-fpm.d/www.conf
COPY rutorrent.conf   /var/www/rutorrent/conf/config.php
COPY entrypoint.sh    /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 80

ENTRYPOINT ["/entrypoint.sh"]

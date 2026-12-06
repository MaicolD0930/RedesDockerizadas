FROM lscr.io/linuxserver/webtop:alpine-xfce

RUN apk add --no-cache \
    openssh-client \
    bind-tools \
    lftp \
    curl \
    iproute2 \
    iputils \
    mousepad \
    && printf '#!/bin/sh\nif [ "$1" = "bound" ] || [ "$1" = "renew" ]; then\n  ip addr add "$ip/$mask" dev "$interface" 2>/dev/null || true\nfi\n' > /usr/local/bin/dhcp-add.sh \
    && chmod +x /usr/local/bin/dhcp-add.sh

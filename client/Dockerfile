FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    iputils-ping \
    iproute2 \
    curl \
    dnsutils \
    openssh-client \
    ftp \
    isc-dhcp-client \
    netcat-openbsd \
    nano \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /root

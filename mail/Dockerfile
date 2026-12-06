FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    postfix \
    dovecot-imapd \
    dovecot-pop3d \
    mailutils \
    && rm -rf /var/lib/apt/lists/*

# Crear usuarios de prueba @techit.com.co con buzon Maildir
RUN useradd -m -s /bin/bash juan && echo "juan:techit123" | chpasswd \
    && useradd -m -s /bin/bash maria && echo "maria:techit123" | chpasswd \
    && mkdir -p /home/juan/Maildir/{cur,new,tmp} /home/maria/Maildir/{cur,new,tmp} \
    && chown -R juan:juan /home/juan/Maildir \
    && chown -R maria:maria /home/maria/Maildir

COPY main.cf /etc/postfix/main.cf
COPY dovecot.conf /etc/dovecot/dovecot.conf
COPY start.sh /usr/local/bin/start.sh
RUN sed -i 's/\r$//' /usr/local/bin/start.sh && chmod +x /usr/local/bin/start.sh

EXPOSE 25 110 143 587
CMD ["/usr/local/bin/start.sh"]

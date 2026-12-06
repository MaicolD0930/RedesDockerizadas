FROM alpine:3.20

RUN apk add --no-cache openssh bash \
    && adduser -D -s /bin/bash admin \
    && echo "admin:techit123" | chpasswd \
    && ssh-keygen -A \
    && sed -i 's/#PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config \
    && sed -i 's/#PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config \
    && echo "Banner /etc/ssh/banner.txt" >> /etc/ssh/sshd_config \
    && printf "\nBienvenido al servidor corporativo de TECHIT S.A. (VLAN 30 - Sistemas)\n\n" > /etc/motd

COPY banner.txt /etc/ssh/banner.txt

EXPOSE 22
CMD ["/usr/sbin/sshd", "-D", "-e"]

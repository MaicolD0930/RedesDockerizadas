FROM alpine:3.20

RUN apk add --no-cache vsftpd \
    && adduser -D -h /home/ftpuser -s /sbin/nologin ftpuser \
    && echo "ftpuser:techit123" | chpasswd \
    && mkdir -p /home/ftpuser/archivos \
    && echo "Archivo de prueba inicial en SRV-MED-2 (TECHIT S.A.)" > /home/ftpuser/archivos/bienvenida.txt \
    && chown -R ftpuser:ftpuser /home/ftpuser

COPY vsftpd.conf /etc/vsftpd/vsftpd.conf

EXPOSE 21 21100-21110
CMD ["/usr/sbin/vsftpd", "/etc/vsftpd/vsftpd.conf"]

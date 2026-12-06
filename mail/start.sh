#!/bin/bash
set -e

# Asegurar estructura de colas, permisos y desactivar chroot en Docker
mkdir -p /var/spool/postfix/private
chown -R postfix:postfix /var/spool/postfix/private
postconf -F '*/*/chroot = n'
newaliases

# Iniciar Postfix en segundo plano y Dovecot en primer plano
postfix start
exec dovecot -F

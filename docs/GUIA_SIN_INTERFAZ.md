# Guía de Validación SIN Interfaz Gráfica (100% Consola) – Reto 2 TECHIT S.A.

Cada sección corresponde directamente a un requisito del enunciado del **Reto 2** y explica **qué comando ejecutar** y **por qué / qué demuestra**.

---

## 1. Infraestructura en contenedores y esquema IP (`FinalRedes`)

*Ejecutar en PowerShell (en `c:\Users\maico\OneDrive\Documentos\Proyectos\Cursor\U\Redes\techit-docker`):*

| Comando | ¿Por qué se ejecuta / qué demuestra? |
|---|---|
| `docker compose up -d` | Levanta en segundo plano los servidores (`SRV-MED-1` y `SRV-MED-2`), todos los servicios y el cliente Ubuntu sin necesidad de interfaz gráfica. |
| `docker ps --format "table {{.Names}}\t{{.Status}}"` | Demuestra que el servidor, el cliente y los 6 servicios obligatorios están corriendo en contenedores sobre un equipo real. |
| `docker network inspect techit-net --format "{{range .IPAM.Config}}Subred: {{.Subnet}} \| Gateway: {{.Gateway}}{{end}}"` | Valida que la red Docker usa exactamente la subred del taller final (`172.16.1.128/27`, VLAN 30 Sistemas) y su gateway (`172.16.1.129`). |
| `docker exec -it techit-client bash` | Abre una terminal interactiva dentro del **cliente Linux (Ubuntu)** para hacer todas las pruebas desde el lado del usuario, igual que en una red real. |

*(Todos los comandos de los puntos 2 al 8 se ejecutan **dentro de `techit-client`**).*

---

## 2. Verificación de IP y conectividad del cliente

| Comando | ¿Por qué se ejecuta / qué demuestra? |
|---|---|
| `ip -4 addr show eth0` | Muestra la IP fija del cliente (`172.16.1.132/27`) y el broadcast (`172.16.1.159`), confirmando que está dentro del bloque reservado `.129–.138` de la VLAN 30. |
| `ping -c 2 172.16.1.130` | Confirma conectividad de capa 3 (ICMP) hacia `SRV-MED-1` (DNS, Web, Correo, SSH). `-c 2` envía solo 2 paquetes para que no quede infinito. |
| `ping -c 2 172.16.1.131` | Confirma conectividad hacia `SRV-MED-2` (DHCP, FTP, App Web, SSH). |

---

## 3. Servicio SSH en el servidor

| Comando | ¿Por qué se ejecuta / qué demuestra? |
|---|---|
| `ssh admin@172.16.1.130` | Inicia una sesión remota cifrada (SSH v2) hacia `SRV-MED-1`. Al conectarte muestra el **banner de aviso de TECHIT S.A.** (requisito de seguridad de `FinalRedes`) y pide la clave `techit123`. |
| `hostname` *(dentro del servidor)* | Confirma que realmente estás ejecutando comandos dentro de `srv-med-1` y no en el cliente. |
| `exit` | Cierra la sesión SSH y te regresa al cliente `client-med`. |
| `ssh admin@172.16.1.131` *(opcional)* | Demuestra que `SRV-MED-2` también tiene SSH v2 activo con el mismo estándar de seguridad. |

---

## 4. Servicio DHCP en el servidor

| Comando | ¿Por qué se ejecuta / qué demuestra? |
|---|---|
| `dhclient -v -1 eth0` | Fuerza al cliente a pedir una IP dinámica al servidor DHCP en `SRV-MED-2` (`172.16.1.131`). `-v` muestra paso a paso el ciclo **DORA** (`DHCPDISCOVER`, `DHCPOFFER`, `DHCPREQUEST`, `DHCPACK`) y `-1` intenta una sola vez sin quedarse colgado. |
| `ip -4 addr show eth0` | Verifica que el cliente recibió la IP dinámica `172.16.1.139/27` (`dynamic`), dentro del pool oficial `172.16.1.139 – 172.16.1.158` definido en `FinalRedes`. |
| `cat /etc/resolv.conf` | Demuestra que el servidor DHCP también le entregó al cliente el dominio `techit.com.co` y el servidor DNS `172.16.1.130`. |
| *(En PowerShell)* `docker logs --tail 10 techit-dhcp` | Muestra desde el lado del servidor (`SRV-MED-2`) que `dhcpd` registró y aprobó la concesión (*lease*) para el cliente. |

---

## 5. Servicio DNS (Bind9: registros A, MX y CNAME `redes`)

| Comando | ¿Por qué se ejecuta / qué demuestra? |
|---|---|
| `nslookup www.techit.com.co 172.16.1.130` | Consulta el **registro A** del servidor web directamente a tu Bind9 (`172.16.1.130`) y confirma que resuelve a `172.16.1.130`. |
| `nslookup -type=MX techit.com.co 172.16.1.130` | Consulta el **registro MX** del dominio y confirma que el correo lo atiende `mail.techit.com.co` con prioridad `10`. |
| `nslookup redes.techit.com.co 172.16.1.130` | Consulta el **registro CNAME** con el alias `redes` (pedido explícitamente por el Reto 2) y demuestra que apunta a `www.techit.com.co.` (`172.16.1.130`). |
| `nslookup ventas.techit.com.co 172.16.1.130` | Valida el segundo alias CNAME (`ventas`) hacia `www.techit.com.co.`. |
| `nslookup ftp.techit.com.co 172.16.1.130` | Valida que `ftp.techit.com.co` resuelve a `172.16.1.131` (`SRV-MED-2`). |

---

## 6. Servicio Web y página de prueba

| Comando | ¿Por qué se ejecuta / qué demuestra? |
|---|---|
| `curl -s http://www.techit.com.co \| grep "<title>"` | Descarga la página principal usando el nombre DNS real (no la IP) y filtra el título para comprobar que Nginx entrega el **Portal Corporativo**. |
| `curl -s http://ventas.techit.com.co \| grep "<title>"` | Demuestra que Nginx usa **Virtual Hosts (Server Blocks)** para entregar el **Portal de Ventas** en la misma IP `172.16.1.130` diferenciando la cabecera `Host`. |
| `curl -s http://redes.techit.com.co \| grep "<title>"` | Confirma que el alias CNAME `redes` también responde con la página corporativa. |
| `curl -s http://app.techit.com.co \| grep "<title>"` | Confirma que la aplicación web en `SRV-MED-2` (`172.16.1.131`) responde correctamente por HTTP. |

---

## 7. Servicio FTP en el servidor

| Comando | ¿Por qué se ejecuta / qué demuestra? |
|---|---|
| `ftp ftp.techit.com.co` | Se conecta por nombre de dominio al servidor `vsftpd` en `SRV-MED-2` (`172.16.1.131:21`). Pide usuario (`ftpuser`) y clave (`techit123`), demostrando que el acceso anónimo está bloqueado. |
| `cd archivos` y `ls` *(dentro de `ftp>`)* | Entra a la carpeta de trabajo y lista los archivos remotos (valida el modo pasivo `PASV` en Docker). |
| `get bienvenida.txt` *(dentro de `ftp>`)* | **Descarga** un archivo desde el servidor FTP hacia el cliente. |
| `!echo "Prueba Reto 2" > subida.txt` *(dentro de `ftp>`)* | Crea un archivo local en el cliente sin salir de la sesión FTP (`!` ejecuta un comando local). |
| `put subida.txt` y `ls` *(dentro de `ftp>`)* | **Sube** el archivo al servidor y verifica con `ls` que quedó almacenado en `SRV-MED-2`. |
| `bye` | Cierra la conexión FTP limpiamente. |
| `cat bienvenida.txt` | Muestra en el cliente el contenido del archivo descargado, confirmando transferencia íntegra. |

---

## 8. Servicio de Correo (Postfix + Dovecot) y prueba funcional

| Comando | ¿Por qué se ejecuta / qué demuestra? |
|---|---|
| `printf "From: juan@techit.com.co\r\nTo: maria@techit.com.co\r\nSubject: Prueba Reto 2\r\n\r\nHola Maria, prueba de correo en TECHIT S.A.\r\n" > /tmp/correo.eml` | Construye un archivo de correo estándar (cabeceras `From`, `To`, `Subject` y cuerpo) para enviarlo por SMTP. |
| `curl --url "smtp://mail.techit.com.co:25" --mail-from "juan@techit.com.co" --mail-rcpt "maria@techit.com.co" --upload-file /tmp/correo.eml` | Conecta al servidor **Postfix (SMTP puerto 25)** en `SRV-MED-1` y entrega el correo desde `juan@techit.com.co` hacia el buzón de `maria@techit.com.co`. |
| `curl --url "imap://mail.techit.com.co:143/INBOX;UID=1" --user "maria:techit123"` | Conecta al servidor **Dovecot (IMAP puerto 143)** autenticándose como `maria` y lee el mensaje recibido en su bandeja de entrada (`Maildir`), comprobando el flujo completo de envío y recepción. |

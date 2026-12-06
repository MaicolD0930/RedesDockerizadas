# Guía Paso a Paso para Grabar el Video – Reto 2 (TECHIT S.A.)

> **Duración sugerida:** 6 a 10 minutos.  
> **Antes de grabar:** abre Docker Desktop, levanta el entorno completo y ten abiertas las pestañas del navegador listas.

---

## Preparación previa (antes de darle a "Grabar")

Abre una terminal PowerShell en `c:\Users\maico\OneDrive\Documentos\Proyectos\Cursor\U\Redes\techit-docker` y ejecuta:

```powershell
docker compose --profile visual up -d
```

Ten a la mano estas URLs en tu navegador de Windows:
- **Portal corporativo (`www`):** `http://localhost:8080`
- **Aplicación web (`app`):** `http://localhost:8081`
- **Webmail Roundcube:** `http://localhost:8082`
- **Escritorio Linux (Webtop):** `http://localhost:3000`
- **Portainer (gestión Docker):** `http://localhost:9000`

### Tabla rápida de credenciales (tenla visible en una nota)
| Servicio | Usuario | Contraseña |
|---|---|---|
| SSH (`172.16.1.130` y `172.16.1.131`) | `admin` | `techit123` |
| FTP (`ftp.techit.com.co`) | `ftpuser` | `techit123` |
| Correo / Roundcube | `juan` y `maria` | `techit123` |

---

## Guion paso a paso del video

### Paso 1: Introducción y arquitectura (1 min)
1. Muestra en PowerShell los contenedores corriendo y la red:
   ```powershell
   docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
   docker network inspect techit-net --format "{{range .IPAM.Config}}Subred: {{.Subnet}} | Gateway: {{.Gateway}}{{end}}"
   ```
2. *(Opcional)* Muestra rápidamente **Portainer** (`http://localhost:9000`) para ver los contenedores de forma gráfica.
3. **Qué explicar:** *"Implementamos el Reto 2 con contenedores Docker usando exactamente la subred de la VLAN 30 Sistemas del taller final de TECHIT S.A.: `172.16.1.128/27`, gateway `.129`. `SRV-MED-1` tiene la IP `.130` (SSH, DNS, Web y Correo), `SRV-MED-2` tiene la `.131` (SSH, DHCP, FTP y App Web) y los clientes están en `.132` (CLI) y `.133` (escritorio Linux). Dejamos `.139 – .158` libre para el pool DHCP."*

---

### Paso 2: Entrar al cliente y probar SSH (1 min)
1. Entra a la consola del cliente Ubuntu:
   ```powershell
   docker exec -it techit-client bash
   ```
2. Verifica su IP y conéctate por SSH a `SRV-MED-1` (`172.16.1.130`):
   ```bash
   ip -4 addr show eth0
   ssh admin@172.16.1.130
   ```
   *(Escribe `yes` si pregunta por la llave y luego la clave `techit123`)*.
3. Muestra el **banner de aviso de TECHIT S.A.**, ejecuta `hostname` y sal con `exit`.
4. **Qué explicar:** *"Activamos SSH v2 en ambos servidores con `PermitRootLogin no` y el banner corporativo de aviso propuesto en nuestro informe de seguridad."*

---

### Paso 3: Probar DNS (Bind9: A, MX y CNAME `redes`) (1 min)
Dentro de `techit-client`, ejecuta:
```bash
nslookup www.techit.com.co 172.16.1.130
nslookup -type=MX techit.com.co 172.16.1.130
nslookup redes.techit.com.co 172.16.1.130
nslookup ventas.techit.com.co 172.16.1.130
nslookup ftp.techit.com.co 172.16.1.130
```
- **Qué explicar:** *"Nuestro servidor Bind9 en `172.16.1.130` es autoritativo para `techit.com.co`. Aquí vemos el registro A de `www`, el MX apuntando a `mail.techit.com.co`, y los alias CNAME `redes` (pedido por el reto) y `ventas` apuntando a `www`."*

---

### Paso 4: Probar Servicio Web (Consola + Escritorio Linux) (1.5 min)
1. Desde `techit-client`:
   ```bash
   curl -s http://www.techit.com.co | grep title
   curl -s http://ventas.techit.com.co | grep title
   curl -s http://redes.techit.com.co | grep title
   curl -s http://app.techit.com.co | grep title
   ```
2. Abre **Webtop** (`http://localhost:3000`) en tu navegador de Windows → abre el navegador dentro del escritorio Linux y entra a:
   - `http://www.techit.com.co`
   - `http://ventas.techit.com.co`
   - `http://redes.techit.com.co`
   - `http://app.techit.com.co`
3. **Qué explicar:** *"Nginx en `SRV-MED-1` usa Virtual Hosts (Server Blocks) para diferenciar `www`/`redes` de `ventas` con la misma IP `.130`. Y `app.techit.com.co` corre desde `SRV-MED-2` (`.131`). Todo resuelve usando nuestro propio DNS."*

---

### Paso 5: Probar FTP (Subida y descarga autenticada) (1 min)
Dentro de `techit-client`, ejecuta:
```bash
ftp ftp.techit.com.co
```
- Usuario: `ftpuser` · Contraseña: `techit123`
- Dentro de `ftp>`:
  ```text
  cd archivos
  ls
  get bienvenida.txt
  !echo "Hola desde el video de TECHIT" > video.txt
  put video.txt
  ls
  bye
  ```
- Verifica el archivo descargado: `cat bienvenida.txt`
- **Qué explicar:** *"El servidor `vsftpd` en `SRV-MED-2` solo permite usuarios autenticados (sin acceso anónimo) y está configurado en modo pasivo para operar limpiamente en Docker."*

---

### Paso 6: Probar DHCP (Asignación dinámica del pool `.139 – .158`) (1 min)
1. Dentro de `techit-client`, solicita una IP al servidor DHCP:
   ```bash
   dhclient -v -1 eth0
   ip -4 addr show eth0
   ```
2. En otra ventana de PowerShell (o saliendo del cliente con `exit`), muestra los logs del servidor DHCP:
   ```powershell
   docker logs --tail 10 techit-dhcp
   ```
3. **Qué explicar:** *"Se observa el intercambio completo DORA (`DHCPDISCOVER`, `DHCPOFFER`, `DHCPREQUEST`, `DHCPACK`). El servidor ISC DHCP en `SRV-MED-2` le asignó al cliente la IP dinámica `172.16.1.139/27` dentro del pool configurado (`172.16.1.139 – .158`), junto con el gateway `.129` y el DNS `.130`."*

---

### Paso 7: Probar Correo (Postfix + Dovecot + Roundcube) (1.5 min)
1. Abre **Roundcube** en tu navegador (`http://localhost:8082`).
2. Inicia sesión como **`juan`** (clave `techit123`).
3. Haz clic en **Redactar**:
   - Para: `maria@techit.com.co`
   - Asunto: `Prueba de correo TECHIT S.A.`
   - Mensaje: `Hola María, verificando Postfix y Dovecot en el Reto 2.`
   - Haz clic en **Enviar** y cierra sesión.
4. Inicia sesión como **`maria`** (clave `techit123`) y abre el correo recibido en su Bandeja de Entrada.
5. **Qué explicar:** *"El correo usa Postfix para el envío (SMTP puerto 25) y Dovecot para la lectura de buzones Maildir (IMAP puerto 143) bajo el dominio `@techit.com.co`, y Roundcube actúa como cliente webmail para validar el funcionamiento de extremo a extremo."*

---

### Paso 8: Cierre (30 seg)
- Muestra que toda la solución queda documentada en el repositorio Git y puede levantarse en cualquier equipo con `docker compose --profile visual up -d`.

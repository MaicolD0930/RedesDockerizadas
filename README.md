# TECHIT S.A. – Laboratorio de Servicios de Red con Docker (Reto 2)

Laboratorio universitario de **Redes de Comunicaciones** que implementa los servicios de red del caso **TECHIT S.A.** (`techit.com.co`) usando contenedores Docker sobre la subred de la VLAN 30 Sistemas (`172.16.1.128/27`, gateway `172.16.1.129`).

## Arquitectura y Servicios

| Equipo / Contenedor | IP | Servicios |
|---|---|---|
| `srv-med-1` | `172.16.1.130` | SSH v2 (con banner), DNS primario (Bind9), Web (`www`, `ventas`, `redes`), Correo (Postfix + Dovecot) |
| `srv-med-2` | `172.16.1.131` | SSH v2 (con banner), DHCP central (`.139–.158`), FTP (`vsftpd`), Aplicación web (`app`) |
| `techit-client` | `172.16.1.132` | Cliente Linux Ubuntu 24.04 CLI (`ping`, `curl`, `nslookup`, `ssh`, `ftp`, `dhclient`) |
| `techit-webtop` | `172.16.1.133` | Escritorio Linux gráfico en navegador (`http://localhost:3000`, perfil `visual`) |
| `techit-roundcube` | `172.16.1.134` | Cliente Webmail para `@techit.com.co` (`http://localhost:8082`, perfil `visual`) |
| `techit-portainer` | `172.16.1.135` | Panel visual de Docker (`http://localhost:9000`, perfil `visual`) |

## Uso rápido

```powershell
# Levantar solo los servicios base (Fases 1 a 5 + app)
docker compose up -d --build

# Levantar todo incluyendo la capa visual (Webtop, Roundcube, Portainer)
docker compose --profile visual up -d

# Ejecutar script de verificación integral
powershell -ExecutionPolicy Bypass -File .\tests\probar_todo.ps1
```

## Credenciales de laboratorio

- **SSH (`172.16.1.130` / `172.16.1.131`):** `admin` / `techit123`
- **FTP (`ftp.techit.com.co`):** `ftpuser` / `techit123`
- **Correo (`@techit.com.co` / Roundcube):** `juan` y `maria` / `techit123`

## Guía para el video

Consulta [docs/GUIA_VIDEO.md](docs/GUIA_VIDEO.md) para el guion paso a paso de la sustentación en video.

## Estado del proyecto

- [x] Fase 0: Preparación del entorno y repositorio
- [x] Fase 1: Red `techit-net` + servidor web + cliente
- [x] Fase 2: DNS (Bind9)
- [x] Fase 3: SSH y FTP
- [x] Fase 4: DHCP
- [x] Fase 5: Correo (Postfix + Dovecot)
- [x] Fase 6: Capa visual (`app`, Portainer, Webtop, Roundcube)
- [x] Fase 7: Cierre, documentación, script de pruebas y guía de video

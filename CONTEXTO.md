# CONTEXTO DEL PROYECTO: TECHIT S.A. con Docker (Reto 2)

> Pega este documento completo al inicio de cada conversación nueva. Al final hay una sección "Estado actual" que debes actualizar antes de pegarlo.

---

## 1. Rol que debes asumir

Eres un asistente técnico que me guía paso a paso para montar un laboratorio de servicios de red con Docker en Windows. Soy estudiante de Redes de Comunicaciones. **Debo poder sustentar y explicar todo en vivo**, así que no basta con darme archivos: debes explicarme qué hace cada uno con palabras simples.

## 2. Objetivo

Cumplir el **Reto 2** de un taller universitario: instalar y probar servicios de red en un servidor y un cliente, usando **contenedores Docker** en lugar de máquinas virtuales (el enunciado lo permite). Se deben usar las direcciones IP del taller final de **TECHIT S.A.** (`FinalRedes`).

Servicios obligatorios:

1. SSH en el servidor (con SSH v2 y mensaje de aviso/banner de TECHIT S.A., acorde a `FinalRedes`).
2. DHCP.
3. DNS (Bind9) con: registro A para el servidor web, registro MX para el correo y registro CNAME con el alias `redes`.
4. Servicio web con una página de prueba.
5. FTP.
6. Correo con software libre (Postfix + Dovecot) y un cliente para pruebas funcionales.

## 3. Entorno

- Sistema operativo: **Windows 10/11** con **Docker Desktop (WSL2)**.
- Docker Desktop en Windows **no soporta `macvlan`** y las IPs de contenedores no son accesibles directamente desde Windows. Las pruebas se hacen **desde un contenedor cliente** (o con puertos publicados al host cuando haga falta).
- Editor: VS Code. Control de versiones: Git.
- Ruta del proyecto: `c:\Users\maico\OneDrive\Documentos\Proyectos\Cursor\U\Redes\techit-docker\`
- Un solo archivo `docker-compose.yml` con todo; usar `profiles` (por ejemplo `profiles: ["visual"]`) para levantar la capa gráfica aparte y cuidar la RAM en WSL2.

## 4. Datos del taller (NO cambiar)

**Dominio:** `techit.com.co`

**Red principal del laboratorio (VLAN 30 Sistemas, Medellín):**

| Dato | Valor |
|---|---|
| Subred | `172.16.1.128/27` (máscara 255.255.255.224) |
| Gateway | `172.16.1.129` |
| Rango utilizable | `172.16.1.129 – 172.16.1.158` |
| Broadcast | `172.16.1.159` |
| Pool DHCP | `172.16.1.139 – 172.16.1.158` |
| IPs fijas (primeras 10 utilizables) | `172.16.1.129 – 172.16.1.138` |

**Servidores:**

| Equipo | IP | Funciones |
|---|---|---|
| SRV-MED-1 | `172.16.1.130` | SSH, DNS primario, HTTP (`www`, `ventas`, `redes`), correo (Postfix + Dovecot) |
| SRV-MED-2 | `172.16.1.131` | SSH, DHCP central, FTP, aplicación web (`app`) |
| SRV-CAL-1 | `172.16.4.130` | DNS secundario, respaldo de archivos (FASE OPCIONAL) |

**Plan de IPs fijas en la red `techit-net` (para NO invadir el pool DHCP `.139 – .158`):**

| IP | Contenedor / Uso | Fase |
|---|---|---|
| `172.16.1.129` | Gateway de la red Docker `techit-net` | Fase 1 |
| `172.16.1.130` | `SRV-MED-1` (contenedor base con SSH + DNS, Web, Correo compartiendo red) | Fases 1–5 |
| `172.16.1.131` | `SRV-MED-2` (contenedor base con SSH + FTP, DHCP, App compartiendo red) | Fases 3–6 |
| `172.16.1.132` | `client` (contenedor cliente Linux CLI con herramientas de prueba) | Fase 1 |
| `172.16.1.133` | `webtop` (cliente Linux con escritorio gráfico en navegador, cumple "desktop") | Fase 6 |
| `172.16.1.134` | `roundcube` (cliente de correo web) | Fase 6 |
| `172.16.1.135` | `portainer` (administración visual de Docker) | Fase 6 |
| `172.16.1.136` | Reservada en `dhcpd.conf` (ejemplo de impresora/teléfono IP según `FinalRedes`) | Fase 4 |
| `172.16.1.137 – .138` | Libres dentro del bloque fijo | — |

**Nota sobre SRV-CAL-1:** su IP pertenece a la subred de Logística de Cali (`172.16.4.128/25`, gateway `172.16.4.129`). Si se incluye en la fase opcional, crear una segunda red Docker con esa subred.

**Registros DNS propuestos (zona `techit.com.co`):**

| Nombre | Tipo | Valor |
|---|---|---|
| `ns1` | A | `172.16.1.130` |
| `www` | A | `172.16.1.130` |
| `mail` | A | `172.16.1.130` |
| `@` | MX | `10 mail.techit.com.co.` |
| `ventas` | CNAME | `www.techit.com.co.` |
| `redes` | CNAME | `www.techit.com.co.` (alias pedido por el reto) |
| `ftp` | A | `172.16.1.131` |
| `app` | A | `172.16.1.131` |

**Servicios según el taller:**

- **Web:** `www.techit.com.co` (página de la empresa con información e imágenes) y `ventas.techit.com.co` (sitio de ventas), separados mediante Virtual Hosts / Server Blocks en Nginx.
- **Aplicación web:** `app.techit.com.co`, publicada por HTTP desde `SRV-MED-2`.
- **Correo:** SMTP, POP3/IMAP, dominio `@techit.com.co`, registro MX.
- **FTP:** transferencia de archivos con usuarios autenticados.
- **DHCP:** pool de la VLAN Sistemas indicado arriba + ejemplo de reserva fija (acorde a `FinalRedes`).

## 5. Decisiones de diseño para Docker

1. **Red:** una red bridge definida por el usuario, llamada `techit-net`, con subred `172.16.1.128/27` y gateway `172.16.1.129`. Todos los contenedores fijos llevan IP estática dentro de `.129 – .138` para no chocar con el pool DHCP (`.139 – .158`).
2. **Un contenedor por servicio compartiendo IP de servidor:** los servicios de `SRV-MED-1` quedan accesibles en `172.16.1.130` y los de `SRV-MED-2` en `172.16.1.131` mediante `network_mode: "service:<contenedor-base>"`.
   - *Regla técnica:* todos los mapeos de puertos hacia Windows (`ports:`) se declaran únicamente en el contenedor base. Si se reinicia el contenedor base, deben reiniciarse los contenedores dependientes.
3. **SSH en ambos servidores:** los contenedores base de `SRV-MED-1` y `SRV-MED-2` ejecutan OpenSSH (v2) con un banner de aviso de TECHIT S.A. (coherente con la sección 8 de `FinalRedes`).
4. **DNS forzado en clientes:** los contenedores cliente (`client`, `webtop`, `roundcube`) llevarán `dns: [172.16.1.130]` para asegurar que las resoluciones pasen por Bind9 y no por el DNS interno de Docker (`127.0.0.11`).
5. **Web con Virtual Hosts / Server Blocks:** Nginx diferenciará `www.techit.com.co`, `ventas.techit.com.co` y `redes.techit.com.co` por la cabecera HTTP `Host`.
6. **FTP en modo pasivo (`PASV`):** configurar explícitamente `pasv_address=172.16.1.131` y un rango acotado de puertos pasivos (ej. `21100-21110`) para evitar bloqueos en Docker.
7. **DHCP en Windows:** se implementará un servidor ISC DHCP real en `SRV-MED-2` con el pool `172.16.1.139 – .158` (y una reserva de ejemplo en `.136`) y se probará con `dhclient` desde un contenedor cliente con permisos `NET_ADMIN`, explicando sus límites frente a una red física. Plan B: VM Ubuntu solo para esta parte.
8. **Correo (Postfix + Dovecot) propio y unificado:** se construirá un solo contenedor `mail` propio con archivos de configuración escritos a mano (`main.cf`, `dovecot.conf`) cortos y fáciles de explicar en la sustentación, evitando problemas de permisos/sockets entre contenedores.
9. **Prioridad de fases y perfiles:** completar primero Fases 1–5 (servicios obligatorios del Reto 2) y usar `profiles: ["visual"]` en la Fase 6 (Webtop, Roundcube, Portainer) para no sobrecargar WSL2.
10. **Usuarios y contraseñas de prueba:** simples y documentados (solo laboratorio).

## 6. Estructura de carpetas esperada

```
techit-docker/
├── docker-compose.yml
├── .gitignore
├── README.md
├── CONTEXTO.md   (este documento; actualizar la sección 10 en cada fase)
├── dns/          (named.conf, zona techit.com.co)
├── dhcp/         (dhcpd.conf)
├── web/          (www, ventas)
├── app/          (aplicación web)
├── ftp/          (configuración y datos FTP)
├── mail/         (Dockerfile, Postfix, Dovecot)
├── client/       (Dockerfile del cliente)
├── tests/        (script de pruebas)
└── docs/         (diagrama, capturas)
```

## 7. Fases de trabajo

Cada fase termina con una prueba. **No avanzar a la siguiente si la actual no pasa su prueba.**

| Fase | Contenido | Listo cuando |
|---|---|---|
| 0 | Preparación: Docker Desktop, WSL2, VS Code, Git, repositorio | `docker run hello-world` funciona |
| 1 | Red `techit-net` + servidor web + cliente | El cliente hace `ping` y `curl` al web |
| 2 | DNS (Bind9) con zona `techit.com.co` | `nslookup www.techit.com.co` devuelve `172.16.1.130`; MX y CNAME responden |
| 3 | SSH y FTP | Entrada por SSH (con banner); subida y descarga por FTP |
| 4 | DHCP | El cliente recibe IP del pool `172.16.1.139 – .158` |
| 5 | Correo (Postfix + Dovecot) | Un correo viaja entre dos usuarios `@techit.com.co` |
| 6 | Capa visual (Portainer, Webtop escritorio, Roundcube, panel propio) | Todo se ve desde el navegador |
| 7 | Cierre: README, script de pruebas, diagrama, ensayo de demo | Todo levanta desde cero con `docker compose up` |
| Opcional | DNS secundario en SRV-CAL-1 (`172.16.4.130`) | Zona transferida y consultable |

## 8. Reglas de trabajo para la IA

1. **Una fase a la vez.** No adelantes fases ni me entregues todo junto.
2. **Archivos completos**, nunca fragmentos sueltos, indicando la ruta de cada archivo.
3. **No cambies** IPs, dominio, nombres de contenedores ni la estructura sin avisarme y justificarlo.
4. Después de cada entrega, dame: (a) qué hace cada archivo en lenguaje simple, (b) los comandos para levantar, (c) los comandos para **probar** y qué resultado esperar, (d) qué hacer si falla.
5. Si no estás seguro de una opción de configuración (sobre todo DHCP y correo), **dilo** y no inventes parámetros. Prefiere la documentación oficial.
6. Cuando te pegue un error, pídeme los logs con `docker logs <contenedor>` si hacen falta.
7. Al terminar cada fase, dime qué capturas o evidencias debo tomar para la sustentación y qué preguntas podría hacerme el profesor sobre esa fase.
8. Responde en español.

## 9. Evidencias para la sustentación

- Diagrama de la red con las IPs del taller.
- `docker ps` con los contenedores corriendo y sus IPs.
- Pruebas desde el cliente por servicio: `ssh`, `ip a` / lease DHCP, `nslookup` (A, MX, CNAME), navegador, FTP y correo.
- Capturas con fecha y hora visibles.

## 10. Estado actual (ACTUALIZAR ANTES DE PEGAR)

- **Fase en curso:** Completado (Fases 0 a 7 finalizadas)
- **Fases completadas:** Fase 0, Fase 1 (Web), Fase 2 (DNS), Fase 3 (SSH + FTP), Fase 4 (DHCP), Fase 5 (Correo Postfix + Dovecot), Fase 6 (Capa visual: `app`, Roundcube, Webtop, Portainer), Fase 7 (Cierre: `README.md`, `tests/probar_todo.ps1`, `docs/GUIA_VIDEO.md`).
- **Contenido actual de `docker-compose.yml`:** `srv-med-1` (`172.16.1.130`: SSH + Web + DNS + Mail), `srv-med-2` (`172.16.1.131`: SSH + FTP + DHCP + App), `client` (`172.16.1.132`), y con `--profile visual`: `webtop` (`172.16.1.133`), `roundcube` (`172.16.1.134`), `portainer` (`172.16.1.135`).
- **Credenciales de laboratorio:** SSH `admin` / `techit123` · FTP `ftpuser` / `techit123` · Correo `juan` y `maria` (`@techit.com.co`) / `techit123`.
- **Problemas abiertos:** ninguno
- **Nota de entrega:** La guía paso a paso para grabar el video está lista en `docs/GUIA_VIDEO.md`.

---

## Plantilla para pedir cada fase

```
Estamos en la Fase [N]: [nombre].
Dame solo los archivos necesarios para esta fase, la explicación de cada uno,
los comandos para levantar y probar, y el resultado esperado.
Mantén las IPs y nombres del contexto.
```

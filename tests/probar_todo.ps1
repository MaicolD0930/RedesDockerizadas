# Script de verificacion integral - Laboratorio TECHIT S.A. (Reto 2)
# Ejecutar desde: c:\Users\maico\OneDrive\Documentos\Proyectos\Cursor\U\Redes\techit-docker

$ErrorActionPreference = "Continue"

function Show-Step($title) {
    Write-Host "`n====================================================" -ForegroundColor Cyan
    Write-Host "  $title" -ForegroundColor Cyan
    Write-Host "====================================================" -ForegroundColor Cyan
}

Show-Step "1. CONTENEDORES ACTIVOS"
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

Show-Step "2. RED Y PING (Cliente 172.16.1.132 -> SRV-MED-1 y SRV-MED-2)"
docker exec techit-client ip -4 addr show eth0
docker exec techit-client ping -c 2 172.16.1.130
docker exec techit-client ping -c 2 172.16.1.131

Show-Step "3. DNS (Bind9 en 172.16.1.130: A, MX, CNAME redes)"
docker exec techit-client nslookup www.techit.com.co 172.16.1.130
docker exec techit-client nslookup -type=MX techit.com.co 172.16.1.130
docker exec techit-client nslookup redes.techit.com.co 172.16.1.130
docker exec techit-client nslookup ftp.techit.com.co 172.16.1.130

Show-Step "4. SERVICIOS WEB (www, ventas, redes en .130 y app en .131)"
docker exec techit-client curl -s http://www.techit.com.co | Select-String "<title>"
docker exec techit-client curl -s http://ventas.techit.com.co | Select-String "<title>"
docker exec techit-client curl -s http://redes.techit.com.co | Select-String "<title>"
docker exec techit-client curl -s http://app.techit.com.co | Select-String "<title>"

Show-Step "5. SSH (Puerto 22 en SRV-MED-1 y SRV-MED-2)"
docker exec techit-client sh -c "echo '' | nc -w 2 172.16.1.130 22; echo '' | nc -w 2 172.16.1.131 22"

Show-Step "6. FTP (Descarga y subida en ftp.techit.com.co)"
docker exec techit-client curl -s -u ftpuser:techit123 ftp://ftp.techit.com.co/archivos/bienvenida.txt
docker exec techit-client sh -c "echo 'Prueba script OK' > /tmp/test_ftp.txt && curl -s -T /tmp/test_ftp.txt -u ftpuser:techit123 ftp://ftp.techit.com.co/archivos/test_ftp.txt && curl -s -u ftpuser:techit123 ftp://ftp.techit.com.co/archivos/"

Show-Step "7. DHCP (Solicitud DORA desde cliente hacia SRV-MED-2)"
docker exec techit-client dhclient -v -1 eth0
docker exec techit-client ip -4 addr show eth0 | Select-String "dynamic"

Show-Step "8. CORREO (SMTP envio juan -> maria y lectura IMAP)"
docker exec techit-client sh -c "printf 'From: juan@techit.com.co\r\nTo: maria@techit.com.co\r\nSubject: Verificacion Automatica TECHIT\r\n\r\nCorreo enviado correctamente desde el script de pruebas.\r\n' > /tmp/auto.eml && curl -s --url 'smtp://mail.techit.com.co:25' --mail-from 'juan@techit.com.co' --mail-rcpt 'maria@techit.com.co' --upload-file /tmp/auto.eml && echo 'SMTP_OK'"
Start-Sleep -Seconds 2
docker exec techit-client curl -s --url "imap://mail.techit.com.co:143/INBOX;UID=1" --user "maria:techit123" | Select-String "Subject:|From:|To:"

Write-Host "`nPruebas completadas." -ForegroundColor Green

---
name: n8n-instalar
description: Instala y verifica n8n local en Ubuntu 24.04 con WSL2. Resuelve problemas de systemd, Docker, puertos y healthz.
---

# Instalar n8n

1. Desde PowerShell como administrador, ejecuta `wsl --install -d Ubuntu-24.04`. Comprueba con `wsl -l -v` que la distribución usa WSL 2.
2. En Ubuntu, comprueba que `/etc/wsl.conf` contiene:

   ```ini
   [boot]
   systemd=true
   ```

   Si agregas la opción, conserva el resto del archivo. Ejecuta `wsl --shutdown` en PowerShell y vuelve a abrir Ubuntu. Comprueba con `ps -p 1 -o comm=` que PID 1 es `systemd`.
3. Desde el repo en Ubuntu, ejecuta `./scripts/setup.sh`. Usa Docker Engine dentro de Ubuntu. Si falta, el script lo instala y, si hace falta, añade tu usuario al grupo `docker`. Conserva un `.env` existente.
4. Comprueba `docker compose ps` y `curl -fsS http://localhost:5678/healthz`. Abre la URL que imprimió el script desde Windows y crea tu cuenta.

## Problemas comunes

- **Permisos de Docker.** Si ya te añadieron al grupo, ejecuta `newgrp docker` o abre una sesión nueva de Ubuntu. El script puede usar `sudo docker` mientras tanto.
- **Docker detenido.** Revisa `sudo systemctl status docker`. Con systemd activo, puedes iniciarlo con `sudo systemctl start docker`.
- **Puerto ocupado.** Prueba `N8N_PORT=15678 POSTGRES_PORT=15432 ./scripts/setup.sh`. Cambia también la URL de n8n, el endpoint MCP y el puerto de DBeaver. Los puertos internos siguen siendo `5678` y `5432`.
- **Sin respuesta en healthz.** Usa el puerto publicado y revisa `docker compose logs n8n postgres`. Si Docker necesita permisos, ejecuta el comando con `sudo`.
- **Falta la tabla de práctica.** Postgres ejecuta los scripts de `db/init/` solo al crear el volumen de datos. Revisa los logs de la primera inicialización. Conserva los volúmenes que tengan datos.

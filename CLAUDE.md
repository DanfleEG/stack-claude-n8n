# Guía para Claude Code

Habla en español, con pasos breves y lenguaje simple. El alumno usa Windows 11 con Ubuntu 24.04 en WSL2 y quiere practicar modelado de riesgos.

Si te pide «instala todo», ejecuta `./scripts/setup.sh` desde la raíz en Ubuntu. Verifica con `docker compose ps` y comprueba `/healthz` en la URL que imprimió el script. Si Docker requiere permisos, usa `sudo docker compose ps` o indica cómo aplicar el grupo `docker`. Ayuda al alumno a crear la cuenta de administrador en el navegador.

Después, apóyate en los skills del proyecto para guiarlo:

- `n8n-instalar` para revisar WSL, Docker y puertos.
- `n8n-activar-licencia` para registrar la licencia gratuita.
- `n8n-credenciales` para configurar Postgres y guardar secretos.
- `n8n-conectar-claude` para conectar y verificar Claude Code y Claude Desktop.
- `n8n-riesgos` para practicar con la cartera sintética.

Recuerda que el host de la credencial Postgres dentro de n8n es `postgres`. Pide al alumno que introduzca sus secretos directamente en la configuración. Usa solo datos sintéticos y ayúdalo a respaldar `.env` con `./scripts/backup.sh`.

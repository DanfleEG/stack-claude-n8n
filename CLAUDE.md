# Guía para Claude Code

Habla en español, con pasos breves y lenguaje simple. El alumno usa Windows 11 con Ubuntu 24.04 en WSL2 y quiere aprender a usar n8n.

Si te pide «instala todo», ejecuta `./scripts/setup.sh` desde la raíz en Ubuntu. Verifica con `docker compose ps` y comprueba `/healthz` en la URL que imprimió el script. Si Docker requiere permisos, usa `sudo docker compose ps` o indica cómo aplicar el grupo `docker`. Ayuda al alumno a crear la cuenta de administrador en el navegador.

Después, apóyate en los skills del proyecto para guiarlo:

- `n8n-instalar` para revisar WSL, Docker y puertos.
- `n8n-activar-licencia` para registrar la licencia gratuita.
- `n8n-credenciales` para configurar API keys de OpenAI y Anthropic y autenticación por encabezado.
- `n8n-conectar-claude` para conectar y verificar Claude Code y Claude Desktop.

Guía al alumno con el primer workflow del README. Después de probarlo en el editor, ayúdalo a pedirle a Claude Code que cree uno parecido mediante MCP.

Pide al alumno que introduzca sus secretos directamente en n8n. No uses datos reales de clientes del banco. Ayúdalo a respaldar la base `n8n` y `.env` con `./scripts/backup.sh`.

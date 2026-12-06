# Ficha del curso exprés de n8n

Todo en español, tono directo, breve. No usar guiones largos como pausa dentro de las oraciones.
El alumno usa Windows, trabaja en banca y quiere aprender a usar n8n.
Objetivo: en una sesión de ~60-90 min queda con n8n profesional en su PC y conectado a Claude Code y Claude Desktop.

## Decisiones (no cambiar)
- Windows 11 + WSL2 + Ubuntu 24.04 (`wsl --install -d Ubuntu-24.04`, en PowerShell como admin). systemd activo (por defecto en Ubuntu 24.04 de WSL; verificar /etc/wsl.conf `[boot] systemd=true`).
- Docker Engine dentro de Ubuntu (no Docker Desktop): `curl -fsSL https://get.docker.com | sh`, `usermod -aG docker $USER`.
- Claude Code dentro de Ubuntu: `curl -fsSL https://claude.ai/install.sh | bash`.
- Stack con docker compose: `postgres:16` + `docker.n8n.io/n8nio/n8n:stable`.
  - n8n usa Postgres como base propia (DB_TYPE=postgresdb, base `n8n`).
  - n8n escucha en `127.0.0.1:5678`. WSL2 reenvía localhost a Windows. Postgres es interno y no publica puertos al host.
  - Secretos en `.env` generado por el script (N8N_ENCRYPTION_KEY, contraseñas aleatorias con openssl). `.env.example` en el repo, `.env` en .gitignore.
  - Variables útiles: GENERIC_TIMEZONE=America/Lima, TZ=America/Lima, N8N_RUNNERS_ENABLED=true, N8N_SECURE_COOKIE=false (es localhost http), N8N_DIAGNOSTICS_ENABLED=false.
- Clave permanente gratuita: en n8n, Settings > Usage and plan > "Unlock selected paid features for free" (registro con email) → llega una license key por correo → "Enter activation key". Es gratis y permanente; desbloquea folders, debug in editor, historial de workflows (24h) y búsqueda de ejecuciones con custom data.
- Conectar Claude Code (en WSL) con n8n: n8n tiene servidor MCP a nivel de instancia: Settings > Instance-level MCP (MCP access) > activar > copiar token. Endpoint `http://localhost:5678/mcp-server/http`.
  `claude mcp add --transport http n8n http://localhost:5678/mcp-server/http --header "Authorization: Bearer <TOKEN>" -s user`. Verificar con `claude mcp list`. Los workflows que se quieran ejecutar desde Claude deben tener activado "Available in MCP" en sus settings.
- Conectar Claude Desktop (Windows): requiere Node.js LTS en Windows. Claude Desktop > Settings > Developer > Edit Config (`%APPDATA%\Claude\claude_desktop_config.json`):
  `{"mcpServers":{"n8n":{"command":"npx","args":["-y","supergateway","--streamableHttp","http://localhost:5678/mcp-server/http","--header","authorization:Bearer <TOKEN>"]}}}` y reiniciar Claude Desktop por completo (también desde la bandeja).
- Skills oficiales de n8n para Claude Code: repo `https://github.com/n8n-io/skills` (carpeta `skills/*`). Instalar clonando y copiando cada carpeta a `~/.claude/skills/` (no depende de Node).
- Advertencias de banca: no usar datos reales de clientes en el laptop ni mandarlos a LLMs externos; el laptop corporativo puede bloquear WSL/virtualización: probar en PC personal o pedir a TI. Respaldar `.env` (sin N8N_ENCRYPTION_KEY se pierden las credenciales guardadas).
- Repo URL todavía no existe: usar el marcador `<URL-DEL-REPO>`.

## Estructura del repo (en /home/danflea/cursos/n8n-course)
- README.md: qué es y 5 pasos.
- CLAUDE.md: instrucciones para el Claude Code del alumno: si el usuario pide "instala todo", correr `scripts/setup.sh`, verificar, y luego guiarlo con los skills del proyecto. Explicar en lenguaje simple.
- docker-compose.yml, .env.example, .gitignore
- scripts/setup.sh: idempotente. Verifica que está en WSL/Ubuntu, instala Docker si falta, genera .env si no existe, `docker compose up -d`, espera a que n8n responda en `http://localhost:5678/healthz`, imprime próximos pasos. Si el usuario no está en el grupo docker todavía, usar `sudo docker` o pedir `newgrp docker`.
- scripts/instalar-skills-n8n.sh: instala los skills oficiales n8n-io/skills en ~/.claude/skills.
- scripts/backup.sh: pg_dump de la base `n8n` y copia de `.env` a ./backups (en .gitignore).
- .claude/skills/ (skills de proyecto, formato SKILL.md con frontmatter name/description):
  - `n8n-instalar`: instalar y levantar el stack, verificar, solucionar problemas (WSL, systemd, docker group, puerto ocupado, healthz).
  - `n8n-activar-licencia`: guía paso a paso de la clave permanente.
  - `n8n-credenciales`: cómo guardar API keys de OpenAI y Anthropic y configurar Header Auth, buenas prácticas (nunca claves en nodos Code ni en expresiones, una credencial por entorno, backup de la encryption key).
  - `n8n-conectar-claude`: activar MCP de instancia, token, comandos de Claude Code y config de Claude Desktop, verificación y errores comunes.

## Primer workflow

Crea un flujo con **Manual Trigger**, **HTTP Request** (GET a `https://api.github.com/repos/n8n-io/n8n` sin clave) y **Edit Fields (Set)**. Conserva `full_name`, `html_url` y `stargazers_count`. Ejecuta el flujo en el editor y revisa la salida. Luego pide a Claude Code que cree un flujo parecido mediante MCP.

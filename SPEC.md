# Ficha: curso n8n express (para un amigo con Windows que trabaja en riesgos bancarios)

Todo en español, tono directo, breve. No usar guiones largos como pausa dentro de las oraciones.
Alumno: usa Windows, trabaja en banca (riesgos), tiene "carta libre para probar workflows para modelar".
Objetivo: en una sesión de ~60-90 min queda con n8n profesional en su PC y conectado a Claude Code y Claude Desktop.

## Decisiones (no cambiar)
- Windows 11 + WSL2 + Ubuntu 24.04 (`wsl --install -d Ubuntu-24.04`, en PowerShell como admin). systemd activo (por defecto en Ubuntu 24.04 de WSL; verificar /etc/wsl.conf `[boot] systemd=true`).
- Docker Engine dentro de Ubuntu (no Docker Desktop): `curl -fsSL https://get.docker.com | sh`, `usermod -aG docker $USER`.
- Claude Code dentro de Ubuntu: `curl -fsSL https://claude.ai/install.sh | bash`.
- Stack con docker compose: `postgres:16` + `docker.n8n.io/n8nio/n8n:stable`.
  - n8n usa Postgres como base propia (DB_TYPE=postgresdb, base `n8n`).
  - Segunda base `riesgos` (usuario `riesgos`) para datos de práctica, sembrada con datos SINTÉTICOS: tabla `cartera_creditos` (~1000 filas con generate_series): id, cliente (ficticio), segmento (Consumo/Hipotecario/Pyme/Corporativo), monto, plazo_meses, tasa, dias_atraso, rating (A..E), pd, lgd, ead, fecha_desembolso.
  - Puertos solo en 127.0.0.1: n8n 5678, postgres 5432 (para DBeaver desde Windows). WSL2 reenvía localhost a Windows.
  - Secretos en `.env` generado por el script (N8N_ENCRYPTION_KEY, contraseñas aleatorias con openssl). `.env.example` en el repo, `.env` en .gitignore.
  - Variables útiles: GENERIC_TIMEZONE=America/Lima, TZ=America/Lima, N8N_RUNNERS_ENABLED=true, N8N_SECURE_COOKIE=false (es localhost http), N8N_DIAGNOSTICS_ENABLED=false.
  - Dentro de n8n, el host de Postgres para credenciales es `postgres` (nombre del servicio), NO `localhost`. Este es el error típico; resaltarlo.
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
- db/init/: scripts SQL que crean base/usuario `riesgos` y siembran `cartera_creditos` (los init de postgres corren una vez al crear el volumen; el usuario/clave de riesgos se pasa por variables de entorno vía script .sh en init).
- scripts/setup.sh: idempotente. Verifica que está en WSL/Ubuntu, instala Docker si falta, genera .env si no existe, `docker compose up -d`, espera a que n8n responda en `http://localhost:5678/healthz`, imprime próximos pasos. Si el usuario no está en el grupo docker todavía, usar `sudo docker` o pedir `newgrp docker`.
- scripts/instalar-skills-n8n.sh: instala los skills oficiales n8n-io/skills en ~/.claude/skills.
- scripts/backup.sh: pg_dump de ambas bases + copia del .env a ./backups (en .gitignore).
- .claude/skills/ (skills de proyecto, formato SKILL.md con frontmatter name/description):
  - `n8n-instalar`: instalar y levantar el stack, verificar, solucionar problemas (WSL, systemd, docker group, puerto ocupado, healthz).
  - `n8n-activar-licencia`: guía paso a paso de la clave permanente.
  - `n8n-credenciales`: cómo crear credenciales (Postgres riesgos con host `postgres`, API keys de OpenAI/Anthropic, header auth), buenas prácticas (nunca claves en nodos Code ni en expresiones, una credencial por entorno, backup de la encryption key).
  - `n8n-conectar-claude`: activar MCP de instancia, token, comandos de Claude Code y config de Claude Desktop, verificación y errores comunes.
  - `n8n-riesgos`: cómo construir workflows de modelado de riesgo con la base `riesgos`: ejemplos (pérdida esperada EL = PD × LGD × EAD por segmento, matriz de transición de rating, alertas de mora > 30 días, reporte programado), convenciones (datos sintéticos, nombres claros, sticky notes que documentan supuestos del modelo, nodo Postgres con consultas parametrizadas, resultados en tablas `resultado_*`).

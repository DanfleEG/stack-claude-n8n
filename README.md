# Curso exprés de n8n para riesgos bancarios

En 60 a 90 minutos tendrás n8n local en Windows 11, conectado a Claude Code y Claude Desktop, con una cartera sintética de 1.000 créditos para practicar. Postgres guarda los datos de n8n en la base `n8n` y la cartera en la base `riesgos`.

## 1. Prepara Ubuntu en Windows

Abre PowerShell como administrador y ejecuta:

```powershell
wsl --install -d Ubuntu-24.04
```

Reinicia Windows si te lo pide, abre Ubuntu y crea tu usuario. Comprueba con `wsl -l -v` desde PowerShell que Ubuntu usa WSL 2. En Ubuntu, comprueba que `/etc/wsl.conf` tiene `systemd=true` en la sección `[boot]`.

Si tu equipo corporativo bloquea WSL o la virtualización, usa un PC personal o pide ayuda a TI.

## 2. Instala Claude Code y levanta n8n

En Ubuntu, reemplaza `<URL-DEL-REPO>` por la URL del repositorio:

```bash
curl -fsSL https://claude.ai/install.sh | bash
git clone '<URL-DEL-REPO>' n8n-course
cd n8n-course
./scripts/setup.sh
```

El script usa Docker Engine dentro de Ubuntu y genera los secretos en `.env` la primera vez. Abre [n8n en Windows](http://localhost:5678) y crea la cuenta de administrador. Si prefieres que Claude Code te guíe, inicia `claude` desde el repo y pídele «instala todo».

Para probar con otros puertos, ejecuta `N8N_PORT=15678 POSTGRES_PORT=15432 ./scripts/setup.sh`. Usa esos puertos también en el navegador y los clientes. Los puertos publicados solo escuchan en `127.0.0.1`. WSL2 reenvía localhost a Windows.

## 3. Activa la licencia gratuita

En n8n, abre **Settings > Usage and plan**, elige **Unlock selected paid features for free** y registra tu correo. Pega la clave que recibas en **Enter activation key**. La clave es gratuita y permanente. [Guía de activación](.claude/skills/n8n-activar-licencia/SKILL.md)

## 4. Conecta Claude

Activa **Settings > Instance-level MCP** en n8n y copia el token de acceso. Configura Claude Code en Ubuntu y Claude Desktop en Windows con la [guía de conexión](.claude/skills/n8n-conectar-claude/SKILL.md). Claude Desktop requiere Node.js LTS en Windows.

Instala los skills oficiales de n8n en Ubuntu con `./scripts/instalar-skills-n8n.sh`.

## 5. Prueba un workflow de riesgos y haz un respaldo

Crea una credencial Postgres en n8n con base y usuario `riesgos`, contraseña `RIESGOS_PASSWORD` de `.env` y puerto `5432`. **Dentro de n8n, usa el host `postgres`. `localhost` apunta al propio contenedor de n8n.** Desde DBeaver en Windows usa `127.0.0.1` y el puerto publicado de Postgres (`5432` por defecto).

Prueba la pérdida esperada por segmento con la [guía de riesgos](.claude/skills/n8n-riesgos/SKILL.md). Usa solo datos sintéticos. Evita guardar datos reales de clientes en el laptop o enviarlos a LLMs externos.

Ejecuta `./scripts/backup.sh` para respaldar las dos bases y `.env` en `backups/`. Guarda el respaldo en un lugar seguro. Si pierdes `N8N_ENCRYPTION_KEY`, las credenciales guardadas quedan ilegibles.

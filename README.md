# Curso exprés de n8n

En 60 a 90 minutos tendrás n8n local en Windows 11, conectado a Claude Code y Claude Desktop, y practicarás cómo crear y ejecutar workflows. Docker ejecuta n8n con Postgres 16 como base interna.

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

n8n escucha en `127.0.0.1:5678`. WSL2 reenvía localhost a Windows. Si el puerto está ocupado, ejecuta `N8N_PORT=15678 ./scripts/setup.sh` y usa ese puerto en el navegador y en la configuración de MCP.

## 3. Activa la licencia gratuita

En n8n, abre **Settings > Usage and plan**, elige **Unlock selected paid features for free** y registra tu correo. Pega la clave que recibas en **Enter activation key**. La clave es gratuita y permanente. [Guía de activación](.claude/skills/n8n-activar-licencia/SKILL.md)

## 4. Conecta Claude

Activa **Settings > Instance-level MCP** en n8n y copia el token de acceso. Configura Claude Code en Ubuntu y Claude Desktop en Windows con la [guía de conexión](.claude/skills/n8n-conectar-claude/SKILL.md). Claude Desktop requiere Node.js LTS en Windows.

Instala los skills oficiales de n8n en Ubuntu con `./scripts/instalar-skills-n8n.sh`.

## 5. Crea tu primer workflow y haz un respaldo

1. Crea un workflow en el editor y añade **Manual Trigger**.
2. Conecta **HTTP Request**, elige **GET**, deja **Authentication** en **None** y usa `https://api.github.com/repos/n8n-io/n8n`. Ejecuta el nodo para ver la respuesta.
3. Conecta **Edit Fields (Set)**. Usa **Manual Mapping** y arrastra `full_name`, `html_url` y `stargazers_count` desde **INPUT**. Desactiva **Include Other Input Fields** para conservar solo esos tres campos.
4. Ejecuta el workflow, revisa la salida de cada nodo y guarda el flujo.
5. En Claude Code, pide «Crea mediante el MCP de n8n un workflow nuevo con Manual Trigger, un GET sin autenticación a https://api.github.com/repos/n8n-io/n8n y Edit Fields para devolver solo full_name y html_url». Abre el flujo nuevo en n8n y ejecútalo desde el editor.

Cuando necesites API keys de OpenAI o Anthropic, o autenticación por encabezado, consulta la [guía de credenciales](.claude/skills/n8n-credenciales/SKILL.md).

No uses datos reales de clientes del banco en el curso ni los envíes a servicios externos.

Ejecuta `./scripts/backup.sh` para respaldar la base `n8n` y `.env` en `backups/`. Guarda el respaldo en un lugar seguro. Si pierdes `N8N_ENCRYPTION_KEY`, las credenciales guardadas quedan ilegibles.

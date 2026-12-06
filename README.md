# Curso exprés de n8n

En 60 a 90 minutos tendrás n8n local en Windows 11, conectado a Claude Code y Claude Desktop, y practicarás cómo crear y ejecutar workflows. Docker ejecuta n8n con Postgres 16 como base interna.

## Vía corta

Si ya tienes Claude Code, abre Ubuntu en WSL y, desde la carpeta del repositorio, ejecuta:

```bash
claude
```

Dile «instala todo».

## Instalación manual paso a paso

### 1. Prepara Ubuntu en Windows

En PowerShell como administrador (Windows), instala Ubuntu:

```powershell
wsl --install -d Ubuntu-24.04
```

Reinicia Windows si te lo pide, abre Ubuntu y crea tu usuario. En PowerShell como administrador (Windows), comprueba que Ubuntu usa WSL 2:

```powershell
wsl -l -v
```

En Ubuntu (WSL), revisa la configuración:

```bash
cat /etc/wsl.conf
```

Debe incluir:

```ini
[boot]
systemd=true
```

Si falta esa configuración, agrégala en Ubuntu (WSL) conservando las demás secciones:

```bash
sudoedit /etc/wsl.conf
```

Guarda el archivo y, si lo cambiaste, ejecuta lo siguiente en PowerShell como administrador (Windows). Luego vuelve a abrir Ubuntu.

```powershell
wsl --shutdown
```

Si tu equipo corporativo bloquea WSL o la virtualización, usa un PC personal o pide ayuda a TI.

### 2. Instala las dependencias y Docker Engine

En Ubuntu (WSL), ejecuta:

```bash
sudo apt update && sudo apt install -y git curl openssl
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER
newgrp docker
```

### 3. Instala Claude Code y levanta n8n

En Ubuntu (WSL), ejecuta:

```bash
curl -fsSL https://claude.ai/install.sh | bash
git clone https://github.com/DanfleEG/stack-claude-n8n && cd stack-claude-n8n
./scripts/setup.sh
docker compose ps
curl http://localhost:5678/healthz
./scripts/instalar-skills-n8n.sh
```

El instalador de skills usa el commit `626f50fd` por defecto. Puedes elegir otra referencia con la variable `N8N_SKILLS_REF`.

El script de setup genera los secretos en `.env` la primera vez. Abre [n8n en Windows](http://localhost:5678) y crea la cuenta de administrador.

n8n escucha en `127.0.0.1:5678`. WSL2 reenvía localhost a Windows. Si el puerto está ocupado, ejecuta lo siguiente en Ubuntu (WSL) y usa ese puerto en el navegador, en la comprobación de salud y en la configuración de MCP:

```bash
N8N_PORT=15678 ./scripts/setup.sh
```

### 4. Activa la licencia gratuita

En n8n, abre **Settings > Usage and plan**, elige **Unlock selected paid features for free** y registra tu correo. Pega la clave que recibas en **Enter activation key**. La clave es gratuita y permanente. [Guía de activación](.claude/skills/n8n-activar-licencia/SKILL.md)

### 5. Conecta Claude

En n8n, activa **Settings > Instance-level MCP** y copia el token de acceso. En Ubuntu (WSL), reemplaza `<TOKEN>` por el token y ejecuta:

```bash
claude mcp add --transport http n8n http://localhost:5678/mcp-server/http --header "Authorization: Bearer <TOKEN>" -s user
claude mcp list
```

En Windows, instala Node.js LTS. En Claude Desktop, abre **Settings > Developer > Edit Config** (`%APPDATA%\Claude\claude_desktop_config.json`) y agrega esta configuración. Reemplaza `<TOKEN>` y conserva los servidores MCP que ya tengas.

```json
{
  "mcpServers": {
    "n8n": {
      "command": "npx",
      "args": [
        "-y",
        "supergateway",
        "--streamableHttp",
        "http://localhost:5678/mcp-server/http",
        "--header",
        "authorization:Bearer <TOKEN>"
      ]
    }
  }
}
```

Reinicia Claude Desktop por completo, también desde la bandeja. En n8n, activa **Available in MCP** en los ajustes de cada workflow que quieras ejecutar desde Claude. [Guía de conexión](.claude/skills/n8n-conectar-claude/SKILL.md)

### 6. Haz un respaldo

En Ubuntu (WSL), desde la carpeta del repositorio, ejecuta:

```bash
./scripts/backup.sh
```

Guarda el respaldo de la base `n8n` y de `.env` en un lugar seguro. El script los deja en `backups/`. Si pierdes `N8N_ENCRYPTION_KEY`, las credenciales guardadas quedan ilegibles.

## Skills incluidos

### Skills del proyecto en `.claude/skills`

| Skill | Para qué sirve |
| --- | --- |
| `n8n-instalar` | Instala y verifica n8n en WSL y resuelve problemas de systemd, Docker y puertos. |
| `n8n-activar-licencia` | Activa la licencia gratuita permanente y comprueba las funciones habilitadas. |
| `n8n-credenciales` | Configura claves de OpenAI y Anthropic y autenticación por encabezado. |
| `n8n-conectar-claude` | Activa el MCP de instancia y conecta Claude Code y Claude Desktop. |

### Skills oficiales de n8n

| Skill | Para qué sirve |
| --- | --- |
| `using-n8n-skills-official` | Orienta sobre qué skill y herramientas MCP usar y reúne las reglas comunes. |
| `n8n-agents-official` | Crea, prueba y publica agentes de n8n con herramientas, memoria e integraciones. |
| `n8n-ai-nodes-official` | Configura nodos de IA en workflows para agentes, clasificación, extracción y otras tareas. |
| `n8n-binary-and-data-official` | Maneja archivos, imágenes, adjuntos y otros datos binarios en workflows y agentes. |
| `n8n-code-nodes-official` | Escribe lógica en JavaScript o Python cuando hace falta un nodo Code. |
| `n8n-credentials-and-security-official` | Configura credenciales, claves de API, tokens y OAuth. |
| `n8n-data-tables-official` | Diseña y consulta tablas de n8n para guardar estado y evitar duplicados. |
| `n8n-debugging-official` | Diagnostica errores y resultados inesperados en workflows. |
| `n8n-error-handling-official` | Configura salidas y workflows de error para automatizaciones. |
| `n8n-expressions-official` | Escribe y depura expresiones, referencias a datos y fechas con Luxon. |
| `n8n-extending-mcp-official` | Expone workflows como herramientas MCP y amplía las operaciones disponibles. |
| `n8n-loops-official` | Procesa múltiples elementos, lotes y páginas de API y gestiona límites de peticiones. |
| `n8n-node-configuration-official` | Configura parámetros, entradas y conexiones de nodos. |
| `n8n-subworkflows-official` | Extrae lógica reutilizable y la ejecuta mediante subworkflows. |
| `n8n-workflow-lifecycle-official` | Organiza, documenta, valida, prueba y publica workflows. |

## Crea tu primer workflow

1. Crea un workflow en el editor y añade **Manual Trigger**.
2. Conecta **HTTP Request**, elige **GET**, deja **Authentication** en **None** y usa `https://api.github.com/repos/n8n-io/n8n`. Ejecuta el nodo para ver la respuesta.
3. Conecta **Edit Fields (Set)**. Usa **Manual Mapping** y arrastra `full_name`, `html_url` y `stargazers_count` desde **INPUT**. Desactiva **Include Other Input Fields** para conservar solo esos tres campos.
4. Ejecuta el workflow, revisa la salida de cada nodo y guarda el flujo.
5. En Claude Code, pide «Crea mediante el MCP de n8n un workflow nuevo con Manual Trigger, un GET sin autenticación a https://api.github.com/repos/n8n-io/n8n y Edit Fields para devolver solo full_name y html_url». Abre el flujo nuevo en n8n y ejecútalo desde el editor.

Cuando necesites API keys de OpenAI o Anthropic, o autenticación por encabezado, consulta la [guía de credenciales](.claude/skills/n8n-credenciales/SKILL.md).

No uses datos reales de clientes del banco en el curso ni los envíes a servicios externos.

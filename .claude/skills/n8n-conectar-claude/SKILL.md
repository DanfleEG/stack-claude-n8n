---
name: n8n-conectar-claude
description: Activa el MCP de instancia de n8n y conecta Claude Code en WSL2 y Claude Desktop en Windows.
---

# Conectar Claude con n8n

En n8n abre **Settings > Instance-level MCP**, activa **MCP access** y copia el token de **Connection details > Connect > API key**. La URL local es `http://localhost:5678/mcp-server/http`. Si cambiaste `N8N_PORT`, reemplaza `5678` en ambos clientes. [Documentación de MCP de n8n](https://docs.n8n.io/connect/connect-to-n8n-mcp-server.md)

## Claude Code en Ubuntu

Sustituye `<TOKEN>` por tu token local:

```bash
claude mcp add --transport http n8n http://localhost:5678/mcp-server/http --header "Authorization: Bearer <TOKEN>" -s user
claude mcp list
```

Comprueba que aparece el servidor `n8n`. Desde Claude Code, pide listar los workflows disponibles.

## Claude Desktop en Windows

1. Instala Node.js LTS en Windows y verifica `node --version` y `npx --version` en PowerShell.
2. En Claude Desktop abre **Settings > Developer > Edit Config** (`%APPDATA%\Claude\claude_desktop_config.json`). Añade `n8n` dentro de `mcpServers` y conserva los servidores que ya tengas.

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

3. Sustituye `<TOKEN>`, guarda y cierra Claude Desktop por completo, también desde la bandeja de Windows. Ábrelo de nuevo y comprueba que aparecen las herramientas de n8n.

## Verificación

- Para ejecutar un workflow desde Claude, activa **Available in MCP** en los **Settings** del workflow.
- Si aparece un error de conexión, abre la URL de n8n desde el mismo sistema donde corre Claude y verifica el puerto y el sufijo `/mcp-server/http`.
- Si aparece un error de autenticación, comprueba el token y el prefijo `Bearer`. Si rotas el token, actualiza ambos clientes.
- Si Claude Desktop falla al iniciar el servidor, comprueba el JSON y que `npx` esté en el PATH de Windows. Reinicia la aplicación desde la bandeja.

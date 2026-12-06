---
name: n8n-credenciales
description: Configura API keys de OpenAI y Anthropic, y autenticación por encabezado en n8n.
---

# Crear credenciales en n8n

## OpenAI, Anthropic y Header Auth

- **OpenAI o Anthropic.** Elige la credencial del proveedor en el nodo que la usa, pega la API key en el campo de la credencial y guarda.
- **Header Auth.** En **HTTP Request**, elige **Generic Credential Type > Header Auth**. En la credencial guarda el nombre y el valor del encabezado que pide la API, por ejemplo `Authorization` con un valor de tipo `Bearer <TOKEN>`.

Usa una credencial por entorno. Evita poner claves en nodos **Code**, expresiones o notas. No uses datos reales de clientes del banco ni los envíes a LLMs externos. Respalda `.env` con `./scripts/backup.sh`. Para recuperar las credenciales guardadas necesitas el mismo `N8N_ENCRYPTION_KEY`.

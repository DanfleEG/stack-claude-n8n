---
name: n8n-credenciales
description: Configura credenciales de Postgres para riesgos, API keys de OpenAI y Anthropic, y autenticación por encabezado en n8n.
---

# Crear credenciales en n8n

## Postgres para la cartera

En el nodo **Postgres**, crea una credencial con estos valores:

| Campo | Valor |
| --- | --- |
| Host | `postgres` |
| Port | `5432` |
| Database | `riesgos` |
| User | `riesgos` |
| Password | Valor de `RIESGOS_PASSWORD` en `.env` |
| SSL | Desactivado para esta conexión local |

**Usa `postgres` dentro de n8n. `localhost` apunta al contenedor de n8n.** En DBeaver desde Windows usa `127.0.0.1` y el puerto publicado (`5432` por defecto), con la misma base, usuario y contraseña.

Prueba con `SELECT count(*) FROM cartera_creditos;`. La cartera inicial tiene 1.000 filas.

## OpenAI, Anthropic y Header Auth

- **OpenAI o Anthropic.** Elige la credencial del proveedor en el nodo que la usa, pega la API key en el campo de la credencial y guarda.
- **Header Auth.** En **HTTP Request**, elige **Generic Credential Type > Header Auth**. En la credencial guarda el nombre y el valor del encabezado que pide la API, por ejemplo `Authorization` con un valor de tipo `Bearer <TOKEN>`.

Usa una credencial por entorno. Evita poner claves en nodos **Code**, expresiones o notas. Trabaja con datos sintéticos y mantén los datos reales de clientes fuera de LLMs externos. Respalda `.env` con `./scripts/backup.sh`. Para recuperar las credenciales guardadas necesitas el mismo `N8N_ENCRYPTION_KEY`.

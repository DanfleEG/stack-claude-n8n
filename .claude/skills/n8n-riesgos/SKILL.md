---
name: n8n-riesgos
description: Construye workflows de pérdida esperada, transición de rating, alertas de mora y reportes con la cartera sintética de Postgres.
---

# Modelar riesgos con n8n

Usa la tabla `cartera_creditos` de la base `riesgos`. Empieza con un **Manual Trigger** seguido del nodo **Postgres > Execute Query** y la credencial de riesgos (host `postgres`). Usa datos sintéticos en todos los ejercicios.

## Pérdida esperada por segmento

Calcula `EL = PD × LGD × EAD` por crédito y suma por segmento. PD es la probabilidad de incumplimiento, LGD es la proporción perdida si ocurre y EAD es la exposición al incumplimiento. En la cartera, PD y LGD son fracciones.

```sql
SELECT segmento, count(*) AS creditos,
       round(sum(pd * lgd * ead), 2) AS perdida_esperada
FROM cartera_creditos
GROUP BY segmento
ORDER BY segmento;
```

## Matriz de transición de rating

Crea dos cortes sintéticos con fecha, `id` de crédito y rating. Une los cortes por `id`, cuenta cada par de rating inicial y final, y divide cada conteo por el total de su rating inicial. La cartera inicial contiene un solo corte. Usa los mismos créditos en ambos cortes para esta práctica y verifica que las probabilidades de cada fila sumen uno.

## Alertas de mora y reporte

- **Mora mayor a 30 días.** En **Postgres > Execute Query**, usa `SELECT id, segmento, dias_atraso FROM cartera_creditos WHERE dias_atraso > $1 ORDER BY dias_atraso DESC;` y configura **Options > Query Parameters** con `{{ [30] }}`. Ejecuta a mano y revisa los casos antes de programar una alerta.
- **Reporte programado.** Usa **Schedule Trigger** con la zona `America/Lima`, consulta la pérdida esperada y el conteo de créditos en mora por segmento, y guarda el corte y los resultados en `resultado_reporte_riesgo`. Prueba manualmente antes de activar el horario.

Pon nombres claros a los nodos y agrega **Sticky Notes** con los supuestos, el umbral y la unidad de cada métrica. Pasa los valores variables en **Query Parameters** (`$1`, `$2`, etc.) y guarda las salidas en tablas `resultado_*` dentro de `riesgos`. [Nodo Postgres de n8n](https://docs.n8n.io/integrations/builtin/app-nodes/n8n-nodes-base.postgres/)

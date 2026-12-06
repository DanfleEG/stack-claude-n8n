\connect riesgos

BEGIN;
SET ROLE riesgos;

CREATE TABLE cartera_creditos (
    id integer PRIMARY KEY,
    cliente text NOT NULL,
    segmento text NOT NULL,
    monto numeric(12, 2) NOT NULL,
    plazo_meses integer NOT NULL,
    tasa numeric(6, 4) NOT NULL,
    dias_atraso integer NOT NULL,
    rating char(1) NOT NULL,
    pd numeric(6, 4) NOT NULL,
    lgd numeric(6, 4) NOT NULL,
    ead numeric(12, 2) NOT NULL,
    fecha_desembolso date NOT NULL
);

WITH creditos AS (
    SELECT id,
           (ARRAY['Consumo', 'Hipotecario', 'Pyme', 'Corporativo'])[1 + id % 4] AS segmento,
           1000 + (id * 7919) % 249000 AS monto,
           (id * 17) % 5 AS nivel
    FROM generate_series(1, 1000) AS serie(id)
)
INSERT INTO cartera_creditos (
    id, cliente, segmento, monto, plazo_meses, tasa, dias_atraso,
    rating, pd, lgd, ead, fecha_desembolso
)
SELECT id,
       'Cliente ficticio ' || lpad(id::text, 4, '0'),
       segmento,
       monto,
       6 * (1 + (id * 7) % 20),
       0.05 + nivel * 0.025 + (id % 13) * 0.001,
       greatest(0, (id * 23) % 160 + nivel * 10 - 105),
       (ARRAY['A', 'B', 'C', 'D', 'E'])[1 + nivel],
       (ARRAY[0.005, 0.015, 0.04, 0.10, 0.25])[1 + nivel],
       (ARRAY[0.55, 0.20, 0.40, 0.35])[1 + id % 4],
       monto * (0.50 + (id % 51) * 0.01),
       DATE '2024-01-01' + (id * 29) % 730
FROM creditos;

COMMIT;

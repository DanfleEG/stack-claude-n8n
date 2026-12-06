#!/usr/bin/env bash
set -euo pipefail

psql -X --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" \
  --set=ON_ERROR_STOP=1 <<'SQL'
\getenv riesgos_password RIESGOS_PASSWORD
CREATE ROLE riesgos LOGIN PASSWORD :'riesgos_password';
CREATE DATABASE riesgos OWNER riesgos;
SQL

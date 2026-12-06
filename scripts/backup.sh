#!/usr/bin/env bash
set -euo pipefail
umask 077
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

if [[ ! -f .env ]]; then
  printf 'Falta .env. Ejecuta scripts/setup.sh antes de hacer un respaldo.\n' >&2
  exit 1
fi

docker_cmd=(docker)
if ! docker info >/dev/null 2>&1; then
  docker_cmd=(sudo --preserve-env=N8N_PORT,POSTGRES_PORT docker)
fi

mkdir -p backups
destino=$(mktemp -d "backups/$(date +%Y%m%d-%H%M%S)-XXXXXX")
trap 'rm -rf -- "$destino"' EXIT

for base in n8n riesgos; do
  "${docker_cmd[@]}" compose exec -T postgres pg_dump -U n8n -d "$base" -Fc > "$destino/$base.dump"
done
cat .env > "$destino/.env"

trap - EXIT
printf 'Respaldo guardado en %s\n' "$destino"

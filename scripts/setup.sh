#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

if ! grep -qi microsoft-standard /proc/sys/kernel/osrelease ||
   ! grep -qx 'ID=ubuntu' /etc/os-release ||
   ! grep -qx 'VERSION_ID="24.04"' /etc/os-release; then
  printf 'Ejecuta este script en Ubuntu 24.04 dentro de WSL2.\n' >&2
  exit 1
fi

if ! command -v docker >/dev/null; then
  curl -fsSL https://get.docker.com | sudo sh
fi

docker_cmd=(docker)
if ! docker info >/dev/null 2>&1; then
  if ! id -nG | grep -qw docker; then
    sudo usermod -aG docker "$USER"
  fi
  docker_cmd=(sudo --preserve-env=N8N_PORT,POSTGRES_PORT docker)
  if ! "${docker_cmd[@]}" info >/dev/null 2>&1; then
    sudo systemctl start docker
  fi
  printf 'Se usará sudo para Docker. Si acabas de entrar al grupo docker, ejecuta newgrp docker al terminar.\n'
fi

if ! "${docker_cmd[@]}" compose version >/dev/null; then
  printf 'Docker ya está instalado. Instala el complemento Docker Compose v2 en Ubuntu.\n' >&2
  exit 1
fi

if [[ ! -e .env ]]; then
  umask 077
  env_tmp=$(mktemp .env.tmp.XXXXXX)
  trap 'rm -f -- "$env_tmp"' EXIT
  postgres_password=$(openssl rand -hex 24)
  riesgos_password=$(openssl rand -hex 24)
  encryption_key=$(openssl rand -hex 32)
  cat > "$env_tmp" <<EOF
N8N_PORT=5678
POSTGRES_PORT=5432
POSTGRES_PASSWORD=$postgres_password
RIESGOS_PASSWORD=$riesgos_password
N8N_ENCRYPTION_KEY=$encryption_key
EOF
  if ! ln -T -- "$env_tmp" .env && [[ ! -f .env ]]; then
    exit 1
  fi
fi

"${docker_cmd[@]}" compose up -d
n8n_address=$("${docker_cmd[@]}" compose port n8n 5678)
n8n_url="http://localhost:${n8n_address##*:}"

printf 'Esperando a n8n en %s/healthz\n' "$n8n_url"
for ((intento = 1; intento <= 60; intento++)); do
  if curl --fail --silent --max-time 2 --output /dev/null "$n8n_url/healthz"; then
    printf 'Abre %s en Windows y crea la cuenta de administrador.\n' "$n8n_url"
    printf 'Sigue el README para activar la licencia, conectar Claude y probar la base riesgos.\n'
    exit 0
  fi
  sleep 2
done

printf 'n8n no respondió en %s/healthz. Revisa los logs de n8n y postgres con Docker Compose.\n' "$n8n_url" >&2
exit 1

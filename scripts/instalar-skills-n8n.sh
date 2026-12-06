#!/usr/bin/env bash
set -euo pipefail

temporal=$(mktemp -d)
trap 'rm -rf -- "$temporal"' EXIT
git clone https://github.com/n8n-io/skills "$temporal/skills-n8n"
git -C "$temporal/skills-n8n" checkout --detach "${N8N_SKILLS_REF:-626f50fd}"

shopt -s nullglob
skills=("$temporal"/skills-n8n/skills/*/SKILL.md)
if (( ${#skills[@]} == 0 )); then
  printf 'El repositorio oficial no contiene skills en la ruta esperada.\n' >&2
  exit 1
fi

mkdir -p "$HOME/.claude/skills"
for archivo in "${skills[@]}"; do
  cp -R -- "${archivo%/*}" "$HOME/.claude/skills/"
done
printf 'Skills oficiales instalados en ~/.claude/skills:\n'
for archivo in "${skills[@]}"; do
  carpeta=${archivo%/*}
  printf '  %s\n' "${carpeta##*/}"
done

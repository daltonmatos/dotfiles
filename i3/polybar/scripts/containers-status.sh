#!/bin/sh
# Containers rodando (docker ou podman) na barra. Condicional: imprime uma LINHA
# VAZIA quando não há nenhum container ou quando não existe runtime — o módulo
# some.
#
# A linha vazia é obrigatória: o `custom/script` da polybar 3.7.2 só troca o
# label quando lê uma linha do stdout (`script_runner::run`, gate `got_output`);
# script que sai calado deixa o label anterior na barra para sempre (foi o bug
# do `internet` em 2026-12-13, ver a 5ª rodada do plano do Regolith).
#
# O glifo segue o runtime: dev-docker (U+E7B0) ou dev-podman (U+E866), em UTF-8
# via printf (o arquivo fica ASCII puro).
export LC_ALL=C

if command -v docker >/dev/null 2>&1; then
  rt=docker
  icone=$(printf '\356\236\260')   # dev-docker (U+E7B0)
elif command -v podman >/dev/null 2>&1; then
  rt=podman
  icone=$(printf '\356\241\246')   # dev-podman (U+E866)
else
  printf '\n'
  exit 0
fi

n=$("$rt" ps -q 2>/dev/null | wc -l | tr -d ' ')
if [ "${n:-0}" -gt 0 ]; then
  printf '%s %s\n' "$icone" "$n"
else
  printf '\n'
fi

#!/bin/sh
# Containers rodando (docker ou podman) na barra. Condicional: imprime vazio
# quando não há nenhum container ou quando não existe runtime — o módulo some.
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
  exit 0
fi

n=$("$rt" ps -q 2>/dev/null | wc -l | tr -d ' ')
[ "${n:-0}" -gt 0 ] && printf '%s %s\n' "$icone" "$n"

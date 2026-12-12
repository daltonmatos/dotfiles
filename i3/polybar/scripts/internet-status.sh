#!/bin/sh
# Internet "de verdade" (não só o link): gateway, DNS e um HTTP 204. Imprime
# vazio quando tudo responde; senão o globo (cod-globe, U+EB01), que o módulo
# pinta na cor de alerta. O clique (module-detail.sh internet) diz qual camada
# falhou.
#
# Custo: o ping é local (1 s no pior caso), o getent é instantâneo e o curl tem
# --max-time 3 — só quando está caída a checagem demora.
export LC_ALL=C

ICONE=''   # fa-cloud (U+F0C2)
URL=https://connectivitycheck.gstatic.com/generate_204

gw=$(ip route 2>/dev/null | awk '/^default/ { print $3; exit }')
if [ -z "$gw" ] || ! ping -c1 -W1 "$gw" >/dev/null 2>&1; then
  printf '%s\n' "$ICONE"
  exit 0
fi

if ! getent hosts one.one.one.one >/dev/null 2>&1; then
  printf '%s\n' "$ICONE"
  exit 0
fi

if ! curl -fsS --max-time 3 -o /dev/null "$URL" 2>/dev/null; then
  printf '%s\n' "$ICONE"
  exit 0
fi

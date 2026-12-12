#!/bin/sh
# Latência TCP na porta 443 para um alvo fixo — sem ICMP, então funciona em
# rede com firewall corporativo (o que costuma bloquear é o ping).
#
# O número é o `time_connect` do curl (só o handshake TCP; TLS e HTTP ficam de
# fora) — é a latência que interessa. Alvo configurável por máquina no
# Xresources (`ping.tcp.host`/`ping.tcp.port`) ou por ambiente.
#
# Imprime `<n>ms`, `+<n>s` (acima de 1 s) ou `—` (falha que não é timeout).
export LC_ALL=C

ALVO=${PING_TCP_HOST:-$(xrescat ping.tcp.host connectivitycheck.gstatic.com)}
PORTA=${PING_TCP_PORT:-$(xrescat ping.tcp.port 443)}
TIMEOUT=5

t=$(curl -s -o /dev/null --connect-timeout "$TIMEOUT" --max-time "$TIMEOUT" \
      -w '%{time_connect}' "https://${ALVO}:${PORTA}/" 2>/dev/null)
rc=$?

if [ "$rc" -eq 0 ] && [ -n "$t" ] && awk -v t="$t" 'BEGIN { exit !(t > 0) }'; then
  # abaixo de 1 s mostra em ms; acima, arredonda para segundos inteiros e marca
  # com "+" (é "a partir de"): 1500 ms -> +2s
  printf '%s\n' "$(awk -v t="$t" 'BEGIN {
    ms = t * 1000
    if (ms > 1000) printf "+%ds", int(ms / 1000)
    else printf "%.0fms", ms
  }')"
elif [ "$rc" -eq 28 ]; then
  # curl expirou no connect-timeout
  printf '+%ss\n' "$TIMEOUT"
else
  # recusa, DNS, sem rota etc. (não é lentidão)
  printf '—\n'
fi

#!/bin/sh
# Status do túnel da Netskope, para a polybar.
#
# **Funciona em qualquer máquina**: se o cliente da Netskope não estiver
# instalado, o script **sai calado** (imprime uma linha vazia) e o módulo
# simplesmente não aparece. É de propósito: a mesma config roda em máquinas
# com e sem Netskope.
#
# O escudo diz o estado:
#   󰒘  cheio    túnel conectado (passando tráfego)
#   󰒙  vazado   cliente instalado, mas o túnel está fora
#   (vazio)      cliente não instalado nesta máquina
#
# A **linha vazia** (e não a saída nula) é o que faz o `custom/script` da
# polybar limpar o label — ver o runbook §9 ("o custom/script não limpa o
# label quando o script sai calado").
#
# Uso: netskope-mitm-status.sh [label]
#   O label (opcional) vai ao lado do escudo; sem ele, só o escudo aparece.

NETSKOPE_BIN="/opt/netskope/stagent/stAgentCli"
LABEL=${1:-}

ICONE_ATIVO='󰒘'    # md-shield (U+F0498) — cheio: túnel conectado
ICONE_INATIVO='󰒙'  # md-shield_outline (U+F0499) — vazado: cliente sem túnel

# Sem Netskope nesta máquina? sai calado (o módulo não aparece).
if [ ! -x "$NETSKOPE_BIN" ]; then
  printf '\n'
  exit 0
fi

# Uma leitura só (o `show-pa` é caro). O `Status` sai como
# "Connected (User Tunnel)" quando o túnel está de pé. O `timeout` é rede de
# segurança: se o cliente pendurar, o escudo cai no **vazado** (túnel fora),
# em vez de o script ficar pendurado na polybar.
status=$(timeout 6 "$NETSKOPE_BIN" show-pa 2>/dev/null | awk -F': ' '/Status:/{print $2; exit}')

case "$status" in
  Connected*) icone=$ICONE_ATIVO ;;
  *) icone=$ICONE_INATIVO ;;
esac

if [ -n "$LABEL" ]; then
  printf '%s %s\n' "$icone" "$LABEL"
else
  printf '%s\n' "$icone"
fi

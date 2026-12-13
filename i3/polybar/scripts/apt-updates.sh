#!/bin/sh
# Atualizações pendentes do apt na barra, lidas do cache local (sem root).
# Imprime uma LINHA VAZIA quando não há nada — é um módulo condicional: some da
# barra. (Linha vazia, não "nada": ver o comentário no fim do arquivo.)
#
# O cache só muda num `apt update` (ou no unattended-upgrades); é por isso que o
# clique (module-detail.sh updates) mostra a idade do cache.
#
# Desempenho: `apt-get -s upgrade` não toca em nada (simulação, só lê o cache) e
# leva ~1 s; com interval = 1800 na polybar, é irrelevante. A polybar reinicia o
# script a cada intervalo, então não precisa de loop.

export LC_ALL=C

ICONE=''    # fa-cube (U+F1B2), sólido
REBOOT=''   # cod-debug_restart (U+EAD2), quando /var/run/reboot-required existe
REBOOT_FILE=${REBOOT_FILE:-/var/run/reboot-required}

# Conta o que o `apt upgrade` REALMENTE instalaria (`Inst` da simulação), não o
# `apt list --upgradable`: este último inclui os adiados por **faseamento**
# ("deferred due to phasing"), que o apt segura por dias até a máquina entrar na
# porcentagem da onda — o número ficaria parado parecendo atualização presa.
pendentes=$(apt-get -s upgrade 2>/dev/null | grep -c '^Inst ')
[ -n "$pendentes" ] || pendentes=0

# ordem na barra: <caixa> <reboot> <contagem> — o reboot colado na caixa diz
# "tem pacote e precisa reiniciar" antes do número
if [ -e "$REBOOT_FILE" ]; then
  if [ "$pendentes" -gt 0 ]; then
    printf '%s %s %s\n' "$ICONE" "$REBOOT" "$pendentes"
  else
    printf '%s %s\n' "$ICONE" "$REBOOT"
  fi
elif [ "$pendentes" -gt 0 ]; then
  printf '%s %s\n' "$ICONE" "$pendentes"
else
  # nada pendente -> LINHA VAZIA, não "nada": o `custom/script` da polybar 3.7.2
  # só troca o label quando lê uma linha (`script_runner::run`, gate `got_output`),
  # então sair calado deixaria a última contagem presa na barra.
  printf '\n'
fi

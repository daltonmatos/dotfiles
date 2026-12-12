#!/usr/bin/env bash

# Uma instância só: sem isso, dois reloads (ex.: exec_always + um manual) sobem
# duas polybar, e a primeira é órfã. O lock vem **antes** do pkill — se outro
# reload está no meio do caminho, este sai sem matar a polybar que já existe.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/polybar-reload.lock"
flock -n 9 || exit 0

# 1) Mata primeiro os módulos de longa duração (`tail = true`): eles seguram o
# shutdown da polybar por vários segundos (ela espera os filhos), e o reload
# antigo desistia em 5 s e subia uma segunda barra. No caso da impressora, o
# script também mantinha uma conexão MQTT aberta por instância.
for padrao in 'scripts/battery-health\.sh$' 'scripts/bambu-status\.sh$' \
              'scripts/split-status\.sh$'; do
  pkill -f "$padrao" 2>/dev/null
done

# 2) Só então derruba a polybar, e espera de verdade (até 15 s; se ela travar,
# SIGKILL). O `search` da janela abaixo encontraria a barra antiga se ela ainda
# estivesse viva, e o script soltaria o lock antes da nova subir.
pkill polybar
for _ in $(seq 150); do
  pgrep -x polybar >/dev/null || break
  sleep 0.1
done
pgrep -x polybar >/dev/null && pkill -9 polybar
sleep 0.2

export PRIMARY_DISPLAY=$(xrandr -q | grep conn | grep primary | awk '{print $1}')

# Interfaces de rede: os nomes mudam de máquina (este dotfiles roda em mais de
# uma), então a polybar lê ${env:WIFI_INTERFACE} / ${env:WIRED_INTERFACE}. Aqui
# só detectamos um default a partir do /sys/class/net; se a variável já vier do
# ambiente, ela manda.
detect_iface() {
  for dir in /sys/class/net/"$1"*; do
    [ -e "$dir" ] && basename "$dir" && return
  done
}

export WIFI_INTERFACE="${WIFI_INTERFACE:-$(detect_iface wl)}"
export WIRED_INTERFACE="${WIRED_INTERFACE:-$(detect_iface en)}"

# Em background de propósito: rodar a polybar em foreground faria este script
# segurar o `flock` pelo tempo de vida da barra, e aí **nenhum** reload futuro
# passaria do `flock -n` (foi o que aconteceu em 2026-12-12: a barra ficou presa
# na config das 14:13). O `9>&-` fecha a cópia herdada do lock no filho, senão a
# polybar seguraria o lock para sempre.
polybar --reload --config=~/.i3/polybar/config main 9>&- >/dev/null 2>&1 &
nova=$!

# Só solta o lock depois que a janela da barra existe: a polybar antiga já
# morreu (loop acima), então qualquer janela encontrada é a nova. Soltar antes
# disto deixa um reload concorrente subir uma segunda barra — foi assim que
# apareceram **três** polybars empilhadas (y=1002/1028/1054) em 2026-12-12.
for _ in $(seq 50); do
  kill -0 "$nova" 2>/dev/null || break
  xdotool search --class Polybar >/dev/null 2>&1 && break
  sleep 0.1
done
exec 9>&-

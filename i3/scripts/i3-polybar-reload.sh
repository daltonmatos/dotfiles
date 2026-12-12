#!/usr/bin/env bash

# Uma instância só: sem isso, dois reloads (ex.: exec_always + um manual) sobem
# duas polybar, e a primeira é órfã. O lock vem **antes** do pkill — se outro
# reload está no meio do caminho, este sai sem matar a polybar que já existe.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/polybar-reload.lock"
flock -n 9 || exit 0

pkill polybar
# espera a polybar antiga morrer de verdade: senão o `search` abaixo encontra a
# janela dela e o script solta o lock antes da nova subir
for _ in $(seq 50); do
  pgrep -x polybar >/dev/null || break
  sleep 0.1
done

# Mata a polybar com SIGKILL não leva os filhos junto, e os módulos que rodam
# processo de longa duração (loops, conexão MQTT) ficariam órfãos a cada
# restart — no caso da impressora, com uma conexão aberta por instância morta.
for padrao in 'scripts/battery-health\.sh$' 'scripts/bambu-status\.sh$'; do
  pkill -f "$padrao" 2>/dev/null
done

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

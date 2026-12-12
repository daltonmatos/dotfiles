#!/usr/bin/env bash

# Uma instância só: sem isso, dois reloads (ex.: exec_always + um manual) sobem
# duas polybar, e a primeira é órfã. O lock vem **antes** do pkill — se outro
# reload está no meio do caminho, este sai sem matar a polybar que já existe.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/polybar-reload.lock"
flock -n 9 || exit 0

pkill polybar

# Mata a polybar com SIGKILL não leva os filhos junto, e os módulos que rodam
# processo de longa duração (loops, conexão MQTT) ficariam órfãos a cada
# restart — no caso da impressora, com uma conexão aberta por instância morta.
for padrao in 'scripts/battery-health\.sh$' 'scripts/bambu-status\.sh$'; do
  pkill -f "$padrao" 2>/dev/null
done
sleep 0.3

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

polybar --reload --config=~/.i3/polybar/config main

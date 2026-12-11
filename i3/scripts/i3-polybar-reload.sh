#!/usr/bin/env bash

pkill polybar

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

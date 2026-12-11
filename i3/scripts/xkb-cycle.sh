#!/usr/bin/env bash
# Alterna entre os layouts de teclado cadastrados no GNOME.
#
# A fonte da verdade é o gsettings (org.gnome.desktop.input-sources): o
# gnome-settings-daemon aplica a escolha no XKB, então o módulo keymap da
# polybar acompanha sozinho. Assim, quem adicionar/remover layout no
# `regolith-control-center` (ou no gnome-control-center) não precisa mexer aqui.

set -u

sources=$(gsettings get org.gnome.desktop.input-sources sources)
current=$(gsettings get org.gnome.desktop.input-sources current)
current=${current##* }   # "uint32 1" -> "1"

# [('xkb', 'us+alt-intl'), ('xkb', 'de')] -> linhas "us+alt-intl" / "de"
mapfile -t layouts < <(
  printf '%s\n' "$sources" |
    tr -d "[]()'" |
    tr ',' '\n' |
    sed 's/^ *//; s/ *$//' |
    grep -vE '^$|^xkb$'
)

n=${#layouts[@]}
[ "$n" -lt 2 ] && exit 0 # um layout só: não há o que alternar

next=$(((current + 1) % n))
gsettings set org.gnome.desktop.input-sources current "$next"

# "us+alt-intl" -> "us (intl)"; "de" -> "de"
name=${layouts[$next]}
layout=${name%%+*}
variant=$([ "$name" = "$layout" ] && echo "" || echo "${name#*+}")
label=$([ -n "$variant" ] && echo "$layout ($variant)" || echo "$layout")

notify-send -a Teclado -i input-keyboard -t 1500 "Layout: $label"

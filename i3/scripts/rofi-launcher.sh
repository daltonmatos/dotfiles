#!/bin/sh
# Launchers do rofi do dotfiles:
#   apps    (super+r)    = entradas .desktop (sistema, flatpak, snap), com ícones;
#   windows (super+space) = janelas do i3 (lista larga, `listpick-wide.rasi`);
#   emoji   (super+shift+semicolon) = picker de emoji (script `super-menu/emoji.sh`);
#   wifi    (super+shift+w)        = submenu de Wifi (script `super-menu/wifi.sh`).
# Fica em script porque o parser de config do i3 trata aspas no meio do comando
# como fim do token do `exec` (e o `i3 -C` não pega isso, só no reload) — e o
# `-theme-str` tem aspas e `{}`/`[]` que quebrariam o bind direto.
#
# A cor de destaque (`ac`) acompanha o look atual, igual o powermenu: lemos
# `wm.client.focused.color.border` via `xrescat` (a mesma chave do underline do
# workspace focado na polybar) e sobrescrevemos via `-theme-str` (o rofi não lê
# Xresources). Fallback: o amarelo do look padrão, o mesmo da polybar.
#
# Uso: rofi-launcher.sh [apps|windows|emoji|wifi]   (default: apps)

ACCENT=$(xrescat wm.client.focused.color.border '#fba922' 2>/dev/null)
ACCENT=${ACCENT:-#fba922}

case "${1:-apps}" in
  apps)
    exec rofi -show drun -show-icons \
      -theme ~/.i3/rofi/dialogs/launcher.rasi \
      -theme-str "* { ac: ${ACCENT}; }"
    ;;
  windows)
    # Dois modos: `window` (o picker de janelas) + `menu` (script hierárquico);
    # digitar `>` (`greater`) alterna para o menu na mesma janela/campo.
    exec rofi \
      -modes "window,menu:$HOME/.i3/scripts/super-menu/menu.sh" \
      -show window \
      -kb-mode-next "Control+Tab,greater" \
      -theme ~/.i3/rofi/dialogs/listpick-wide.rasi \
      -theme-str "* { ac: ${ACCENT}; }"
    ;;
  emoji)
    exec rofi \
      -modi "emoji:$HOME/.i3/scripts/super-menu/emoji.sh" \
      -show emoji \
      -theme ~/.i3/rofi/dialogs/listpick-wide.rasi \
      -theme-str "* { ac: ${ACCENT}; }"
    ;;
  wifi)
    exec rofi \
      -modi "wifi:$HOME/.i3/scripts/super-menu/wifi.sh" \
      -show wifi \
      -theme ~/.i3/rofi/dialogs/listpick-wide.rasi \
      -theme-str "* { ac: ${ACCENT}; }"
    ;;
  *)
    echo "uso: $0 [apps|windows|emoji|wifi]" >&2
    exit 2
    ;;
esac

#!/bin/sh
# Brilho do painel interno (intel_backlight) para a polybar.
#
# - tampa fechada: sai com linha vazia (o módulo some, mesmo padrão do
#   netskope-mitm-status.sh);
# - tampa aberta: imprime ícone + porcentagem (0%–100%);
# - scroll-up/scroll-down: sobe/desce 10% (clamp em 0–100).
#
# A escrita vai pelo systemd-logind (`SetBrightness`), que funciona no usuário
# sem sudo nem ferramenta extra (xbacklight/brightnessctl).
#
# Uso: brightness.sh [show|inc|dec]   (default: show)

PASSO=10
ICONE='󰃠'

# Primeiro backlight disponível (prefere intel_backlight).
BACKLIGHT_DIR=
if [ -d /sys/class/backlight/intel_backlight ]; then
  BACKLIGHT_DIR=/sys/class/backlight/intel_backlight
else
  for d in /sys/class/backlight/*; do
    [ -d "$d" ] || continue
    BACKLIGHT_DIR=$d
    break
  done
fi
[ -n "$BACKLIGHT_DIR" ] || { printf '\n'; exit 0; }

DEVICE=$(basename "$BACKLIGHT_DIR")
MAX=$(cat "$BACKLIGHT_DIR/max_brightness" 2>/dev/null)
CUR=$(cat "$BACKLIGHT_DIR/brightness" 2>/dev/null)
case "$MAX$CUR" in
  ''|*[!0-9]*) printf '\n'; exit 0 ;;
esac
[ "$MAX" -gt 0 ] || { printf '\n'; exit 0; }

# Qualquer botão de tampa fechado esconde o módulo.
tampa_fechada() {
  for f in /proc/acpi/button/lid/*/state; do
    [ -r "$f" ] || continue
    grep -q closed "$f" && return 0
  done
  return 1
}

# Mesma função de logind que o restante do sistema usa para o backlight.
set_brightness() {
  busctl call org.freedesktop.login1 \
    /org/freedesktop/login1/session/auto \
    org.freedesktop.login1.Session \
    SetBrightness ssu backlight "$DEVICE" "$1" >/dev/null 2>&1
}

pct=$(( (CUR * 100 + MAX / 2) / MAX ))

case "${1:-show}" in
  show)
    if tampa_fechada; then
      printf '\n'
      exit 0
    fi
    printf '%s %s%%\n' "$ICONE" "$pct"
    ;;
  inc|dec)
    tampa_fechada && exit 0
    if [ "$1" = inc ]; then
      novo=$(( pct + PASSO ))
      [ "$novo" -gt 100 ] && novo=100
    else
      novo=$(( pct - PASSO ))
      [ "$novo" -lt 0 ] && novo=0
    fi
    set_brightness $(( MAX * novo / 100 ))
    ;;
  *)
    echo "uso: $0 [show|inc|dec]" >&2
    exit 2
    ;;
esac

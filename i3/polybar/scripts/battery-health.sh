#!/usr/bin/env zsh
# Saúde da bateria (% da capacidade original), mostrada ao lado do módulo de
# bateria. Só aparece fora da tomada.
#
# A cor da underline segue o estado da bateria, pra os dois blocos lerem como um
# só:
#   - "cheia" (status Full ou capacidade 100) -> cor de "ok" (verde)
#   - descarregando -> a mesma do module/battery (format-discharging-underline)
# As duas cores chegam como argumento, vindas do [colors] do config.
#
# BATT_PATH / AC_PATH permitem testar com um sysfs falso.
BATTERY=${BATT_PATH:-/sys/class/power_supply/BAT0}
AC=${AC_PATH:-/sys/class/power_supply/AC}

# as cores vêm do Xresources (chaves polybar.*, as mesmas que o config da
# polybar referencia com ${xrdb:...}) — a polybar não expande referências dentro
# do `exec`, então o script lê pelo xrescat
FULL_COLOR=${1:-$(xrescat polybar.ok 2>/dev/null)}
DISCHARGING_COLOR=${2:-$(xrescat polybar.foreground 2>/dev/null)}
LOW_COLOR=${3:-$(xrescat polybar.alert 2>/dev/null)}
LOW_AT=$(xrescat battery.low-at 2>/dev/null)
LOW_AT=${LOW_AT:-25}
FULL_COLOR=${FULL_COLOR:-#00FF00}
DISCHARGING_COLOR=${DISCHARGING_COLOR:-#CACACA}
LOW_COLOR=${LOW_COLOR:-#EF5350}

CURRENT_HEALTH=$(( ($(cat $BATTERY/charge_full) * 100) / $(cat $BATTERY/charge_full_design) ))

while true; do
  if [ "$(cat $AC/online)" -ne 1 ]; then
    capacity=$(cat $BATTERY/capacity 2>/dev/null || echo 0)
    batt_status=$(cat $BATTERY/status 2>/dev/null || echo Unknown)
    if [ "$batt_status" = "Full" ] || [ "$capacity" -ge 100 ]; then
      underline=$FULL_COLOR
    elif [ "$capacity" -le "$LOW_AT" ]; then
      # mesmo limite do module/battery (low-at): a linha acompanha o vermelho
      underline=$LOW_COLOR
    else
      underline=$DISCHARGING_COLOR
    fi
    echo "%{+u}%{u${underline}}  ${CURRENT_HEALTH} %{u-}%{-u}"
  else
    echo ""
  fi
  sleep 0.5
done

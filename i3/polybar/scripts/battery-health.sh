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

# as cores vêm do [colors] do config da polybar, pra não existir hex duplicado
# (a polybar NÃO expande ${colors.*} dentro do `exec`, então lemos o arquivo)
CONFIG=${POLYBAR_CONFIG:-$HOME/.i3/polybar/config}
cor() { sed -n "s/^$1 = \(#[0-9A-Fa-f]\{6\}\).*/\1/p" "$CONFIG" | head -1 }
FULL_COLOR=${1:-$(cor ok)}
DISCHARGING_COLOR=${2:-$(cor foreground)}
FULL_COLOR=${FULL_COLOR:-#00FF00}
DISCHARGING_COLOR=${DISCHARGING_COLOR:-#CACACA}

CURRENT_HEALTH=$(( ($(cat $BATTERY/charge_full) * 100) / $(cat $BATTERY/charge_full_design) ))

while true; do
  if [ "$(cat $AC/online)" -ne 1 ]; then
    capacity=$(cat $BATTERY/capacity 2>/dev/null || echo 0)
    batt_status=$(cat $BATTERY/status 2>/dev/null || echo Unknown)
    if [ "$batt_status" = "Full" ] || [ "$capacity" -ge 100 ]; then
      underline=$FULL_COLOR
    else
      underline=$DISCHARGING_COLOR
    fi
    echo "%{+u}%{u${underline}}  ${CURRENT_HEALTH} %{u-}%{-u}"
  else
    echo ""
  fi
  sleep 0.5
done

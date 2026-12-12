#!/bin/bash

#set +x
DEVICE_NAME=${1:-}
ICON_PAIRED=${2:-}
ICON_NOT_PAIRED=${3:-ﳌ}
# 4o argumento (opcional): glifo de "carregando". O solaar só informa isso
# para mouse Logitech (`BatteryStatus.CHARGING`).
ICON_CHARGING=${4:-}

BAT_PERCENTAGE=""
SHOW_BATT=""
charging=""
BATT_PREFIX=""

# solaar show 1
# mostra detalhes do M720, incluindo valor correto para bateria.

bluetooth_print() {
  if [ "$(systemctl is-active "bluetooth.service")" = "active" ]; then
    device_paired=$(bluetoothctl devices | grep -E "${DEVICE_NAME}" | grep Device | cut -d ' ' -f 2)
    if [ -n "${device_paired}" ]; then
      device_info=$(bluetoothctl info "${device_paired}")
      upower_object="$(echo ${device_paired} | tr ':' '_')"
      device_alias=$(echo "$device_info" | grep "Alias" | cut -d ' ' -f 2-)

      if [ -n "${SHOW_BATT}" ]; then
        batt=""
        if is_logitech_mouse "${device_alias}"; then
          SOLAAR_OUT=$(solaar show 2>/dev/null)
          if [ $? -eq 0 ]; then
            batt=$(echo "${SOLAAR_OUT}" | grep -ioE "battery:\s+[0-9]+" | tail -1 | grep -oE "[0-9]+" | head -1)
            # solaar imprime "Battery: 90%, BatteryStatus.DISCHARGING."
            echo "${SOLAAR_OUT}" |
              grep -qiE 'BatteryStatus\.(CHARGING|RECHARGING)' && charging="yes"
          fi
        else
          # o BlueZ publica a bateria no `bluetoothctl info` (BLE/headset); o
          # `pactl` só responde quando o aparelho é sink do PipeWire
          batt=$(echo "${device_info}" |
            sed -n 's/.*Battery Percentage: 0x[0-9a-fA-F]* (\([0-9]\{1,3\}\)).*/\1/p')
          [ -z "${batt}" ] &&
            batt=$(pactl list 2>/dev/null | grep -i battery | grep -oE "[0-9]+" | head -1)
        fi
        # sem leitura de bateria não imprime nada (antes saía um "%" solto)
        if [ -n "${batt}" ]; then
          BAT_PERCENTAGE=" ${batt}%"
          # o raio fica entre o ícone do aparelho e o nível de bateria
          [ -n "${charging}" ] && [ -n "${ICON_CHARGING}" ] &&
            BATT_PREFIX=" ${ICON_CHARGING}"   # espaço pra não colar no ícone
        fi
      fi

      if echo "$device_info" | grep -q "Connected: yes"; then
        # o \n no fim importa: sem ele a polybar não desenha a linha quando o
        # módulo tem só o ícone (nada de porcentagem de bateria depois)
        printf '%s\n' "${ICON_PAIRED}${BATT_PREFIX}${BAT_PERCENTAGE}"
      else
        echo "${ICON_NOT_PAIRED}"
      fi

    else
      echo "${ICON_NOT_PAIRED}"
    fi
  fi
}

is_logitech_mouse() {

  echo ${1} | grep -E "M720|MX" >/dev/null
  return $?

}

main() {
  for opt in "$@"; do
    case "${opt}" in
    --show-battery)
      SHOW_BATT="yes"
      ;;
      #   icon-on) ICON_PAIRED=${opt}
      #      ;;
      #    icon-off) ICON_NOT_PAIRED=${opt}
      #      ;;
      #    device-name) DEVICE_NAME=${opt}
      #      ;;
    esac
  done
  bluetooth_print
}

main "$@"

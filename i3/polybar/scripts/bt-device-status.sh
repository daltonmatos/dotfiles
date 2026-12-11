#!/bin/bash

#set +x
DEVICE_NAME=${1:-}
ICON_PAIRED=${2:-}
ICON_NOT_PAIRED=${3:-ﳌ}

BAT_PERCENTAGE=""
SHOW_BATT=""

# solaar show 1
# mostra detalhes do M720, incluindo valor correto para bateria.

bluetooth_print() {
  if [ "$(systemctl is-active "bluetooth.service")" = "active" ]; then
    device_paired=$(bluetoothctl devices | grep -E "${DEVICE_NAME}" | grep Device | cut -d ' ' -f 2)
    if [ -n "${device_paired}" ]; then
      device_info=$(bluetoothctl info "${device_paired}")
      upower_object="$(echo ${device_paired} | tr ':' '_')"
      device_alias=$(echo "$device_info" | grep "Alias" | cut -d ' ' -f 2-)

      if [ ! -z ${SHOW_BATT} ]; then
        if is_logitech_mouse ${device_alias}; then
          SOLAAR_OUT=$(solaar show 2>/dev/null)
          SOLAAR_OK=$?
          if [ ${SOLAAR_OK} -eq 1 ]; then
            BAT_PERCENTAGE=" "
          else
            BAT_PERCENTAGE=" $(echo ${SOLAAR_OUT} | grep -ioE "battery:\s+[0-9]+" | tail -1 | grep -oE "[0-9]+" | head -1)%%"
          fi
        else
          BAT_PERCENTAGE=" $(pactl list | grep battery | grep -oE "[0-9]+")%%"
        fi
      fi

      if echo "$device_info" | grep -q "Connected: yes"; then
        # o \n no fim importa: sem ele a polybar não desenha a linha quando o
        # módulo tem só o ícone (nada de porcentagem de bateria depois)
        printf "${ICON_PAIRED}${BAT_PERCENTAGE}\n"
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

#!/bin/bash
# Módulo de um dispositivo Bluetooth (custom/script).
#
# Uso: bt-device-status.sh <papel> [icone_conectado] [icone_desconectado] [icone_carregando] [--show-battery]
#
# O `<papel>` (headset/mouse/keyboard) resolve o padrão no `bt-lib.sh`:
# env `BT_<PAPEL>` > chave `bt.<papel>` do Xresources > default do script.
# Os ícones continuam sendo argumentos de cada módulo (um script só para os 3
# blocos da barra). Sem device casando ou desconectado, mostra o ícone cortado.

#set +x
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$SCRIPT_DIR/bt-lib.sh"

ROLE=${1:-}
ICON_PAIRED=${2:-󰋋}
ICON_NOT_PAIRED=${3:-󰟎}
# 4o argumento (opcional): glifo de "carregando". O UPower `state: charging`
# (ou o solaar, como último recurso) informa isso.
ICON_CHARGING=${4:-}

BAT_PERCENTAGE=""
SHOW_BATT=""
charging=""
BATT_PREFIX=""

bluetooth_print() {
  bt_resolve "$ROLE" || {
    printf '\n'
    return
  }
  [ -n "$BT_PATTERN" ] || {
    printf '\n'
    return
  }

  if [ "$(systemctl is-active bluetooth.service 2>/dev/null)" != active ]; then
    # linha vazia (com \n): a polybar só atualiza o label quando o script imprime
    printf '\n'
    return
  fi

  if ! bt_lookup "$BT_PATTERN"; then
    echo "${ICON_NOT_PAIRED}"
    return
  fi

  if bt_is_connected "$BT_MAC"; then
    if [ -n "${SHOW_BATT}" ]; then
      if bt_battery "$BT_MAC" "$BT_ALIAS" yes; then
        BAT_PERCENTAGE=" ${BT_BATT_PCT}%"
        # o raio fica entre o ícone do aparelho e o nível de bateria
        [ "$BT_CHARGING" = yes ] && [ -n "${ICON_CHARGING}" ] &&
          BATT_PREFIX=" ${ICON_CHARGING}"
      fi
    fi
    # o \n no fim importa: sem ele a polybar não desenha a linha quando o
    # módulo tem só o ícone (nada de porcentagem de bateria depois)
    printf '%s\n' "${ICON_PAIRED}${BATT_PREFIX}${BAT_PERCENTAGE}"
  else
    echo "${ICON_NOT_PAIRED}"
  fi
}

main() {
  for opt in "$@"; do
    case "${opt}" in
    --show-battery)
      SHOW_BATT="yes"
      ;;
    esac
  done
  bluetooth_print
}

main "$@"

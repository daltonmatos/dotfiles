#!/bin/sh
# Submenu de Bluetooth do super menu (`super-menu/menu.sh`), modo script do rofi.
#
# Substitui o antigo `rofi-bluetooth.sh` (do `super+shift+b`, removido em
# 2026-12-28) dentro da mesma janela/campo do rofi: dispositivos, Power, Scan, Pairable,
# Discoverable; e por dispositivo Connected/Paired/Trusted. Exit é o Escape do
# próprio rofi; voltar um nível é Ctrl+Backspace (kb-custom-1).
# O caminho/ação viaja no `\0info` (`bt:...`) e é despachado pelo menu.sh,
# que executa este script; tudo que é comando externo vai para /dev/null (o
# stdout daqui é só o protocolo do rofi).
#
# Uso: chamado pelo menu.sh (lê ROFI_INFO/ROFI_RETV do ambiente).

FOREGROUND=$(xrescat polybar.foreground '#CACACA' 2>/dev/null)
FOREGROUND=${FOREGROUND:-#CACACA}

# --- status/consultas ---

power_on() {
  bluetoothctl show 2>/dev/null | grep -q "Powered: yes"
}

scan_on() {
  bluetoothctl show 2>/dev/null | grep -q "Discovering: yes"
}

pairable_on() {
  bluetoothctl show 2>/dev/null | grep -q "Pairable: yes"
}

discoverable_on() {
  bluetoothctl show 2>/dev/null | grep -q "Discoverable: yes"
}

device_connected() {
  bluetoothctl info "$1" 2>/dev/null | grep -q "Connected: yes"
}

device_paired() {
  bluetoothctl info "$1" 2>/dev/null | grep -q "Paired: yes"
}

device_trusted() {
  bluetoothctl info "$1" 2>/dev/null | grep -q "Trusted: yes"
}

# --- ações ---

toggle_power() {
  if power_on; then
    bluetoothctl power off >/dev/null 2>&1
  else
    if rfkill list bluetooth 2>/dev/null | grep -q 'blocked: yes'; then
      rfkill unblock bluetooth >/dev/null 2>&1 && sleep 3
    fi
    bluetoothctl power on >/dev/null 2>&1
  fi
}

toggle_scan() {
  if scan_on; then
    pids=$(pgrep -f "bluetoothctl scan on" 2>/dev/null)
    [ -n "$pids" ] && kill $pids 2>/dev/null
    bluetoothctl scan off >/dev/null 2>&1
  else
    bluetoothctl scan on >/dev/null 2>&1 &
    sleep 5
  fi
}

toggle_pairable() {
  if pairable_on; then
    bluetoothctl pairable off >/dev/null 2>&1
  else
    bluetoothctl pairable on >/dev/null 2>&1
  fi
}

toggle_discoverable() {
  if discoverable_on; then
    bluetoothctl discoverable off >/dev/null 2>&1
  else
    bluetoothctl discoverable on >/dev/null 2>&1
  fi
}

toggle_connection() {
  if device_connected "$1"; then
    bluetoothctl disconnect "$1" >/dev/null 2>&1
  else
    bluetoothctl connect "$1" >/dev/null 2>&1
  fi
}

toggle_paired() {
  if device_paired "$1"; then
    bluetoothctl remove "$1" >/dev/null 2>&1
  else
    bluetoothctl pair "$1" >/dev/null 2>&1
  fi
}

toggle_trust() {
  if device_trusted "$1"; then
    bluetoothctl untrust "$1" >/dev/null 2>&1
  else
    bluetoothctl trust "$1" >/dev/null 2>&1
  fi
}

# Escapa texto para o Pango markup das linhas (`markup-rows`).
escapa_markup() {
  printf '%s' "$1" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'
}

titulo() {
  printf '\0message\037<span foreground="%s">%s</span>\n' "$FOREGROUND" "$1"
}

# Três ícones de estado do dispositivo (Connected, Paired, Trusted), com
# variante yes/no cada um:
#   Connected  󰂱 (on) / 󰂲 (off)      Paired  󰌷 / 󰌸      Trusted  󰌾 / 󰌿
# (md-bluetooth-connected/disabled, md-link/link-off, md-lock/lock-open —
# todos do mesmo conjunto Material, com largura/avanço parecidos)
icones_dispositivo() {
  info=$(bluetoothctl info "$1" 2>/dev/null)
  case "$info" in *"Connected: yes"*) icone_conn='󰂱' ;; *) icone_conn='󰂲' ;; esac
  case "$info" in *"Paired: yes"*)    icone_pair='󰌷' ;; *) icone_pair='󰌸' ;; esac
  case "$info" in *"Trusted: yes"*)   icone_trust='󰌾' ;; *) icone_trust='󰌿' ;; esac
  printf '%s %s %s' "$icone_conn" "$icone_pair" "$icone_trust"
}

# --- menus ---

menu_bluetooth() {
  printf '\0prompt\037Bluetooth\n'
  titulo 'Menu &gt; Bluetooth'
  printf '\0data\037bt:menu\n'
  printf '\0use-hot-keys\037true\n'
  printf '\0keep-selection\037true\n'
  printf '\0new-selection\0370\n'
  printf '\0no-custom\037true\n'
  printf '\0markup-rows\037true\n'

  # Opções de comando (Power/Scan/Pairable/Discoverable) comentadas por
  # enquanto — pedido do Dalton (2026-12-16): manter só a lista de
  # dispositivos no menu principal.
  # if ! power_on; then
  #   printf 'Power: off\0meta\037power energia\037info\037bt:power\n'
  #   printf '%s\0nonselectable\037true\n' '---------'
  #   printf '  Voltar\0meta\037voltar back\037info\037root\n'
  #   return
  # fi

  bluetoothctl devices 2>/dev/null | grep '^Device ' | while IFS= read -r linha; do
    mac=${linha#Device }
    mac=${mac%% *}
    nome=${linha#Device $mac }
    [ -n "$mac" ] || continue
    icones=$(icones_dispositivo "$mac")
    nome_esc=$(escapa_markup "$nome")
    printf '<span font_size="14pt"></span>  %-18s  <span font_size="14pt">%s</span>\0meta\037%s %s\037info\037bt:dev:%s\n' \
      "$nome_esc" "$icones" "$nome" "$mac" "$mac"
  done

  # Opções de comando comentadas por enquanto (ver bloco acima):
  # printf '%s\0nonselectable\037true\n' '---------'
  # printf 'Power: on\0meta\037power energia\037info\037bt:power\n'
  # if scan_on; then scan="Scan: on"; else scan="Scan: off"; fi
  # printf '%s\0meta\037scan procurar\037info\037bt:scan\n' "$scan"
  # if pairable_on; then pairable="Pairable: on"; else pairable="Pairable: off"; fi
  # printf '%s\0meta\037pairable parear\037info\037bt:pairable\n' "$pairable"
  # if discoverable_on; then discoverable="Discoverable: on"; else discoverable="Discoverable: off"; fi
  # printf '%s\0meta\037discoverable descobrir\037info\037bt:discoverable\n' "$discoverable"
}

menu_device() {
  mac=$1
  nome=$(bluetoothctl info "$mac" 2>/dev/null | sed -n 's/^[[:space:]]*Alias: //p' | head -n 1)
  [ -n "$nome" ] || nome=$(bluetoothctl devices 2>/dev/null | grep -F "$mac" | head -n 1 | cut -d' ' -f3-)
  [ -n "$nome" ] || nome=$mac

  printf '\0prompt\037%s\n' "$nome"
  nome_titulo=$(escapa_markup "$nome")
  titulo "Menu &gt; Bluetooth &gt; ${nome_titulo}"
  printf '\0data\037bt:dev:%s\n' "$mac"
  printf '\0use-hot-keys\037true\n'
  printf '\0keep-selection\037true\n'
  printf '\0new-selection\0370\n'
  printf '\0no-custom\037true\n'
  printf '\0markup-rows\037true\n'

  if device_connected "$mac"; then conn="Connected: yes"; else conn="Connected: no"; fi
  printf '%s\0meta\037connected conectar desconectar\037info\037bt:conn:%s\n' "$conn" "$mac"
  if device_paired "$mac"; then paired="Paired: yes"; else paired="Paired: no"; fi
  printf '%s\0meta\037paired parear\037info\037bt:pair:%s\n' "$paired" "$mac"
  if device_trusted "$mac"; then trusted="Trusted: yes"; else trusted="Trusted: no"; fi
  printf '%s\0meta\037trusted confiar\037info\037bt:trust:%s\n' "$trusted" "$mac"
}

# --- despacho da ação (ROFI_INFO) ---

if [ "${ROFI_RETV:-0}" = 10 ]; then
  menu_bluetooth
  exit 0
fi

info=${ROFI_INFO:-}
nivel=menu

case "$info" in
  ""|bt:menu)
    ;;
  bt:power)
    toggle_power
    ;;
  bt:scan)
    toggle_scan
    ;;
  bt:pairable)
    toggle_pairable
    ;;
  bt:discoverable)
    toggle_discoverable
    ;;
  bt:dev:*)
    mac=${info#bt:dev:}
    nivel=dev
    ;;
  bt:conn:*)
    mac=${info#bt:conn:}
    toggle_connection "$mac"
    nivel=dev
    ;;
  bt:pair:*)
    mac=${info#bt:pair:}
    toggle_paired "$mac"
    nivel=dev
    ;;
  bt:trust:*)
    mac=${info#bt:trust:}
    toggle_trust "$mac"
    nivel=dev
    ;;
  *)
    ;;
esac

if [ "$nivel" = dev ]; then
  menu_device "$mac"
else
  menu_bluetooth
fi

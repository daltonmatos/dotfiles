#!/bin/sh
# Submenu de Áudio do super menu (`super-menu/menu.sh`), modo script do rofi.
#
# MVP: Saída (troca default sink e move streams), Entrada (troca default source
# e move source-outputs; esconde .monitor), volume de saída/entrada (+/-5%) e
# mudo de saída/entrada no menu principal. Tudo via `pactl` (PipeWire-Pulse).
# O caminho/ação viaja no `\0info` (`audio:...`); stdout é só o protocolo do rofi.
#
# Uso: chamado pelo menu.sh (lê ROFI_INFO/ROFI_RETV do ambiente).

ACCENT=$(xrescat wm.client.focused.color.border '#fba922' 2>/dev/null)
ACCENT=${ACCENT:-#fba922}
FOREGROUND=$(xrescat polybar.foreground '#CACACA' 2>/dev/null)
FOREGROUND=${FOREGROUND:-#CACACA}

escapa_markup() {
  printf '%s' "$1" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'
}

titulo() {
  printf '\0message\037<span foreground="%s">%s</span>\n' "$FOREGROUND" "$1"
}

default_sink() {
  valor=$(pactl get-default-sink 2>/dev/null)
  printf '%s' "${valor:-@DEFAULT_SINK@}"
}

default_source() {
  valor=$(pactl get-default-source 2>/dev/null)
  printf '%s' "${valor:-@DEFAULT_SOURCE@}"
}

# volume (0-100) e mudo do default, via JSON do pactl (jq já está no setup)
sink_volume() {
  pactl -f json list sinks 2>/dev/null |
    jq -r --arg n "$(default_sink)" '
      .[] | select(.name == $n) |
      ((.volume // {}) | to_entries | .[0].value.value_percent // "0%")' |
    head -n 1 | tr -dc '0-9'
}

source_volume() {
  pactl -f json list sources 2>/dev/null |
    jq -r --arg n "$(default_source)" '
      .[] | select(.name == $n) |
      ((.volume // {}) | to_entries | .[0].value.value_percent // "0%")' |
    head -n 1 | tr -dc '0-9'
}

sink_mute() {
  pactl -f json list sinks 2>/dev/null |
    jq -r --arg n "$(default_sink)" '.[] | select(.name == $n) | .mute' |
    head -n 1
}

source_mute() {
  pactl -f json list sources 2>/dev/null |
    jq -r --arg n "$(default_source)" '.[] | select(.name == $n) | .mute' |
    head -n 1
}

sim_nao() {
  case "$1" in true) printf 'on' ;; *) printf 'off' ;; esac
}

# Ícone do mute segue o estado: saída  (som) / 󰝟 (mudo),
# entrada  (mic) /  (mic mudo).
icone_mudo_saida() {
  case "$(sink_mute)" in true) printf '󰝟' ;; *) printf '' ;; esac
}

icone_mudo_entrada() {
  case "$(source_mute)" in true) printf '' ;; *) printf '' ;; esac
}

ajusta_volume() {
  tipo=$1
  delta=$2
  if [ "$tipo" = sink ]; then
    alvo=$(default_sink)
    atual=$(sink_volume)
  else
    alvo=$(default_source)
    atual=$(source_volume)
  fi
  case "$atual" in ''|*[!0-9]*) atual=0 ;; esac
  novo=$((atual + delta))
  [ "$novo" -gt 100 ] && novo=100
  [ "$novo" -lt 0 ] && novo=0
  if [ "$tipo" = sink ]; then
    pactl set-sink-volume "$alvo" "${novo}%" >/dev/null 2>&1
  else
    pactl set-source-volume "$alvo" "${novo}%" >/dev/null 2>&1
  fi
}

seleciona_saida() {
  alvo=$1
  [ -n "$alvo" ] || return
  pactl set-default-sink "$alvo" >/dev/null 2>&1
  pactl list short sink-inputs 2>/dev/null | while read -r id _; do
    [ -n "$id" ] && pactl move-sink-input "$id" "$alvo" >/dev/null 2>&1
  done
}

seleciona_entrada() {
  alvo=$1
  [ -n "$alvo" ] || return
  pactl set-default-source "$alvo" >/dev/null 2>&1
  pactl list short source-outputs 2>/dev/null | while read -r id _; do
    [ -n "$id" ] && pactl move-source-output "$id" "$alvo" >/dev/null 2>&1
  done
}

# --- menus ---

menu_audio() {
  alvo=${1:-0}
  printf '\0prompt\037Audio\n'
  titulo 'Menu &gt; Audio'
  printf '\0data\037audio:menu\n'
  printf '\0use-hot-keys\037true\n'
  printf '\0no-custom\037true\n'
  printf '\0markup-rows\037true\n'
  printf '\0keep-selection\037true\n'
  printf '\0new-selection\037%s\n' "$alvo"

  printf '<span font_size="14pt"></span>  Saída\0meta\037saida output alto-falante fone\037info\037audio:out\n'
  printf '<span font_size="14pt"></span>  Entrada\0meta\037entrada input microfone mic\037info\037audio:in\n'
  printf '<span font_size="14pt"></span>  Volume da saída: %s%%\0meta\037volume som saida output\037info\037audio:vol-out\n' "$(sink_volume)"
  printf '<span font_size="14pt"></span>  Volume da entrada: %s%%\0meta\037volume som entrada input\037info\037audio:vol-in\n' "$(source_volume)"
}

menu_saidas() {
  atual=$(default_sink)
  printf '\0prompt\037Audio > Saída\n'
  titulo 'Menu &gt; Audio &gt; Saída'
  printf '\0data\037audio:out\n'
  printf '\0use-hot-keys\037true\n'
  printf '\0keep-selection\037true\n'
  [ "${1:-}" = keep ] || printf '\0new-selection\0370\n'
  printf '\0no-custom\037true\n'
  printf '\0markup-rows\037true\n'

  pactl -f json list sinks 2>/dev/null |
    jq -r '.[] | [(.name // ""),
                   (.description // .properties["device.description"] // .name // ""),
                   ((.volume // {}) | to_entries | .[0].value.value_percent // "0%")] | join("|")' |
    while IFS='|' read -r nome descricao volume; do
      [ -n "$nome" ] || continue
      desc_esc=$(escapa_markup "$descricao")
      if [ "$nome" = "$atual" ]; then
        printf '<span foreground="%s">●</span>  %s  (%s)\0meta\037%s %s\037info\037audio:sink:%s\n' \
          "$ACCENT" "$desc_esc" "$volume" "$descricao" "$nome" "$nome"
      else
        printf '   %s  (%s)\0meta\037%s %s\037info\037audio:sink:%s\n' \
          "$desc_esc" "$volume" "$descricao" "$nome" "$nome"
      fi
    done

}

menu_entradas() {
  atual=$(default_source)
  printf '\0prompt\037Audio > Entrada\n'
  titulo 'Menu &gt; Audio &gt; Entrada'
  printf '\0data\037audio:in\n'
  printf '\0use-hot-keys\037true\n'
  printf '\0keep-selection\037true\n'
  [ "${1:-}" = keep ] || printf '\0new-selection\0370\n'
  printf '\0no-custom\037true\n'
  printf '\0markup-rows\037true\n'

  pactl -f json list sources 2>/dev/null |
    jq -r '.[] | select((.name // "") | endswith(".monitor") | not) |
           [(.name // ""),
            (.description // .properties["device.description"] // .name // ""),
            ((.volume // {}) | to_entries | .[0].value.value_percent // "0%")] | join("|")' |
    while IFS='|' read -r nome descricao volume; do
      [ -n "$nome" ] || continue
      desc_esc=$(escapa_markup "$descricao")
      if [ "$nome" = "$atual" ]; then
        printf '<span foreground="%s">●</span>  %s  (%s)\0meta\037%s %s\037info\037audio:source:%s\n' \
          "$ACCENT" "$desc_esc" "$volume" "$descricao" "$nome" "$nome"
      else
        printf '   %s  (%s)\0meta\037%s %s\037info\037audio:source:%s\n' \
          "$desc_esc" "$volume" "$descricao" "$nome" "$nome"
      fi
    done

}

menu_volume() {
  tipo=$1
  printf '\0markup-rows\037true\n'
  printf '\0use-hot-keys\037true\n'
  printf '\0keep-selection\037true\n'
  [ "${2:-}" = keep ] || printf '\0new-selection\0370\n'
  if [ "$tipo" = sink ]; then
    atual=$(sink_volume)
    printf '\0prompt\037Audio > Volume da saída\n'
    titulo "Menu &gt; Audio &gt; Volume da saída · Volume atual: <b>${atual}%</b>"
    printf '\0data\037audio:vol-out\n'
    printf '\0no-custom\037true\n'
    printf 'Aumentar 5%%\0meta\037aumentar mais volume\037info\037audio:vol-out-up\n'
    printf 'Diminuir 5%%\0meta\037diminuir menos volume\037info\037audio:vol-out-down\n'
    printf '<span font_size="14pt">%s</span>  Mudo da saída: %s\0meta\037mudo mute saida output\037info\037audio:mute-out\n' "$(icone_mudo_saida)" "$(sim_nao "$(sink_mute)")"
  else
    atual=$(source_volume)
    printf '\0prompt\037Audio > Volume da entrada\n'
    titulo "Menu &gt; Audio &gt; Volume da entrada · Volume atual: <b>${atual}%</b>"
    printf '\0data\037audio:vol-in\n'
    printf '\0no-custom\037true\n'
    printf 'Aumentar 5%%\0meta\037aumentar mais volume\037info\037audio:vol-in-up\n'
    printf 'Diminuir 5%%\0meta\037diminuir menos volume\037info\037audio:vol-in-down\n'
    printf '<span font_size="14pt">%s</span>  Mudo da entrada: %s\0meta\037mudo mute entrada input\037info\037audio:mute-in\n' "$(icone_mudo_entrada)" "$(sim_nao "$(source_mute)")"
  fi
}

# --- despacho (ROFI_INFO) ---

if [ "${ROFI_RETV:-0}" = 10 ]; then
  case "${ROFI_DATA:-}" in
    audio:out) menu_audio 0 ;;
    audio:in) menu_audio 1 ;;
    audio:vol-out) menu_audio 2 ;;
    audio:vol-in) menu_audio 3 ;;
    *) menu_audio 0 ;;
  esac
  exit 0
fi

info=${ROFI_INFO:-}

case "$info" in
  ""|audio:menu)
    menu_audio 0
    ;;
  audio:out)
    menu_saidas
    ;;
  audio:in)
    menu_entradas
    ;;
  audio:vol-out)
    menu_volume sink
    ;;
  audio:vol-in)
    menu_volume source
    ;;
  audio:mute-out)
    pactl set-sink-mute @DEFAULT_SINK@ toggle >/dev/null 2>&1
    menu_volume sink keep
    ;;
  audio:mute-in)
    pactl set-source-mute @DEFAULT_SOURCE@ toggle >/dev/null 2>&1
    menu_volume source keep
    ;;
  audio:sink:*)
    seleciona_saida "${info#audio:sink:}"
    menu_saidas keep
    ;;
  audio:source:*)
    seleciona_entrada "${info#audio:source:}"
    menu_entradas keep
    ;;
  audio:vol-out-up)
    ajusta_volume sink 5
    menu_volume sink keep
    ;;
  audio:vol-out-down)
    ajusta_volume sink -5
    menu_volume sink keep
    ;;
  audio:vol-in-up)
    ajusta_volume source 5
    menu_volume source keep
    ;;
  audio:vol-in-down)
    ajusta_volume source -5
    menu_volume source keep
    ;;
  *)
    menu_audio
    ;;
esac

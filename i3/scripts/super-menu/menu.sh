#!/bin/sh
# Super menu hierárquico do rofi (primeiro nível + submenus; helpers em
# `i3/scripts/super-menu/`).
#
# Roda como modo script do rofi (`-modes "window,menu:..."` no super+space):
#   - começa em `root` (Áudio, Bluetooth, Wifi, Emoji, Vídeo);
#   - selecionar uma linha re-chama o script com `ROFI_RETV=1` e `ROFI_INFO`
#     (o `\0info` escondido da linha); imprimir lista nova atualiza a MESMA
#     janela/campo do rofi, imprimir nada fecha;
#   - `Ctrl+Backspace` (kb-custom-1 via `use-hot-keys`/`\0data`) sobe um nível.
#
# Uso: menu.sh [texto-selecionado]   (chamado pelo próprio rofi)

DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
FOREGROUND=$(xrescat polybar.foreground '#CACACA' 2>/dev/null)
FOREGROUND=${FOREGROUND:-#CACACA}
nivel=root
retv=${ROFI_RETV:-0}
volta=            # índice do item da raiz a destacar ao voltar de um submenu
volta_rotaciona=  # 1 = origem vai para o primeiro lugar (fallback do rofi)

# Emite a linha de um item da raiz (Áudio 0, Bluetooth 1, Wifi 2, Emoji 3,
# Vídeo 4). Usado na ordem normal e na ordem rotacionada do fallback.
item_root() {
  case "$1" in
    0) printf '  Audio\0meta\037audio áudio som\037info\037audio:menu\n' ;;
    1) printf '  Bluetooth\0meta\037bluetooth bt\037info\037bt:menu\n' ;;
    2) printf '  Wifi\0meta\037wifi wi-fi rede redes\037info\037wifi:menu\n' ;;
    3) printf '  Emoji\0meta\037emoji emojis smiley carinha\037info\037emoji:menu\n' ;;
    4) printf '  Vídeo\0meta\037video vídeo tela\037info\037video\n' ;;
  esac
}

if [ "$retv" = 10 ]; then
  # Ctrl+Backspace (kb-custom-1): sobe um nível. O estado atual vem no
  # ROFI_DATA (`\0data`); helpers só fazem o pai dentro do próprio domínio.
  # Ao voltar para a raiz, `volta` guarda o índice do domínio de origem para
  # re-selecionar o item de onde se entrou.
  #
  # Pegadinha do rofi 2.0.0: `keep-selection: true` precisa vir já na primeira
  # resposta do modo (por isso a raiz e todos os submenus mandam `true` e nunca
  # `false`; reset de seleção é via `new-selection: 0`), e `new-selection: N`
  # só vale se N couber na lista ANTERIOR (se não, fica no primeiro). Por isso
  # o Wifi manda a contagem de redes no `data`: com menos de 3 redes o índice 2
  # não caberia; nesse caso rotacionamos o Wifi para o primeiro lugar.
  case "${ROFI_DATA:-}" in
    audio:out|audio:in|audio:vol-out|audio:vol-in) exec "$DIR/audio.sh" ;;
    bt:dev:*) exec "$DIR/bluetooth.sh" ;;
    audio:menu) volta=0 ;;
    bt:menu) volta=1 ;;
    wifi:menu*)
      volta=2
      n=${ROFI_DATA#wifi:menu:}
      case "$n" in ''|*[!0-9]*) n=0 ;; esac
      [ "$n" -lt 3 ] && volta_rotaciona=1
      ;;
    emoji:menu) volta=3 ;;
    video)
      volta=4
      # o submenu de Vídeo tem 1 linha fixa; o índice 4 nunca caberia
      volta_rotaciona=1
      ;;
    *) nivel=root ;;
  esac
elif [ "$retv" = 1 ] && [ -n "${ROFI_INFO:-}" ]; then
  case "$ROFI_INFO" in
    bt:*)
      # Submenu de Bluetooth mora num script próprio na mesma pasta.
      exec "$DIR/bluetooth.sh"
      ;;
    audio:*)
      exec "$DIR/audio.sh"
      ;;
    emoji:*)
      exec "$DIR/emoji.sh"
      ;;
    wifi:*)
      exec "$DIR/wifi.sh"
      ;;
    root|video) nivel=$ROFI_INFO ;;
    *) exit 0 ;;
  esac
fi

case "$nivel" in
  root)
    printf '\0prompt\037Menu\n'
    printf '\0message\037<span foreground="%s">Menu</span>\n' "$FOREGROUND"
    printf '\0data\037root\n'
    printf '\0use-hot-keys\037true\n'
    printf '\0keep-selection\037true\n'
    if [ -n "$volta" ]; then
      if [ "$volta_rotaciona" = 1 ]; then
        printf '\0new-selection\0370\n'
      else
        printf '\0new-selection\037%s\n' "$volta"
      fi
    fi
    printf '\0no-custom\037true\n'
    if [ "$volta_rotaciona" = 1 ]; then
      item_root "$volta"
      for i in 0 1 2 3 4; do
        [ "$i" = "$volta" ] || item_root "$i"
      done
    else
      for i in 0 1 2 3 4; do item_root "$i"; done
    fi
    ;;
  video)
    printf '\0prompt\037Vídeo\n'
    printf '\0message\037<span foreground="%s">Menu &gt; Vídeo</span>\n' "$FOREGROUND"
    printf '\0data\037video\n'
    printf '\0use-hot-keys\037true\n'
    printf '\0keep-selection\037true\n'
    printf '\0new-selection\0370\n'
    printf 'Monitores (em breve)\0nonselectable\037true\n'
    ;;
esac

#!/bin/sh
# Submenu de Emoji do super menu (`super-menu/menu.sh`), modo script do rofi.
#
# Mostra a lista de emojis do IBus (descrição em pt-BR; a busca casa também as
# anotações em inglês e as versões sem acento; os shortcodes do Slack ficam
# visíveis e na busca — digitar `:tada` acha 🎉 sem casar com "levanTADA").
# Selecionar copia o emoji para o clipboard e fecha o rofi; o `Ctrl+Backspace`
# volta ao menu raiz (quem trata é o menu.sh, pelo ROFI_DATA `emoji:menu`).
#
# Também abre direto pelo `super+shift+semicolon` via `rofi-launcher.sh emoji`.
# A lista vem de um TSV em cache (~/.cache/super-menu/emoji.tsv) gerado pelo
# `emoji-data.py` a partir dos dicionários do IBus; se o dicionário do sistema
# mudar, o cache é refeito.
#
# Uso: chamado pelo menu.sh (lê ROFI_INFO/ROFI_RETV do ambiente) ou pelo rofi
# como modo `emoji:.../emoji.sh`.

DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
CACHE_DIR=${XDG_CACHE_HOME:-$HOME/.cache}/super-menu
CACHE=$CACHE_DIR/emoji.tsv
DICT_PT=/usr/share/ibus/dicts/emoji-pt.dict
DICT_EN=/usr/share/ibus/dicts/emoji-en.dict
SHORTCODES=$DIR/emoji-shortcodes.tsv

FOREGROUND=$(xrescat polybar.foreground '#CACACA' 2>/dev/null)
FOREGROUND=${FOREGROUND:-#CACACA}

titulo() {
  printf '\0message\037<span foreground="%s">%s</span>\n' "$FOREGROUND" "$1"
}

atualiza_cache() {
  mkdir -p "$CACHE_DIR" 2>/dev/null || return 1
  tmp=$CACHE.tmp.$$
  if python3 "$DIR/emoji-data.py" >"$tmp" 2>/dev/null && [ -s "$tmp" ]; then
    mv "$tmp" "$CACHE"
  else
    rm -f "$tmp"
    return 1
  fi
}

if [ ! -s "$CACHE" ] ||
  { [ -f "$DICT_PT" ] && [ "$DICT_PT" -nt "$CACHE" ]; } ||
  { [ -f "$DICT_EN" ] && [ "$DICT_EN" -nt "$CACHE" ]; } ||
  [ "$DIR/emoji-data.py" -nt "$CACHE" ] ||
  { [ -f "$SHORTCODES" ] && [ "$SHORTCODES" -nt "$CACHE" ]; }; then
  atualiza_cache || true
fi

# --- seleção: copia o emoji para o clipboard e fecha o rofi ---

if [ "${ROFI_RETV:-0}" = 1 ]; then
  case "${ROFI_INFO:-}" in
  emoji:pick:*)
    emoji=${ROFI_INFO#emoji:pick:}
    [ -n "$emoji" ] || exit 0
    printf '%s' "$emoji" | xclip -selection clipboard >/dev/null 2>&1
    exit 0
    ;;
  emoji:menu | "")
    ;;
  *)
    exit 0
    ;;
  esac
fi

# --- lista ---

printf '\0prompt\037Emoji\n'
titulo 'Menu &gt; Emoji'
printf '\0data\037emoji:menu\n'
printf '\0use-hot-keys\037true\n'
printf '\0keep-selection\037true\n'
printf '\0new-selection\0370\n'
printf '\0no-custom\037true\n'

if [ ! -s "$CACHE" ]; then
  printf 'Dados de emoji indisponíveis (python3/IBus?)\0nonselectable\037true\n'
  exit 0
fi

# Uma linha por emoji: o texto visível é `emoji  descrição  :shortcode`; `meta`
# leva as palavras-chave da busca e `info` leva o emoji escolhido de volta no
# ROFI_RETV=1. No mawk do Ubuntu o `\0` dentro do formato do printf trunca a
# string (sem newline e sem meta/info); `%c` com 0 emite o NUL de verdade.
awk -F '\t' '{
  texto = $2
  if ($3 != "") texto = texto "  " $3
  printf "%s  %s%cmeta\037%s\037info\037emoji:pick:%s\n", $1, texto, 0, $4, $1
}' "$CACHE"

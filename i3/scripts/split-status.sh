#!/bin/sh
# Mostra, na barra, o split do container que contém a janela em foco.
#
# splith = janelas lado a lado; splitv = empilhadas; tabbed/stacked = abas.
# A fonte é o IPC do i3: pega o `layout` do container cujo filho está focado.
# `split toggle` (super+Backspace) não altera a árvore, então não gera evento de
# window/workspace — por isso assinamos também o `binding`, que dispara a cada
# atalho executado.
#
# Com `tail = true` na polybar cada linha impressa vira o conteúdo do módulo.

ICON_SPLITH='󰕭'  # md-view_column (colunas = lado a lado)
ICON_SPLITV='󰕪'  # md-view_agenda (linhas = empilhadas)
ICON_TABBED='󰌨'  # md-layers
ICON_STACKED='󰌨' # md-layers (o i3 não tem glifo de "stacked")

# layout do container pai do nó focado; "none" quando não há janela focada
QUERY='[ .. | objects | select(.layout != null)
         | select(((.nodes // [])[]?.focused == true)
               or ((.floating_nodes // [])[]?.focused == true))
         | .layout ][0] // "none"'

mostra() {
  layout=$(i3-msg -t get_tree 2>/dev/null | jq -r "$QUERY")
  case "$layout" in
  splith) echo "$ICON_SPLITH" ;;
  splitv) echo "$ICON_SPLITV" ;;
  tabbed) echo "$ICON_TABBED" ;;
  stacked) echo "$ICON_STACKED" ;;
  *) echo "" ;;
  esac
}

mostra
i3-msg -t subscribe -m '["window","binding","workspace"]' | while read -r _; do
  mostra
done

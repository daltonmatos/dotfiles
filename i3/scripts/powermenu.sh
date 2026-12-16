#!/bin/sh
# Power menu do `super+p` (e do clique no ícone de power da polybar):
# **só Logout, Restart e Shutdown**.
#
# Uso: powermenu.sh   (sem argumentos)
#
# Tema: `powermenu.rasi` (importa `listpick.rasi`, o mesmo dos launchers do
# dotfiles, e sobrescreve só o layout do power menu: 320px, cantos suavizados,
# lista compacta). O menu antigo vinha da coleção adi1090x/rofi e trazia
# `powermenu.rasi`/`confirm.rasi`/`message.rasi`/`styles.rasi`/`colors.rasi` num
# diretório próprio, com paleta fora da do desktop — foi tudo removido em
# 2026-12-13.
#
# A linha de baixo (o `border-bottom` de 4px do `listpick.rasi`, cor `ac` do
# `colors.rasi`) acompanha o look atual: o rofi não lê Xresources, então lemos
# `wm.client.focused.color.border` — a mesma chave que a polybar usa no
# underline do workspace focado — e sobrescrevemos `ac` via `-theme-str`. O
# fallback é o amarelo do look padrão (o mesmo da polybar).
#
# O menu **não tem campo de digitação**: o `inputbar` fica só com o `prompt`, que
# mostra o **uptime** no lugar do campo (pedido do Dalton, 2026-12-13). Sem o
# `entry` não existe filtro; navega-se com os mesmos bindings do rofi —
# Ctrl+p/Ctrl+n e as setas (conferido em 2026-12-13; Ctrl+k/Ctrl+j **não** são
# binding desta versão, e `-kb-row-up/-down` não existe na linha de comando do
# rofi 2.0.0 — ele sai com rc 65, sem mensagem).
#
# Não pede confirmação: escolher o item já executa, e o Escape é a saída. A
# confirmação do menu antigo era `ans=$(confirm_exit &)` e, com o `&` dentro da
# substituição de comando, o `ans` voltava vazio na hora — nenhuma opção casava
# com "yes" e TODAS caíam no "Available Options - yes / no / n" (bug de
# 2026-12-13, relatado pelo Dalton). Reintroduzir confirmação exige ler a
# resposta de forma bloqueante; enquanto não houver necessidade, não tem.
#
# POWERMENU_DRY_RUN=1 imprime o comando em vez de executar (usado no teste).
set -u

THEME=${ROFI_THEME:-$HOME/.i3/rofi/dialogs/powermenu.rasi}

# Cor de destaque do look (fallback: o default do Regolith/da polybar).
ACCENT=$(xrescat wm.client.focused.color.border '#fba922' 2>/dev/null)
ACCENT=${ACCENT:-#fba922}

# `uptime -p` sai como "up 21 hours, 46 minutes"; o "up " é redundante na frente
# do rótulo, então é cortado.
uptime=$(uptime -p | sed 's/^up //')

# Glifos da FiraMono Nerd Font, na mesma faixa que o resto da barra:
# fa-sign_out (U+F08B), fa-refresh (U+F021), fa-power_off (U+F011).
logout="  Logout"
restart="  Restart"
shutdown="  Shutdown"

escolha=$(printf '%s\n%s\n%s\n' "$logout" "$restart" "$shutdown" |
  rofi -dmenu -no-custom -theme "$THEME" \
    -p "Uptime: $uptime" \
    -theme-str "* { ac: ${ACCENT}; } inputbar { children: [ prompt ]; } prompt { expand: true; }") || exit 0
[ -n "$escolha" ] || exit 0

# Logout: `gnome-session-quit --logout` (o mesmo que o `super+shift+e` do Regolith
# usa, e que funciona). **NÃO** usar `i3-msg exit`: ele mata o i3, que é o
# processo principal da `regolith-x11.service` — e com o `Restart=always` da
# unit o systemd **reinicia a sessão** em vez de sair (era o bug do "o logout
# só recarrega tudo", relatado em 2026-12-15). `--no-prompt` porque o menu já é
# a escolha explícita (o menu não tem campo de digitação). O Restart e o Shutdown
# usam o mesmo caminho (`gnome-session-quit --reboot`/`--power-off`), com shutdown
# limpo da sessão.
case "$escolha" in
*Logout)
  cmd="gnome-session-quit --logout --no-prompt"
  ;;
*Restart)
  cmd="gnome-session-quit --reboot --no-prompt"
  ;;
*Shutdown)
  cmd="gnome-session-quit --power-off --no-prompt"
  ;;
*)
  exit 0
  ;;
esac

if [ "${POWERMENU_DRY_RUN:-0}" = 1 ]; then
  printf '%s\n' "$cmd"
  exit 0
fi

exec $cmd

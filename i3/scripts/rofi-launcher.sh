#!/bin/sh
# Launchers do rofi: super+r = apps (.desktop) e super+t = comandos do PATH.
# Fica em script porque o parser de config do i3 trata aspas no meio do comando
# como fim do token do `exec` (e o `i3 -C` não pega isso, só no reload).
#
# uso: rofi-launcher.sh [apps|run]   (default: apps)
case "${1:-apps}" in
apps)
	# Entradas .desktop (sistema, flatpak, snap), com ícones. Tema mais largo
	# porque 300px corta nome de app.
	exec rofi -show drun -show-icons -theme ~/.i3/rofi/dialogs/launcher.rasi
	;;
run)
	# Executáveis do PATH. Não aceita argumentos: casa só com o nome do binário.
	exec rofi -show run -theme ~/.i3/rofi/dialogs/listpick.rasi
	;;
*)
	echo "uso: $0 [apps|run]" >&2
	exit 2
	;;
esac

#!/bin/sh
# Launcher de apps do rofi: super+r = entradas .desktop (sistema, flatpak, snap),
# com ícones. Tema mais largo porque 300px corta o nome do app.
# Fica em script porque o parser de config do i3 trata aspas no meio do comando
# como fim do token do `exec` (e o `i3 -C` não pega isso, só no reload).
#
# O `rofi -show run` (executáveis do PATH, era o super+e) saiu em 2026-12-16: ele
# casa só com o nome do binário e não aceita argumento — um terminal resolve.
exec rofi -show drun -show-icons -theme ~/.i3/rofi/dialogs/launcher.rasi

#!/bin/sh
# Sessão Regolith/X11 sob strace — instrumento de diagnóstico (11ª rodada do plano).
#
# Objetivo: descobrir **onde** o líder (gnome-session-binary) para. Ele trava logo
# após o startup e não loga nada, então o syscall que não retorna é a evidência.
#
# - SEM `-f` de propósito: queremos só a cadeia do líder (que é um processo único,
#   porque tudo usa `exec`), não o i3/polybar/picom inteiros.
# - `-tt` (timestamps) mostra quando parou; `-y` resolve os fds (útil para ver o FIFO);
#   `-s 128` para caber os caminhos.
# - O launcher NÃO é executado com `exec`: vira filho, para o wrapper seguir vivo e
#   imprimir o rc quando a cadeia terminar (ou ficar vivo se ela travar).
mkdir -p "$HOME/regolith-debug"
{
  echo "=== $(date -Is) iniciando a sessão sob strace"
  strace -tt -y -s 128 -o "$HOME/regolith-debug/leader-strace.log" \
    /usr/bin/regolith-session-x11-launch --debug
  rc=$?
  echo "=== $(date -Is) a cadeia do líder terminou com rc=$rc"
} >>"$HOME/regolith-debug/regolith-session-debug.log" 2>&1
exec sleep infinity

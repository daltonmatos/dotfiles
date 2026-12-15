#!/bin/sh
# Monitora o barramento de SISTEMA para descobrir **quem** encerra a sessão
# (11ª rodada do plano). Roda como root, como serviço transitório, então sobrevive
# ao logout/troca de sessão. A sessão morre por SIGHUP vindo de um processo root;
# o caminho normal para isso é o login1 (`TerminateSession`/`KillSession`) ou o
# systemd (`StopUnit`/`KillUnit`) — este monitor pega os dois e registra o autor.
D=/home/dalton.barreto/regolith-debug
mkdir -p "$D"
: > "$D/login1.log"
: > "$D/systemd1.log"
dbus-monitor --system "destination='org.freedesktop.login1'" >>"$D/login1.log" 2>&1 &
dbus-monitor --system "destination='org.freedesktop.systemd1'" >>"$D/systemd1.log" 2>&1 &
wait

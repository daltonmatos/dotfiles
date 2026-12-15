#!/usr/bin/env bash

# CRÍTICO — a causa raiz do laço da sessão (13ª rodada, 2026-12-14):
# a `regolith-x11.service` é **`Type=notify` com `NotifyAccess=all`** — qualquer
# processo do cgroup da sessão pode falar com o systemd pelo `NOTIFY_SOCKET`.
# Quem manda a mensagem fatal **não é a polybar**: são os **`systemctl`** que os
# módulos dela chamam (ex.: `bt-device-status.sh` roda
# `systemctl is-active bluetooth.service`). O `systemctl` é um cliente curto do
# systemd e anuncia o próprio ciclo de vida no socket — **`STOPPING=1`** +
# `EXIT_STATUS=%i` (o literal está no binário dele). Com `NotifyAccess=all`, o
# systemd aceita isso de qualquer processo do cgroup e conclui que a **sessão**
# está parando → derruba i3, picom, a barra, tudo → volta pro GDM.
#
# Por que só no login: o **i3 tira o `NOTIFY_SOCKET` do próprio ambiente** (a
# string está no binário dele — é proteção do i3) **depois** de rodar os
# `exec`/`exec_always` iniciais. Só o que sobe na janela de startup do i3 herda a
# variável — e este script é um `exec_always`. Depois disso nada que o i3 suba a
# tem (por isso a polybar rodada à mão no terminal nunca derrubou nada, e o
# `picom` de um `i3-msg restart` não tem a variável).
#
# Reproduzido sem login: um serviço `Type=notify`+`NotifyAccess=all` rodando a
# polybar (ou só `systemctl`) morre em 5 s com
# `Got notification message from PID … (STOPPING=1)`; a polybar com config
# mínima (sem módulos) não manda nada; e com o `NOTIFY_SOCKET` fora do ambiente
# tudo fica de pé. O `unset` vem antes de tudo: nada que este script suba (a
# polybar e os módulos dela) pode alcançar o systemd da sessão.
unset NOTIFY_SOCKET

# Uma instância só: sem isso, dois reloads (ex.: exec_always + um manual) sobem
# duas polybar, e a primeira é órfã. O lock vem **antes** do pkill — se outro
# reload está no meio do caminho, este sai sem matar a polybar que já existe.
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/polybar-reload.lock"
flock -n 9 || exit 0

# 1) Mata primeiro os módulos de longa duração (`tail = true`): eles seguram o
# shutdown da polybar por vários segundos (ela espera os filhos), e o reload
# antigo desistia em 5 s e subia uma segunda barra. No caso da impressora, o
# script também mantinha uma conexão MQTT aberta por instância.
for padrao in 'scripts/battery-health\.sh$' 'scripts/bambu-status\.sh$' \
              'scripts/split-status\.sh$'; do
  pkill -f "$padrao" 2>/dev/null
done

# 2) Só então derruba a polybar, e espera de verdade (até 15 s; se ela travar,
# SIGKILL). O `search` da janela abaixo encontraria a barra antiga se ela ainda
# estivesse viva, e o script soltaria o lock antes da nova subir.
pkill polybar
for _ in $(seq 150); do
  pgrep -x polybar >/dev/null || break
  sleep 0.1
done
pgrep -x polybar >/dev/null && pkill -9 polybar
sleep 0.2

export PRIMARY_DISPLAY=$(xrandr -q | grep conn | grep primary | awk '{print $1}')

# Interfaces de rede: os nomes mudam de máquina (este dotfiles roda em mais de
# uma), então a polybar lê ${env:WIFI_INTERFACE} / ${env:WIRED_INTERFACE}. Aqui
# só detectamos um default a partir do /sys/class/net; se a variável já vier do
# ambiente, ela manda.
detect_iface() {
  for dir in /sys/class/net/"$1"*; do
    [ -e "$dir" ] && basename "$dir" && return
  done
}

export WIFI_INTERFACE="${WIFI_INTERFACE:-$(detect_iface wl)}"
export WIRED_INTERFACE="${WIRED_INTERFACE:-$(detect_iface en)}"

# Em background de propósito: rodar a polybar em foreground faria este script
# segurar o `flock` pelo tempo de vida da barra, e aí **nenhum** reload futuro
# passaria do `flock -n` (foi o que aconteceu em 2026-12-12: a barra ficou presa
# na config das 14:13). O `9>&-` fecha a cópia herdada do lock no filho, senão a
# polybar seguraria o lock para sempre.
polybar --reload --config=~/.i3/polybar/config main 9>&- >/dev/null 2>&1 &
nova=$!

# Só solta o lock depois que a janela da barra existe: a polybar antiga já
# morreu (loop acima), então qualquer janela encontrada é a nova. Soltar antes
# disto deixa um reload concorrente subir uma segunda barra — foi assim que
# apareceram **três** polybars empilhadas (y=1002/1028/1054) em 2026-12-12.
for _ in $(seq 50); do
  kill -0 "$nova" 2>/dev/null || break
  xdotool search --class Polybar >/dev/null 2>&1 && break
  sleep 0.1
done
exec 9>&-

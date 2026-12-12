#!/bin/sh
# Avisa quando a bateria está baixa e descarregando, repetindo a cada REPEAT
# segundos enquanto a condição durar (e reiniciando o ciclo quando ela sai da
# condição — carregou ou subiu do limite).
#
# O limite vem de `battery.low-at` no Xresources — a mesma chave que o
# module/battery usa em `low-at`, então a cor da linha e o aviso concordam.
#
# Overrides (usados nos testes): BATT_PATH, AC_PATH, LOW_AT, REPEAT, INTERVAL.
BATTERY=${BATT_PATH:-/sys/class/power_supply/BAT0}
AC=${AC_PATH:-/sys/class/power_supply/AC}
LOW_AT=${LOW_AT:-$(xrescat battery.low-at 2>/dev/null)}
LOW_AT=${LOW_AT:-25}
REPEAT=${REPEAT:-300}
INTERVAL=${INTERVAL:-30}

# uma instância só (reload do i3 com exec_always, por exemplo)
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/battery-alert.lock"
flock -n 9 || exit 0

ultimo=0
while :; do
  capacidade=$(cat "$BATTERY/capacity" 2>/dev/null || echo 100)
  na_tomada=$(cat "$AC/online" 2>/dev/null || echo 1)
  estado=$(cat "$BATTERY/status" 2>/dev/null || echo Unknown)

  if [ "$na_tomada" -eq 0 ] && [ "$capacidade" -le "$LOW_AT" ] && [ "$estado" != "Charging" ]; then
    agora=$(date +%s)
    if [ $((agora - ultimo)) -ge "$REPEAT" ]; then
      # -r fixo: a nova notificação substitui a anterior em vez de empilhar
      notify-send -r 4242 -a Bateria -i battery-caution -u normal -t 10000 \
        "Bateria em ${capacidade}%" \
        "Abaixo de ${LOW_AT}%. Conecte o carregador."
      ultimo=$agora
    fi
  else
    ultimo=0
  fi

  sleep "$INTERVAL"
done

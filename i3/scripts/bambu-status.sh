#!/bin/bash
# Status da Bambu Lab (P1S) na barra: camada atual/total enquanto imprime.
#
# Fonte: o MQTT local da impressora (LAN), usuário `bblp` + access code. Os
# dados ficam em ~/.config/bambu/printer.env (600, fora do dotfiles) e o CA
# auto-assinado da Bambu em ~/.config/bambu/bbl-ca.pem.
#
# A impressora manda atualizações **parciais** (só o que mudou); o estado
# completo só vem num `pushall`, que pedimos ao conectar e de 2 em 2 minutos
# (o total de camadas, por exemplo, não vem nas parciais).
#
# Se ficar STALE segundos sem nenhum relatório (a impressora caiu/desligou), o
# módulo é limpo (linha vazia) e volta sozinho quando chegar um relatório novo.
# Se a conexão cair de vez, o script termina e a polybar reinicia (`tail = true`).

ENV_FILE=${BAMBU_ENV:-$HOME/.config/bambu/printer.env}
CA_FILE=${BAMBU_CA:-$HOME/.config/bambu/bbl-ca.pem}
ICONE='󰐫'  # md-printer_3d
STALE=${BAMBU_STALE_SECS:-20}

[ -r "$ENV_FILE" ] && [ -r "$CA_FILE" ] || exit 0

# A polybar junta stderr com stdout no custom/script: qualquer mensagem de shell
# (o "Terminated" do `wait` quando ela mata este script) apareceria na barra.
# stderr daqui vai para /dev/null; o status é só o stdout.
exec 2>/dev/null
. "$ENV_FILE"

PORTA=${BAMBU_PORT:-8883}
TOPICO="device/$BAMBU_SERIAL/report"
PEDIDO="device/$BAMBU_SERIAL/request"

pede_pushall() {
  mosquitto_pub --quiet --cafile "$CA_FILE" --insecure \
    -h "$BAMBU_HOST" -p "$PORTA" -u bblp -P "$BAMBU_CODE" \
    -t "$PEDIDO" -m '{"pushing":{"sequence_id":"1","command":"pushall"}}' \
    >/dev/null 2>&1
}

online=""
estado=""
camada=""
total=""
minutos=""
ultima="NADA"

imprime() {
  texto=""
  if [ -n "$online" ]; then
    # online e imprimindo -> ícone + tempo + camadas; online e parada -> só o ícone
    texto="$ICONE"
  fi
  if [ "$estado" = "RUNNING" ]; then
    if [ -n "$minutos" ]; then
      if [ "$minutos" -ge 60 ]; then
        texto="$texto $((minutos / 60))h$(printf '%02d' $((minutos % 60)))"
      else
        texto="$texto ${minutos}m"
      fi
    fi
    [ -n "$camada" ] && [ -n "$total" ] && texto="$texto $camada/$total"
  fi
  [ "$texto" = "$ultima" ] && return
  ultima=$texto
  printf '%s\n' "$texto"
}

# pedidos periódicos de pushall (em background, morre junto com o script).
# stdout/stderr em /dev/null: um `sleep 120` órfão não pode segurar o pipe do módulo.
(
  sleep 3
  pede_pushall
  while :; do
    sleep 120
    pede_pushall
  done
) >/dev/null 2>&1 &
pedidor=$!
trap 'kill $pedidor 2>/dev/null; wait $pedidor 2>/dev/null' INT TERM EXIT

# Limpa o label ao (re)começar: não herda texto velho de uma instância anterior.
imprime

# `read -t` (bash) é o watchdog: se nenhum relatório chegar em STALE segundos,
# reseta o estado e imprime linha vazia (offline = invisível no runbook §7.2).
# O `read` fica lendo o mesmo stream; quando a impressora volta, o próximo
# relatório mostra o módulo de novo sem reiniciar o script.
while true; do
  if IFS='|' read -r -t "$STALE" e l t m; then
    online=1
    [ -n "$e" ] && estado=$e
    [ -n "$l" ] && camada=$l
    [ -n "$t" ] && total=$t
    [ -n "$m" ] && minutos=$m
    imprime
  else
    rc=$?
    if [ "$rc" -gt 128 ]; then
      # timeout de silêncio: impressora caiu no meio -> módulo some
      if [ -n "$online" ]; then
        online=""
        estado=""
        camada=""
        total=""
        minutos=""
        imprime
      fi
    else
      # EOF: mosquitto_sub/jq saíram -> limpa e deixa a polybar reiniciar
      if [ -n "$online" ]; then
        online=""
        estado=""
        camada=""
        total=""
        minutos=""
        imprime
      fi
      break
    fi
  fi
done < <(
  mosquitto_sub --quiet --cafile "$CA_FILE" --insecure \
    -h "$BAMBU_HOST" -p "$PORTA" -u bblp -P "$BAMBU_CODE" \
    -t "$TOPICO" -F '%p' 2>/dev/null |
  jq --unbuffered -r '(.print // {}) |
      [(.gcode_state // ""), (.layer_num // ""), (.total_layer_num // ""),
       (.mc_remaining_time // "")] |
      map(tostring) | join("|")' 2>/dev/null
)

#!/bin/sh
# Status do GitHub (githubstatus.com) na barra. Condicional: imprime uma LINHA
# VAZIA quando está tudo operacional; senão o octocat (`fa-github`, U+F09B).
#
# Duas cores de underline, e o **código de saída escolhe o formato** do módulo:
#   - incidente aberto            -> imprime o ícone e sai **0**  -> `format` (vermelho)
#   - resolveu nos últimos 5 min  -> imprime o ícone e sai **1**  -> `format-fail`
#                                    (verde, `format-fail-underline = colors.ok`)
# O verde é janela de sinalização, não estado: passados os 5 min some da barra.
#
# Por que o exit code e não tags `%{u#cor}` no label: a underline do **texto** cobre
# só o avanço do glifo (metade do bloco), enquanto a do **módulo** cobre o bloco
# inteiro, como na bateria. `format-underline` é estático por módulo, mas
# `format-fail` permite um segundo formato com cor própria — e um módulo só.
# (Consequência: sair ≠ 0 aqui significa "resolvido", não "erro".)
#
# Estado entre execuções: `$XDG_RUNTIME_DIR/github-status.state` com
# `<estado> <epoch>`; `resolved` guarda o instante em que a resolução foi vista.
# Fonte: API pública do status, sem token.
#   .../api/v2/status.json                -> `status.indicator`: none|minor|major|critical
#   .../api/v2/incidents/unresolved.json  -> incidentes abertos (usado no clique)
#
# Sem resposta da API (sem rede, DNS fora, curl estourando o --max-time) o módulo
# fica **escondido** e o estado **não** é tocado: quem avisa de rede caída é o
# módulo `internet`, e um erro aqui não é incidente do GitHub.
#
# A linha vazia do caminho "tudo ok" não é enfeite: o `custom/script` da polybar
# 3.7.2 só troca o label quando lê uma linha do stdout (`script_runner::run`,
# gate `got_output`) — script que sai calado deixa o label anterior na barra para
# sempre (foi o bug do `internet` em 2026-12-13).
export LC_ALL=C

ICONE=''   # fa-github (U+F09B)
URL=https://www.githubstatus.com/api/v2/status.json
ESTADO="${XDG_RUNTIME_DIR:-/tmp}/github-status.state"
JANELA=300   # segundos que o verde fica depois de resolver

# estado guardado: <ativo|resolved|none> <epoch>
anterior=""
quando=0
if [ -r "$ESTADO" ]; then
  read -r anterior quando <"$ESTADO" 2>/dev/null
fi
case "$quando" in
'' | *[!0-9]*) quando=0 ;;
esac
agora=$(date +%s)

indicador=$(curl -fsS --max-time 3 "$URL" 2>/dev/null |
  jq -r '.status.indicator // empty' 2>/dev/null)

# sem API: não decide nada (nem mexe no estado)
if [ -z "$indicador" ]; then
  printf '\n'
  exit 0
fi

if [ "$indicador" != none ]; then
  printf 'active %s\n' "$agora" >"$ESTADO"
  printf '%s\n' "$ICONE"
elif [ "$anterior" = active ] || [ "$anterior" = resolved ]; then
  # vinha de incidente e agora não há mais: o primeiro "não há" é a resolução
  if [ "$anterior" = active ]; then
    quando=$agora
    printf 'resolved %s\n' "$quando" >"$ESTADO"
  fi
  if [ $((agora - quando)) -lt "$JANELA" ]; then
    printf '%s\n' "$ICONE"
    exit 1   # exit != 0 -> o módulo usa `format-fail` (underline verde)
  else
    printf 'none %s\n' "$agora" >"$ESTADO"
    printf '\n'
  fi
else
  printf 'none %s\n' "$agora" >"$ESTADO"
  printf '\n'
fi

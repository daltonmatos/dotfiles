---
name: alerta-bateria-dispositivos
description: Adicionar alerta de bateria baixa para todos os dispositivos cujo nível a polybar mostra (mouse, fone, teclado etc), estendendo o battery-alert.sh que hoje só avisa da bateria do notebook.
type: idea
cards: []
repos: [dotfiles]
tags: [regolith, i3, polybar, bateria, bluetooth, notificacao, dotfiles]
updated: 2026-12-18
---

# Alerta de bateria baixa para os dispositivos da polybar

## O que é

Hoje o `i3/scripts/battery-alert.sh` só olha a bateria do **notebook** (`BAT0` em
`/sys/class/power_supply`, com o limite `battery.low-at` do Xresources) e notifica via
`notify-send -r 4242` (repete a cada `REPEAT`, 300 s).

A ideia é dar o mesmo aviso aos **dispositivos cujo nível de bateria a polybar mostra** —
hoje o mouse (Logitech M720, `logitech-m720-status`), o fone (JBL Tune BT 500,
`jbl-tunebt-500`) e o que mais aparecer com `--show-battery` (o teclado Anne Pro II hoje
**não** mostra o nível — `anne-pro-ii-status` sem `--show-battery` —, mas é o mesmo
caminho se um dia mostrar). A leitura da bateria desses aparelhos já existe centralizada
em `i3/polybar/scripts/bt-lib.sh` (`bt_battery`: BlueZ → UPower → solaar).

## Por que pode valer

- Mouse/teclado/fone morrendo no meio do uso sem nenhum aviso — o nível só está visível
  se você olhar a barra.
- Aproveita o que já existe: `bt_battery` (leitura) e o padrão de notificação do
  `battery-alert.sh` (`notify-send -r`, repetição, um aviso por condição).

## Pontos a olhar (hipóteses)

- **Limiar e repetição por dispositivo** (ex.: 20% e repetir a cada 300 s como a bateria
  do notebook), sem notificar quando o aparelho está desconectado ou sem leitura.
- **Onde mora:** estender o `battery-alert.sh` (um processo só, loop com os dois tipos de
  fonte) ou um script/serviço à parte chamando o `bt-lib.sh`.
- **Intervalo:** a polybar lê o fone a cada 5 s e o mouse a cada 120 s; o alerta não
  precisa ser tão rápido, mas precisa chegar antes de o aparelho desligar.
- **Fonte de verdade:** o `--show-battery` decide quem aparece; se um módulo novo mostrar
  bateria, entra na lista sozinho (ou o contrário: o alerta pode ser a lista).

## Gatilho para retomar

Quando um mouse/fone/teclado morrer sem aviso — ou na próxima rodada do regolith que
mexer em bateria/notificação/polybar.

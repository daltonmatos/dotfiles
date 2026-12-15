#!/bin/sh
# Detalhes dos blocos da barra no clique: o que não cabe num módulo da polybar
# (top de processos, IP/SSID, saúde da bateria, dispositivo de áudio) vira uma
# notificação pelo xfce4-notifyd.
#
# Uso: module-detail.sh <battery|wifi|cpu|memory|sound|mic|clock|updates|bambu|containers|internet|ping|github-status|netskope|bt> [papel]
#
# O `-r` é fixo por assunto: clicar de novo no mesmo bloco **substitui** o
# cartão em vez de empilhar uma notificação por clique (o mesmo truque do
# battery-alert.sh).

DETAIL_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
. "$DETAIL_DIR/bt-lib.sh"

notificar() {
  # id, icone, titulo, corpo, [ttl_ms]
  # DETAIL_DRY=1 imprime em vez de notificar (usado no teste dos blocos)
  if [ -n "${DETAIL_DRY:-}" ]; then
    printf '== %s (%s)\n%s\n\n' "$3" "$2" "$4"
    return
  fi
  notify-send -r "$1" -a Polybar -i "$2" -u normal -t "${5:-10000}" "$3" "$4"
}

# campo <texto> <chave>: imprime o valor de uma linha "chave: valor"
# ([[:space:]] e não só espaço: o `show-config` do stAgentCli indenta com TAB)
campo() {
  printf '%s\n' "$1" | sed -n "s/^[[:space:]]*$2:[[:space:]]*//p" | head -1
}

# ler_config <bin>: o `show-config` do stAgentCli é **assíncrono** — uma chamada
# boa dispara um dump e a seguinte o encontra em andamento, respondendo só
# "in progress". Insiste até vir a config (ou desistir).
ler_config() {
  _cfg=
  for _ in 1 2 3; do
    _cfg=$(timeout 6 "$1" show-config 2>/dev/null | tr -d '\000')
    case "$_cfg" in
      *'Tunnel Protocol'*) break ;;
    esac
    sleep 1
  done
  printf '%s\n' "$_cfg"
}

# gb <bytes>: valor em GiB com uma casa
gb() {
  awk -v b="$1" 'BEGIN {
    if (b < 1073741824 / 10) printf "%.0f MiB", b / 1048576
    else printf "%.1f GiB", b / 1073741824
  }'
}

detalhe_battery() {
  dev=$(upower -e 2>/dev/null | grep -m1 -i 'battery' | head -1)
  if [ -z "$dev" ]; then
    notificar 5001 battery-missing "Bateria" "sem leitura do upower"
    return
  fi
  info=$(upower -i "$dev" 2>/dev/null)
  pct=$(campo "$info" percentage)
  estado=$(campo "$info" state)
  taxa=$(campo "$info" energy-rate)
  saude=$(campo "$info" capacity)
  energia=$(campo "$info" energy)
  design=$(campo "$info" energy-full-design)
  volts=$(campo "$info" voltage)
  ciclos=$(campo "$info" charge-cycles)

  # o upower devolve o estado em inglês; traduz os que aparecem
  case "$estado" in
    charging) estado="carregando" ;;
    discharging) estado="descarregando" ;;
    fully-charged) estado="cheia (na tomada)" ;;
    pending-charge) estado="aguardando carga" ;;
    pending-discharge) estado="aguardando descarga" ;;
  esac

  # o tempo só faz sentido descarregando (o upower mostra "dias" em idle)
  tempo=""
  if [ "$estado" = "descarregando" ]; then
    tempo=$(campo "$info" "time to empty")
    tempo=${tempo:-"sem estimativa"}
  fi

  corpo="Estado: $estado
Consumo: $(printf '%s' "$taxa" | awk '{printf ($1 > 0 && $1 < 1) ? "%.2f W" : "%.1f W", $1}')
Saúde: $(printf '%s' "$saude" | awk -F% '{printf "%.1f%%", $1}') ($(printf '%s' "$energia" | awk '{printf "%.1f", $1}') de $(printf '%s' "$design" | awk '{printf "%.1f Wh", $1}') originais)
Tensão: ${volts:-?} · ciclos: ${ciclos:-N/A}"
  [ -n "$tempo" ] && corpo="$corpo
Restante: $tempo"

  notificar 5001 battery-good "Bateria · ${pct:-?}" "$corpo"
}

detalhe_wifi() {
  iface=${WIFI_INTERFACE:-}
  if [ -z "$iface" ]; then
    iface=$(iw dev 2>/dev/null | awk '/Interface/ { print $2; exit }')
  fi
  if [ -z "$iface" ] || ! iw dev "$iface" link 2>/dev/null | grep -q '^Connected'; then
    notificar 5002 network-wireless-offline "Wi-Fi" "sem conexão"
    return
  fi

  link=$(iw dev "$iface" link 2>/dev/null)
  ssid=$(printf '%s\n' "$link" | sed -n 's/^[[:space:]]*SSID:[[:space:]]*//p' | head -1)
  dbm=$(printf '%s\n' "$link" | sed -n 's/^[[:space:]]*signal:[[:space:]]*\(-\?[0-9]*\) dBm.*/\1/p' | head -1)
  freq=$(printf '%s\n' "$link" | sed -n 's/^[[:space:]]*freq:[[:space:]]*\([0-9.]*\).*/\1/p' | head -1)
  rx=$(printf '%s\n' "$link" | sed -n 's/^[[:space:]]*rx bitrate:[[:space:]]*\([0-9.]*\).*/\1/p' | head -1)
  tx=$(printf '%s\n' "$link" | sed -n 's/^[[:space:]]*tx bitrate:[[:space:]]*\([0-9.]*\).*/\1/p' | head -1)
  ip=$(ip -4 -o addr show dev "$iface" 2>/dev/null | awk '{ print $4; exit }')

  # qualidade: a mesma conta do iwconfig, (dBm + 100) * 2, limitada a 100%
  qualidade="?"
  if [ -n "$dbm" ]; then
    qualidade=$(awk -v d="$dbm" 'BEGIN { q = 2 * (d + 100); if (q > 100) q = 100; if (q < 0) q = 0; printf "%d%%", q }')
  fi
  banda="?"
  if [ -n "$freq" ]; then
    banda=$(awk -v f="$freq" 'BEGIN { printf "%.1f GHz", f / 1000 }')
  fi

  corpo="Rede: $iface
IP: ${ip:-sem IP}
Sinal: ${dbm:-?} dBm (${qualidade}) · ${banda}"
  [ -n "$rx" ] && corpo="$corpo
Taxa: ${rx} ↓ / ${tx:-?} ↑ Mbit/s"

  notificar 5002 network-wireless "Wi-Fi · ${ssid:-$iface}" "$corpo"
}

detalhe_cpu() {
  # uso total: duas leituras de /proc/stat com 0.5 s de intervalo (a média
  # desde o boot do `ps` esconde um processo que acabou de disparar)
  uso=$(awk '/^cpu / { print $2, $3, $4, $5, $6, $7, $8 }' /proc/stat)
  sleep 0.5
  uso=$(printf '%s\n%s\n' "$uso" "$(awk '/^cpu / { print $2, $3, $4, $5, $6, $7, $8 }' /proc/stat)" |
    awk 'NR == 1 { for (i = 1; i <= 7; i++) a[i] = $i }
         NR == 2 { for (i = 1; i <= 7; i++) b[i] = $i }
         END {
           for (i = 1; i <= 7; i++) { t += b[i] - a[i] }
           idle = (b[4] - a[4]) + (b[5] - a[5])
           printf "%d", (t > 0) ? 100 * (t - idle) / t : 0
         }')
  carga=$(awk '{ printf "%s · %s · %s", $1, $2, $3 }' /proc/loadavg)
  nucleos=$(nproc 2>/dev/null || echo ?)

  # segunda amostra do top: a primeira em modo batch ainda é a média do boot
  topo=$(timeout 10 top -w 512 -b -n2 -d 0.5 -o %CPU 2>/dev/null |
    awk '/^ *PID/ { n++; next }
         n == 2 {
           cmd = $12
           for (i = 13; i <= NF; i++) cmd = cmd " " $i
           printf "  %s%% %s\n", $9, cmd
           if (++c == 4) exit
         }')

  corpo="Carga: $carga ($nucleos CPUs)
Uso agora: $uso%
Top (CPU):
$topo"

  notificar 5003 utilities-system-monitor "CPU · $uso%" "$corpo"
}

detalhe_memory() {
  info=$(free -b)
  total=$(printf '%s\n' "$info" | awk '/^Mem:/ { print $2 }')
  usado=$(printf '%s\n' "$info" | awk '/^Mem:/ { print $3 }')
  cache=$(printf '%s\n' "$info" | awk '/^Mem:/ { print $7 }')
  swap_total=$(printf '%s\n' "$info" | awk '/^Swap:/ { print $2 }')
  swap_usado=$(printf '%s\n' "$info" | awk '/^Swap:/ { print $3 }')
  pct=$(awk -v u="$usado" -v t="$total" 'BEGIN { printf "%d", (t > 0) ? 100 * u / t : 0 }')

  # RSS vem em KiB
  topo=$(ps -eo rss=,comm= --sort=-rss 2>/dev/null | head -4 |
    awk '{ printf "  %.1f GiB %s\n", $1 / 1048576, $2 }')

  corpo="RAM: $(gb "$usado") de $(gb "$total") (${pct}%)
Cache: $(gb "$cache")
Swap: $(gb "$swap_usado") de $(gb "$swap_total")
Top (memória):
$topo"

  notificar 5004 utilities-system-monitor "Memória · ${pct}%" "$corpo"
}

# volume/mute/descrição do sink ou source padrão; $1 = sink|source
detalhe_audio() {
  tipo=$1
  if [ "$tipo" = "sink" ]; then
    padrao=$(pactl get-default-sink 2>/dev/null)
    rotulo="Saída"
    icone=audio-volume-high
    id=5005
    titulo="Áudio"
    linhas=$(pactl list sinks 2>/dev/null)
  else
    padrao=$(pactl get-default-source 2>/dev/null)
    rotulo="Entrada"
    icone=audio-input-microphone
    id=5006
    titulo="Microfone"
    linhas=$(pactl list sources 2>/dev/null)
  fi

  if [ -z "$padrao" ]; then
    notificar "$id" "$icone" "$titulo" "sem dispositivo padrão"
    return
  fi

  # a seção do dispositivo padrão vai de "Name: <padrao>" até a linha vazia
  bloco=$(printf '%s\n' "$linhas" | sed -n "/^[[:space:]]*Name: $padrao\$/,/^\$/p")
  descricao=$(printf '%s\n' "$bloco" | sed -n 's/^[[:space:]]*Description:[[:space:]]*//p' | head -1)
  spec=$(printf '%s\n' "$bloco" | sed -n 's/^[[:space:]]*Sample Specification:[[:space:]]*//p' | head -1)
  mudo=$(printf '%s\n' "$bloco" | sed -n 's/^[[:space:]]*Mute:[[:space:]]*//p' | head -1)
  volume=$(printf '%s\n' "$bloco" | sed -n 's/^[[:space:]]*Volume:[[:space:]]*\([^:]*\):[[:space:]]*[0-9]* \/[[:space:]]*\([0-9]*%\) \/[[:space:]]*\([-0-9.]* dB\).*/\2 (\3)/p' | head -1)

  [ "$mudo" = "yes" ] && estado="mudo" || estado="ativo"

  corpo="$rotulo: ${descricao:-$padrao}
Volume: ${volume:-?}
Estado: $estado · ${spec:-?}"

  if [ -n "$volume" ]; then
    titulo="$titulo · ${volume%% *}"
  fi
  notificar "$id" "$icone" "$titulo" "$corpo"
}

# Atualizações: lista do apt (nomes), idade do cache e reboot pendente. A lista
# vem do cache local — sem `apt update`, o que está velho continua velho.
detalhe_updates() {
  export LC_ALL=C
  stamp=${APT_STAMP:-/var/lib/apt/periodic/update-success-stamp}
  [ -r "$stamp" ] || stamp=/var/cache/apt/pkgcache.bin
  idade="?"
  if [ -r "$stamp" ]; then
    idade=$(awk -v s="$(( $(date +%s) - $(stat -c %Y "$stamp") ))" 'BEGIN {
      if (s < 60) printf "agora";
      else if (s < 3600) printf "%dm", s / 60;
      else if (s < 86400) printf "%dh", s / 3600;
      else printf "%dd", s / 86400 }')
  fi

  # O `apt list` inclui os adiados por faseamento (que o apt upgrade não
  # instala); a simulação diz o que é acionável. Os dois números aparecem no
  # cartão para o "17 parado" não parecer bug.
  sim=$(apt-get -s upgrade 2>/dev/null)
  inst=$(printf '%s\n' "$sim" | grep -c '^Inst ')
  faseados=$(printf '%s\n' "$sim" | awk '/deferred due to phasing:/{f=1;next} f&&/^[^[:space:]]/{f=0} f' | wc -w | tr -d ' ')
  segurados=$(printf '%s\n' "$sim" | awk '/kept back:/{f=1;next} f&&/^[^[:space:]]/{f=0} f' | wc -w | tr -d ' ')
  disponiveis=$(apt list --upgradable 2>/dev/null | sed -n 's#^\([^/]*\)/.*#\1#p' | sort -u | wc -l | tr -d ' ')

  # nomes únicos dos que o `apt upgrade` instalaria (uma linha por arquitetura)
  lista=$(printf '%s\n' "$sim" | sed -n 's/^Inst \([^ ]*\) .*/  \1/p' | sort -u | head -8)
  total=$inst
  reboot="não"
  [ -e "${REBOOT_FILE:-/var/run/reboot-required}" ] && reboot="sim"

  if [ "$total" -eq 0 ]; then
    lista="  (nenhum)"
  else
    lista=$(printf '%s\n' "$lista" | head -8)
    [ "$total" -gt 8 ] && lista="$lista
  … e mais $((total - 8))"
  fi

  corpo="Pode instalar: $inst (apt upgrade)
Disponíveis: $disponiveis · faseados: ${faseados:-0} · segurados: ${segurados:-0}
Cache do apt: $idade atrás
Reboot: $reboot
$lista"
  notificar 5008 system-software-update "Atualizações · $total" "$corpo"
}

# Impressora Bambu: peça, estado, camadas, tempo e temperaturas. Abre uma
# conexão MQTT curta, pede `pushall` e escuta 6 s — as parciais não trazem o
# estado completo (o total de camadas, por exemplo).
detalhe_bambu() {
  env_file=${BAMBU_ENV:-$HOME/.config/bambu/printer.env}
  ca_file=${BAMBU_CA:-$HOME/.config/bambu/bbl-ca.pem}
  if [ ! -r "$env_file" ] || [ ! -r "$ca_file" ]; then
    notificar 5010 printer "Impressora" "sem printer.env ou bbl-ca.pem"
    return
  fi
  . "$env_file"
  porta=${BAMBU_PORT:-8883}
  topico="device/$BAMBU_SERIAL/report"
  pedido="device/$BAMBU_SERIAL/request"

  # A impressora tolera poucos clientes MQTT ao mesmo tempo (o módulo da barra
  # já segura uma conexão) e de vez em quando **não responde** à conexão nova —
  # medido: ~1 em 10 tentativas volta sem CONNACK, e aí o `mosquitto_sub` sai
  # calado. Como o cartão abre **uma** conexão só, sem retentativa ele diria
  # "offline" com a impressora no ar. Daí as 3 tentativas.
  #
  # Cada tentativa tem `timeout`: sem ele, uma impressora desligada (IP que não
  # responde) prende o `mosquitto_sub` no TCP até o timeout do kernel e o cartão
  # só aparece **minutos** depois do clique (medido: 405 s no total). Com o
  # `timeout 6` o pior caso são 18 s, e o `-W 4` cabe folgado dentro dele.
  dados=""
  tentativa=1
  while [ "$tentativa" -le 3 ]; do
    # o pedido sai depois que o subscribe já está de pé
    ( sleep 0.7
      timeout 6 mosquitto_pub --quiet --cafile "$ca_file" --insecure \
        -h "$BAMBU_HOST" -p "$porta" -u bblp -P "$BAMBU_CODE" \
        -t "$pedido" -m '{"pushing":{"sequence_id":"1","command":"pushall"}}' \
        2>/dev/null ) &

    bruto=$(timeout 6 mosquitto_sub --quiet --cafile "$ca_file" --insecure \
      -h "$BAMBU_HOST" -p "$porta" -u bblp -P "$BAMBU_CODE" \
      -t "$topico" -W 4 -F '%p' 2>/dev/null)
    # nada chegou: conexão recusada ou impressora calada -> vale outra tentativa
    if [ -n "$bruto" ]; then
      dados=$(printf '%s\n' "$bruto" | jq -s -r '
        reduce .[] as $m ({}; . * $m) | (.print // {}) |
        [ .subtask_name // "", .gcode_state // "", .mc_percent // "",
          .layer_num // "", .total_layer_num // "", .mc_remaining_time // "",
          .nozzle_temper // "", .nozzle_target_temper // "",
          .bed_temper // "", .bed_target_temper // "",
          ([.ams.ams[]?.tray[]? | select((.tray_type // "") != "") |
            (if (.remain // -1) >= 0 then "\(.tray_type) \(.remain)%"
             else .tray_type end)] | unique | .[0:2] | join(" · "))
        ] | map(tostring) | join("|")' 2>/dev/null)
      break
    fi
    tentativa=$((tentativa + 1))
  done

  ultimos="$IFS"
  IFS='|' read -r nome estado pct camada total minutos bico bico_alvo mesa mesa_alvo ams <<EOF
$dados
EOF
  IFS="$ultimos"

  case "$estado" in
    RUNNING) estado="imprimindo" ;;
    PAUSE) estado="pausada" ;;
    FINISH) estado="concluída" ;;
    IDLE) estado="parada" ;;
    FAILED) estado="falhou" ;;
    "" ) estado="offline" ;;
  esac

  restante=""
  if [ -n "$minutos" ]; then
    if [ "$minutos" -ge 60 ] 2>/dev/null; then
      restante="$((minutos / 60))h$(printf '%02d' $((minutos % 60)))"
    else
      restante="${minutos}m"
    fi
  fi

  # a impressora manda temperatura com fração (219.9375); arredonda para a tela
  [ -n "$bico" ] && bico=$(printf '%.0f' "$bico" 2>/dev/null || echo "$bico")
  [ -n "$bico_alvo" ] && bico_alvo=$(printf '%.0f' "$bico_alvo" 2>/dev/null || echo "$bico_alvo")
  [ -n "$mesa" ] && mesa=$(printf '%.0f' "$mesa" 2>/dev/null || echo "$mesa")
  [ -n "$mesa_alvo" ] && mesa_alvo=$(printf '%.0f' "$mesa_alvo" 2>/dev/null || echo "$mesa_alvo")

  corpo="Peça: ${nome:--}
Estado: ${estado}${pct:+ · ${pct}%}${camada:+ · ${camada}/${total}}"
  [ -n "$restante" ] && corpo="$corpo
Restante: $restante"
  if [ -n "$bico" ] && [ -n "$mesa" ]; then
    corpo="$corpo
Bico: ${bico}/${bico_alvo} °C · Mesa: ${mesa}/${mesa_alvo} °C"
  fi
  [ -n "$ams" ] && corpo="$corpo
AMS: $ams"

  if [ -n "$pct" ]; then
    titulo="Impressora · ${pct}%"
  else
    titulo="Impressora · ${estado}"
  fi
  notificar 5010 printer "$titulo" "$corpo"
}

# Containers rodando: lista nome (imagem) dos primeiros.
detalhe_containers() {
  if command -v docker >/dev/null 2>&1; then
    rt=docker
  elif command -v podman >/dev/null 2>&1; then
    rt=podman
  else
    notificar 5009 applications-system "Containers" "sem docker/podman"
    return
  fi
  export LC_ALL=C
  n=$("$rt" ps -q 2>/dev/null | wc -l | tr -d ' ')
  if [ "${n:-0}" -eq 0 ]; then
    corpo="Rodando: 0
  (nenhum)"
  else
    lista=$("$rt" ps --format '{{.Names}} ({{.Image}})' 2>/dev/null | head -8)
    corpo="Rodando: $n
$lista"
    [ "$n" -gt 8 ] && corpo="$corpo
  … e mais $((n - 8))"
  fi
  notificar 5009 applications-system "Containers · ${n:-0}" "$corpo"
}

# Internet: qual camada falhou (gateway, DNS e um HTTP 204). O módulo da barra
# só aparece quando alguma delas falha; aqui aparece o porquê.
detalhe_internet() {
  export LC_ALL=C
  gw=$(ip route 2>/dev/null | awk '/^default/ { print $3; exit }')
  if [ -z "$gw" ]; then
    estado_gw="sem rota padrão"
  elif ping -c1 -W1 "$gw" >/dev/null 2>&1; then
    estado_gw="$gw · ok"
  else
    estado_gw="$gw · sem resposta"
  fi

  if getent hosts one.one.one.one >/dev/null 2>&1; then
    estado_dns="ok"
  else
    estado_dns="falhou"
  fi

  if curl -fsS --max-time 3 -o /dev/null https://connectivitycheck.gstatic.com/generate_204 2>/dev/null; then
    estado_http="ok"
  else
    estado_http="falhou"
  fi

  corpo="Gateway: $estado_gw
DNS: $estado_dns
HTTP: $estado_http"
  notificar 5011 network-error "Internet" "$corpo"
}

# Ping TCP: alvo, três amostras e mín/méd/máx. É o mesmo número da barra, só
# que com mais de uma medida (a barra mostra a última).
detalhe_ping() {
  export LC_ALL=C
  alvo=${PING_TCP_HOST:-$(xrescat ping.tcp.host connectivitycheck.gstatic.com)}
  porta=${PING_TCP_PORT:-$(xrescat ping.tcp.port 443)}
  timeout=5
  amostras=""
  ok=0
  rc_ultimo=0
  for _ in 1 2 3; do
    t=$(curl -s -o /dev/null --connect-timeout "$timeout" --max-time "$timeout" \
          -w '%{time_connect}' "https://${alvo}:${porta}/" 2>/dev/null)
    rc_ultimo=$?
    if [ "$rc_ultimo" -eq 0 ] && [ -n "$t" ] && awk -v t="$t" 'BEGIN { exit !(t > 0) }'; then
      amostras="$amostras $(awk -v t="$t" 'BEGIN { printf "%.0f", t * 1000 }')"
      ok=$((ok + 1))
    else
      break
    fi
    sleep 0.2
  done

  if [ "$ok" -eq 0 ]; then
    if [ "$rc_ultimo" -eq 28 ]; then
      motivo="timeout de ${timeout} s"
    else
      motivo="conexão recusada/DNS"
    fi
    corpo="Alvo: ${alvo}:${porta} (TCP)
Sem conexão (${motivo})"
  else
    stats=$(printf '%s\n' $amostras | awk '
      { if (NR == 1 || $1 < min) min = $1; if ($1 > max) max = $1; soma += $1 }
      END { printf "mín %d · méd %.0f · máx %d ms", min, soma / NR, max }')
    corpo="Alvo: ${alvo}:${porta} (TCP)
Amostras (ms):${amostras}
${stats}"
  fi
  notificar 5012 network-wireless "Ping TCP" "$corpo"
}

# Relógio: data completa, semana e dia do ano. Não usa `cal` (não está
# instalado); o calendário do mês exigiria mais uma dependência.
detalhe_clock() {
  agora=$(date '+%a, %d/%b/%Y')
  hora=$(date '+%H:%M:%S')
  semana=$(date '+%V')
  dia=$(date '+%j')
  total=$(date -d "12/31/$(date +%Y)" '+%j' 2>/dev/null || echo 365)
  fuso=$(date '+%Z %z')
  notificar 5007 calendar-event "Relógio" "$agora
Semana $semana · dia $dia de $total
$hora ($fuso)"
}

# Status do GitHub: o indicador do momento e os incidentes abertos, cada um com o
# link clicável (o xfce4-notifyd renderiza `<a href>` — conferido em 2026-12-13).
# TTL maior que o padrão porque o cartão tem link para ler e clicar.
detalhe_github_status() {
  export LC_ALL=C
  base=https://www.githubstatus.com/api/v2
  estado=$(curl -fsS --max-time 3 "$base/status.json" 2>/dev/null)
  descricao=$(printf '%s' "$estado" | jq -r '.status.description // empty' 2>/dev/null)
  incidentes=$(curl -fsS --max-time 3 "$base/incidents/unresolved.json" 2>/dev/null)
  n=$(printf '%s' "$incidentes" | jq -r '.incidents | length' 2>/dev/null)

  if [ -z "$descricao" ]; then
    notificar 5012 dialog-information "GitHub Status" "sem resposta da API do status
(githubstatus.com/api/v2)"
    return
  fi

  if [ "${n:-0}" -eq 0 ]; then
    notificar 5012 dialog-information "GitHub Status" "Tudo operacional: $descricao"
    return
  fi

  # um bloco por incidente; `jq` por índice evita depender de IFS/delimitador.
  # Só o **título** (o status interno tipo "investigating" e o horário ficam de
  # fora: o cartão é um atalho para abrir o incidente, não o relatório dele).
  # Link: o payload só traz `shortlink` (stspg.io, o encurtador do Statuspage);
  # a URL canônica é montada com o `id` do incidente, no domínio do GitHub.
  corpo="$descricao"
  i=0
  while [ "$i" -lt "$n" ]; do
    nome=$(printf '%s' "$incidentes" | jq -r ".incidents[$i].name")
    link="https://www.githubstatus.com/incidents/$(printf '%s' "$incidentes" |
      jq -r ".incidents[$i].id")"
    corpo="$corpo
• $nome
  <a href=\"$link\">$link</a>"
    i=$((i + 1))
  done
  notificar 5012 dialog-information "GitHub Status" "$corpo" 20000
}

# Bluetooth: o cartão explica o estado do módulo — por que o ícone está
# apagado (padrão tentado + origem + devices conhecidos) ou os detalhes do
# device conectado (nome, MAC, bateria/estado/fonte, sinal).
detalhe_bt() {
  _det_papel=${1:-}
  case "$_det_papel" in
    headset) _det_id=5013 ;;
    mouse) _det_id=5014 ;;
    keyboard) _det_id=5015 ;;
    *)
      notificar 5013 bluetooth "Bluetooth" "papel desconhecido: '$_det_papel' (use headset/mouse/keyboard)"
      return
      ;;
  esac

  if ! bt_resolve "$_det_papel"; then
    notificar "$_det_id" bluetooth "Bluetooth · $_det_papel" "$BT_PATTERN_ERRO"
    return
  fi
  _det_padrao=$BT_PATTERN
  _det_origem=$BT_PATTERN_SOURCE
  _det_erro=$BT_PATTERN_ERRO

  if [ "$(systemctl is-active bluetooth.service 2>/dev/null)" != active ]; then
    _det_corpo="serviço bluetooth.service inativo
Padrão: \"$_det_padrao\" ($_det_origem)"
    [ -n "$_det_erro" ] && _det_corpo="$_det_corpo
Aviso: $_det_erro"
    notificar "$_det_id" bluetooth "Bluetooth · $_det_papel" "$_det_corpo"
    return
  fi

  if ! bt_lookup "$_det_padrao"; then
    _det_corpo="Nenhum device casou com o padrão:
  \"$_det_padrao\"
Origem: $_det_origem"
    [ -n "$_det_erro" ] && _det_corpo="$_det_corpo
Aviso: $_det_erro"
    _det_conhecidos=$(bt_known_names)
    if [ -n "$_det_conhecidos" ]; then
      _det_corpo="$_det_corpo
Devices conhecidos:
$(printf '%s\n' "$_det_conhecidos" | sed 's/^/  • /')"
    else
      _det_corpo="$_det_corpo
(nenhum device pareado no bluetoothctl devices)"
    fi
    notificar "$_det_id" bluetooth "Bluetooth · $_det_papel" "$_det_corpo"
    return
  fi

  _det_mac=$BT_MAC
  _det_alias=$BT_ALIAS
  _det_n=${BT_MATCH_COUNT:-1}

  _det_conectado=no
  _det_estado="desconectado (pareado, não conectado)"
  if bt_is_connected "$_det_mac"; then
    _det_conectado=yes
    _det_estado="conectado"
  fi

  bt_battery "$_det_mac" "$_det_alias" "$_det_conectado" || true

  _det_info=$(bluetoothctl info "$_det_mac" 2>/dev/null)
  _det_icone=$(printf '%s\n' "$_det_info" |
    sed -n 's/^[[:space:]]*Icon:[[:space:]]*//p' | head -1)
  _det_icone=${_det_icone:-bluetooth}

  _det_corpo="Nome: $_det_alias
MAC: $_det_mac
Conexão: $_det_estado"

  _det_nome=$(printf '%s\n' "$_det_info" |
    sed -n 's/^[[:space:]]*Name:[[:space:]]*//p' | head -1)
  if [ -n "$_det_nome" ] && [ "$_det_nome" != "$_det_alias" ]; then
    _det_corpo="$_det_corpo
Nome original: $_det_nome"
  fi

  if [ -n "$BT_BATT_PCT" ]; then
    _det_linha="Bateria: ${BT_BATT_PCT}%"
    [ -n "$BT_BATT_STATE" ] && _det_linha="$_det_linha · $BT_BATT_STATE"
    [ -n "$BT_BATT_SOURCE" ] && _det_linha="$_det_linha ($BT_BATT_SOURCE)"
    _det_corpo="$_det_corpo
$_det_linha"
  elif [ "$_det_conectado" = yes ]; then
    _det_corpo="$_det_corpo
Bateria: sem leitura"
  fi

  _det_rssi=$(printf '%s\n' "$_det_info" |
    sed -n 's/^[[:space:]]*RSSI:[[:space:]]*//p' | head -1)
  [ -n "$_det_rssi" ] && _det_corpo="$_det_corpo
Sinal: $_det_rssi"

  if [ "$_det_conectado" = no ]; then
    _det_corpo="$_det_corpo
Padrão: \"$_det_padrao\" ($_det_origem)"
  fi
  if [ "$_det_n" -gt 1 ]; then
    _det_corpo="$_det_corpo
Casou $_det_n devices; usando $_det_alias"
  fi
  [ -n "$_det_erro" ] && _det_corpo="$_det_corpo
Aviso: $_det_erro"

  if [ "$_det_conectado" = yes ]; then
    _det_titulo="$BT_ALIAS"
    [ -n "$BT_BATT_PCT" ] && _det_titulo="$_det_titulo · ${BT_BATT_PCT}%"
  else
    _det_titulo="$BT_ALIAS · desconectado"
  fi
  notificar "$_det_id" "$_det_icone" "$_det_titulo" "$_det_corpo"
}

# Netskope: o estado do túnel, o tráfego e a configuração do cliente — o
# `show-config` traz o gateway (e o POP), a organização, o perfil, o protocolo
# e o steering. O módulo da barra só mostra o escudo; aqui aparece o porquê.
# Sai com um aviso onde a Netskope não existe (o módulo da barra, nesse caso,
# fica calado — ver netskope-mitm-status.sh).
detalhe_netskope() {
  bin=/opt/netskope/stagent/stAgentCli
  if [ ! -x "$bin" ]; then
    notificar 5016 network-vpn "Netskope" "cliente não instalado nesta máquina"
    return
  fi

  # As duas leituras são **sequenciais** de propósito: o CLI serializa as
  # chamadas no serviço — em paralelo elas contendem e o par demora o dobro
  # (~10 s contra ~5 s). O `timeout` é rede de segurança do clique.
  #
  # O CLI devolve bytes NUL no meio da saída — o `tr` limpa antes do parsing.
  pa=$(timeout 6 "$bin" show-pa 2>/dev/null | tr -d '\000')
  #
  cfg=$(ler_config "$bin")

  status=$(campo "$pa" Status)
  enviado=$(printf '%s\n' "$pa" | grep -oE 'Sent: [0-9]+' | grep -oE '[0-9]+' | head -1)
  recebido=$(printf '%s\n' "$pa" | grep -oE 'Received: [0-9]+' | grep -oE '[0-9]+' | head -1)
  protocolo=$(campo "$cfg" 'Tunnel Protocol')
  gateway=$(campo "$cfg" Gateway)
  # a linha do gateway vem como "163.116.228.35, POP: BR-GIG1"
  gw_ip=$(campo "$cfg" 'Gateway IP')
  ip=${gw_ip%%,*}
  case "$gw_ip" in
    *POP:*) pop=${gw_ip##*POP: } ;;
    *) pop= ;;
  esac
  org=$(campo "$cfg" Organization)
  perfil=$(campo "$cfg" 'Client Configuration')
  steering=$(campo "$cfg" 'Traffic Steering Type')
  gw_pa=$(campo "$cfg" 'Private Access Gateway IP')
  atualizado=$(campo "$cfg" 'Config Updated')

  corpo="Private Access: ${status:-(sem resposta do stAgentCli)}
Enviado: $(gb "${enviado:-0}")  ·  Recebido: $(gb "${recebido:-0}")"

  # só entra no cartão o que o cliente respondeu
  linha() {
    [ -n "$2" ] || return 0
    corpo="$corpo
$1: $2"
  }
  linha Protocolo "$protocolo"
  linha Gateway "$gateway"
  linha IP "${ip}${pop:+  ·  POP: $pop}"
  linha "Gateway PA" "$gw_pa"
  linha Organização "$org"
  linha Perfil "$perfil"
  linha Steering "$steering"
  linha Config "$atualizado"

  titulo=${status%% (*}
  titulo="Netskope${titulo:+ · $titulo}"

  # O cartão é **sempre acionável**: o botão "Atualizar config" fica **fixo**
  # (o cliente anuncia a atualização pendente de forma permanente — ver o
  # conhecimento do `work/`), então não vale condicioná-lo ao aviso. O `-A`
  # acrescenta o botão e implica `--wait` — o `notify-send` fica esperando a
  # escolha e devolve o nome da ação no stdout. O `-t 20000` é a janela do
  # botão: o cartão se comporta como os outros e some sozinho.
  if [ -n "${DETAIL_DRY:-}" ]; then
    printf '== %s (network-vpn)  [ação: update="Atualizar config"]\n%s\n\n' "$titulo" "$corpo"
    return
  fi
  escolha=$(notify-send -r 5016 -a Polybar -i network-vpn -u normal -t 20000 \
    -A update="Atualizar config" "$titulo" "$corpo")
  [ "$escolha" = update ] || return 0

  # O botão: puxa a config do gateway e **relê** a config para dizer se mudou —
  # a saída crua do CLI ("Update configuration in progress.... /
  # startConfigUpdate->bNeedUpdate=1") não diz se aplicou. O `update-config`
  # bloqueia até o sync terminar; o `sleep` é folga para a config ser gravada.
  saida=$(timeout 30 "$bin" update-config 2>/dev/null | tr -d '\000' \
    | sed '/^start process/d;/^[[:space:]]*$/d' | head -4)
  sleep 3
  novo=$(ler_config "$bin")
  novo_ts=$(campo "$novo" 'Config Updated')
  if [ -z "$novo_ts" ]; then
    # a releitura não veio: mostra o que o CLI disse, sem inventar
    notificar 5016 network-vpn "Netskope · atualizar config" \
      "${saida:-sem resposta do stAgentCli}"
    return 0
  fi
  if [ "$novo_ts" != "$atualizado" ]; then
    notificar 5016 network-vpn "Netskope · config atualizada" \
      "Config Updated: $novo_ts
(antes: $atualizado)"
    return 0
  fi
  corpo="sem mudança — Config Updated segue $novo_ts"
  printf '%s\n' "$novo" | grep -qi 'configuration update' \
    && corpo="$corpo
o cliente segue anunciando atualização disponível"
  notificar 5016 network-vpn "Netskope · config (sem mudança)" "$corpo"
}

case "$1" in
  battery) detalhe_battery ;;
  wifi) detalhe_wifi ;;
  cpu) detalhe_cpu ;;
  memory) detalhe_memory ;;
  sound) detalhe_audio sink ;;
  mic) detalhe_audio source ;;
  clock) detalhe_clock ;;
  updates) detalhe_updates ;;
  bambu) detalhe_bambu ;;
  containers) detalhe_containers ;;
  internet) detalhe_internet ;;
  ping) detalhe_ping ;;
  github-status) detalhe_github_status ;;
  netskope) detalhe_netskope ;;
  bt) detalhe_bt "$2" ;;
  *)
    echo "uso: $0 <battery|wifi|cpu|memory|sound|mic|clock|updates|bambu|containers|internet|ping|github-status|netskope|bt>" >&2
    exit 1
    ;;
esac

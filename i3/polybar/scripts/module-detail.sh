#!/bin/sh
# Detalhes dos blocos da barra no clique: o que não cabe num módulo da polybar
# (top de processos, IP/SSID, saúde da bateria, dispositivo de áudio) vira uma
# notificação pelo xfce4-notifyd.
#
# Uso: module-detail.sh <battery|wifi|cpu|memory|sound|mic|clock|updates>
#
# O `-r` é fixo por assunto: clicar de novo no mesmo bloco **substitui** o
# cartão em vez de empilhar uma notificação por clique (o mesmo truque do
# battery-alert.sh).

notificar() {
  # id, icone, titulo, corpo
  # DETAIL_DRY=1 imprime em vez de notificar (usado no teste dos blocos)
  if [ -n "${DETAIL_DRY:-}" ]; then
    printf '== %s (%s)\n%s\n\n' "$3" "$2" "$4"
    return
  fi
  notify-send -r "$1" -a Polybar -i "$2" -u normal -t 10000 "$3" "$4"
}

# campo <texto> <chave>: imprime o valor de uma linha "chave: valor"
campo() {
  printf '%s\n' "$1" | sed -n "s/^ *$2: *//p" | head -1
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

  # nomes únicos (uma linha por arquitetura no `apt list`), com dois espaços
  lista=$(apt list --upgradable 2>/dev/null | sed -n 's#^\([^/]*\)/.*#\1#p' | sort -u | sed 's#^#  #')
  total=$(printf '%s\n' "$lista" | grep -c . || true)
  reboot="não"
  [ -e "${REBOOT_FILE:-/var/run/reboot-required}" ] && reboot="sim"

  if [ "$total" -eq 0 ]; then
    lista="  (nenhum)"
  else
    lista=$(printf '%s\n' "$lista" | head -8)
    [ "$total" -gt 8 ] && lista="$lista
  … e mais $((total - 8))"
  fi

  corpo="Pendentes: $total
Cache do apt: $idade atrás
Reboot: $reboot
$lista"
  notificar 5008 system-software-update "Atualizações · $total" "$corpo"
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

case "$1" in
  battery) detalhe_battery ;;
  wifi) detalhe_wifi ;;
  cpu) detalhe_cpu ;;
  memory) detalhe_memory ;;
  sound) detalhe_audio sink ;;
  mic) detalhe_audio source ;;
  clock) detalhe_clock ;;
  updates) detalhe_updates ;;
  *)
    echo "uso: $0 <battery|wifi|cpu|memory|sound|mic|clock|updates>" >&2
    exit 1
    ;;
esac

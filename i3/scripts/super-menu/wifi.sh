#!/bin/sh
# Submenu de Wifi do super menu (`super-menu/menu.sh`), modo script do rofi.
#
# Lista as redes visíveis (via `nmcli`, o NetworkManager do desktop) e conecta
# ao selecionar: rede aberta conecta direto; rede nova com segurança fecha o
# menu e abre um rofi de senha (`dmenu -password`) depois que o menu pai fecha;
# rede já salva conecta sem pedir senha. Rede em uso aparece marcada com `●` na
# cor de destaque do look; cadeado `󰌾` nas protegidas e chave `󰌆` nas que já têm
# senha/perfil salvo. A lista vem do cache do NetworkManager (instantâneo):
# o `nmcli device wifi list` SOZINHO não é instantâneo — por default ele faz
# `--rescan auto` (garante lista com no máximo 30 s e **espera o scan**, ~7 s,
# quando o cache venceu); por isso o list daqui usa `--rescan no` e quem pede
# scan é o `nmcli device wifi rescan` assíncrono disparado ao abrir, para a
# próxima abertura já vir fresca. `Ctrl+Backspace` volta ao menu raiz (quem
# trata é o menu.sh, pelo ROFI_DATA `wifi:menu:<n>`).
#
# Também abre direto pelo `super+shift+w` via `rofi-launcher.sh wifi`; aberto
# direto (sem o menu.sh) o `Ctrl+Backspace` não tem para onde subir — só `Esc`
# fecha.
#
# Uso: chamado pelo menu.sh (lê ROFI_INFO/ROFI_RETV do ambiente).

FOREGROUND=$(xrescat polybar.foreground '#CACACA' 2>/dev/null)
FOREGROUND=${FOREGROUND:-#CACACA}
ACCENT=$(xrescat wm.client.focused.color.border '#fba922' 2>/dev/null)
ACCENT=${ACCENT:-#fba922}
THEME=${ROFI_THEME:-$HOME/.i3/rofi/dialogs/listpick.rasi}
TAB=$(printf '\t')

escapa_markup() {
  printf '%s' "$1" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'
}

titulo() {
  printf '\0message\037<span foreground="%s">%s</span>\n' "$FOREGROUND" "$1"
}

notifica() {
  notify-send -a Wifi -i network-wireless "$1" "$2" >/dev/null 2>&1
}

# Lista as redes em cache, uma linha por SSID (dedup pelo AP de maior sinal):
#   emuso<TAB>sinal<TAB>ssid<TAB>seguranca
# Em uso primeiro, depois maior sinal.
lista_redes() {
  # `--rescan no`: lê o cache do NetworkManager na hora; sem isso o default
  # (`--rescan auto`) dispara e espera um scan quando a lista tem >30 s.
  nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY device wifi list --rescan no 2>/dev/null |
    awk '
      # O terse do nmcli escapa `:` e `\` com `\`; o split cuida dos dois.
      function split_terse(linha, arr,    n, i, c, cur, esc) {
        n = 0; cur = ""; esc = 0
        for (i = 1; i <= length(linha); i++) {
          c = substr(linha, i, 1)
          if (esc) { cur = cur c; esc = 0; continue }
          if (c == "\\") { esc = 1; continue }
          if (c == ":") { arr[++n] = cur; cur = ""; continue }
          cur = cur c
        }
        arr[++n] = cur
        return n
      }
      {
        split_terse($0, f)
        inuse = f[1]; ssid = f[2]; sinal = f[3]; sec = f[4]
        if (ssid == "") next
        if (!(ssid in melhor) || sinal + 0 > melhor[ssid]) {
          melhor[ssid] = sinal + 0
          seguranca[ssid] = sec
        }
        if (inuse ~ /\*/) emuso[ssid] = 1
      }
      END {
        for (s in melhor) {
          printf "%d\t%d\t%s\t%s\n", (s in emuso ? 1 : 0), melhor[s], s, seguranca[s]
        }
      }' |
    LC_ALL=C sort -t "$TAB" -k1,1nr -k2,2nr -k3,3
}

rede_em_uso() {
  alvo=$1
  lista_redes | while IFS="$TAB" read -r emuso _ ssid _; do
    if [ "$emuso" = "1" ] && [ "$ssid" = "$alvo" ]; then
      printf '1'
      break
    fi
  done
}

# SSIDs de todas as conexões Wi-Fi salvas (uma por linha), para marcar na lista
# as redes em que já temos senha/perfil salvo.
lista_ssids_salvos() {
  nmcli -t -f NAME,TYPE connection show 2>/dev/null |
    while IFS=: read -r nome tipo; do
      [ "$tipo" = "802-11-wireless" ] || continue
      nmcli -g 802-11-wireless.ssid connection show "$nome" 2>/dev/null | head -n 1
    done
}

# Nome da conexão salva para o SSID (vazio se o NetworkManager não conhece).
conexao_salva() {
  alvo=$1
  nmcli -t -f NAME,TYPE connection show 2>/dev/null |
    while IFS=: read -r nome tipo; do
      [ "$tipo" = "802-11-wireless" ] || continue
      ssid=$(nmcli -g 802-11-wireless.ssid connection show "$nome" 2>/dev/null | head -n 1)
      if [ "$ssid" = "$alvo" ]; then
        printf '%s\n' "$nome"
        break
      fi
    done
}

# --- menu ---

menu_wifi() {
  # Dispara o rescan para a próxima abertura (a lista atual vem do cache).
  nmcli device wifi rescan >/dev/null 2>&1 &

  redes=$(lista_redes)
  if [ -z "$redes" ]; then
    n=0
  else
    n=$(printf '%s\n' "$redes" | wc -l | tr -d ' ')
  fi

  printf '\0prompt\037Wifi\n'
  titulo 'Menu &gt; Wifi'
  # O contador vai no `data` para o menu.sh saber quantas linhas havia na
  # lista anterior ao voltar (rofi 2.0.0 só aplica `new-selection` até esse
  # tamanho; com poucas redes o menu.sh cai no fallback de ordem).
  printf '\0data\037wifi:menu:%s\n' "$n"
  printf '\0use-hot-keys\037true\n'
  printf '\0keep-selection\037true\n'
  printf '\0new-selection\0370\n'
  printf '\0no-custom\037true\n'
  printf '\0markup-rows\037true\n'

  if [ "$n" = 0 ]; then
    printf 'Nenhuma rede encontrada\0nonselectable\037true\n'
    return
  fi

  salvos=$(lista_ssids_salvos)
  printf '%s\n' "$redes" | while IFS="$TAB" read -r emuso sinal ssid seguranca; do
    [ -n "$ssid" ] || continue
    ssid_vis=$(escapa_markup "$ssid")
    ssid_b64=$(printf '%s' "$ssid" | base64 -w0)
    if [ -z "$seguranca" ] || [ "$seguranca" = "--" ]; then
      tipo=aberta
      cadeado=""
    else
      tipo=segura
      if printf '%s\n' "$salvos" | grep -Fxq -- "$ssid"; then
        # cadeado (rede protegida) + chave (senha/perfil já salvo)
        cadeado='  <span font_size="14pt">󰌾 󰌆</span>'
      else
        cadeado='  <span font_size="14pt">󰌾</span>'
      fi
    fi
    if [ "$emuso" = "1" ]; then
      printf '<span foreground="%s">●</span>  %s  (%s%%)%s\0meta\037%s wifi rede\037info\037wifi:net:%s:%s\n' \
        "$ACCENT" "$ssid_vis" "$sinal" "$cadeado" "$ssid" "$tipo" "$ssid_b64"
    else
      printf '   %s  (%s%%)%s\0meta\037%s wifi rede\037info\037wifi:net:%s:%s\n' \
        "$ssid_vis" "$sinal" "$cadeado" "$ssid" "$tipo" "$ssid_b64"
    fi
  done
}

# --- conexão ---

# Pede a senha num rofi dmenu (`-password`) e conecta. O menu pai fecha quando
# este script sai; o diálogo de senha abre depois numa subshell desligada.
# `perfil` vazio = rede nova (`nmcli device wifi connect`); preenchido =
# atualiza a PSK da conexão salva.
conecta_com_senha() {
  ssid=$1
  perfil=$2
  (
    sleep 0.2
    # O parser do `-theme-str` precisa de newline entre os blocos: sem isso o
    # primeiro `{ ... }` engole o resto como valor do último campo.
    senha=$(rofi -dmenu -password \
      -theme "$THEME" \
      -theme-str "* { ac: ${ACCENT}; }
entry { placeholder: \"Digite a senha…\"; }
textbox-prompt-colon { str: \"\"; }" \
      -p "Senha de ${ssid}" </dev/null) || exit 0
    [ -n "$senha" ] || exit 0
    if [ -n "$perfil" ]; then
      erro=$(nmcli connection modify "$perfil" wifi-sec.psk "$senha" 2>&1 &&
        nmcli -w 25 connection up "$perfil" 2>&1)
    else
      erro=$(nmcli -w 25 device wifi connect "$ssid" password "$senha" 2>&1)
    fi
    if [ $? -eq 0 ]; then
      notifica "Wi-Fi" "Conectado em ${ssid}"
    else
      notifica "Wi-Fi" "Falha ao conectar em ${ssid}: ${erro}"
    fi
  ) </dev/null >/dev/null 2>&1 &
  exit 0
}

conecta_rede() {
  tipo=$1
  ssid=$2

  # Já conectado nessa rede: só redesenha (não derruba a conexão atual).
  if [ "$(rede_em_uso "$ssid")" = "1" ]; then
    menu_wifi
    return
  fi

  perfil=$(conexao_salva "$ssid")
  if [ -n "$perfil" ]; then
    erro=$(nmcli -w 25 connection up "$perfil" 2>&1)
    if [ $? -eq 0 ]; then
      menu_wifi
    elif [ "$tipo" = "segura" ]; then
      # Rede salva mas o perfil não subiu (ex.: segredo sumiu): pede a senha
      # e atualiza o próprio perfil.
      conecta_com_senha "$ssid" "$perfil"
    else
      notifica "Wi-Fi" "Falha ao conectar em ${ssid}: ${erro}"
      menu_wifi
    fi
    return
  fi

  if [ "$tipo" = "aberta" ]; then
    erro=$(nmcli -w 25 device wifi connect "$ssid" 2>&1)
    if [ $? -eq 0 ]; then
      menu_wifi
    else
      notifica "Wi-Fi" "Falha ao conectar em ${ssid}: ${erro}"
      menu_wifi
    fi
    return
  fi

  conecta_com_senha "$ssid" ""
}

# --- despacho (ROFI_INFO) ---

info=${ROFI_INFO:-}
case "$info" in
  wifi:net:*)
    resto=${info#wifi:net:}
    tipo=${resto%%:*}
    b64=${resto#*:}
    ssid=$(printf '%s' "$b64" | base64 -d 2>/dev/null)
    if [ -n "$ssid" ]; then
      conecta_rede "$tipo" "$ssid"
    else
      menu_wifi
    fi
    ;;
  *)
    menu_wifi
    ;;
esac

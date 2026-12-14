# Biblioteca comum dos módulos de Bluetooth (barra e clique).
# POSIX sh: é carregada pelo `bt-device-status.sh` e pelo `module-detail.sh`.
#
# Papel -> padrão (regex ERE) contra o **Alias** do `bluetoothctl devices`:
#   - env `BT_HEADSET`/`BT_MOUSE`/`BT_KEYBOARD` vence (override por máquina);
#   - depois a chave `bt.headset`/`bt.mouse`/`bt.keyboard` do Xresources;
#   - por último o default daqui (o da máquina de referência).
# Nada é fixo em nome de aparelho na leitura de bateria: as fontes são
# consultadas em ordem, para o MAC/alias casado (ver `bt_battery`).

bt_resolve() {
  BT_PATTERN=""
  BT_PATTERN_SOURCE=""
  BT_PATTERN_ERRO=""
  _bt_role=${1:-}

  case "$_bt_role" in
    headset)  _bt_var=BT_HEADSET;  _bt_key=bt.headset;  _bt_def='TUNE|EDIFIER' ;;
    mouse)    _bt_var=BT_MOUSE;    _bt_key=bt.mouse;    _bt_def='MX' ;;
    keyboard) _bt_var=BT_KEYBOARD; _bt_key=bt.keyboard; _bt_def='AnnePro2' ;;
    *)
      BT_PATTERN_ERRO="papel desconhecido: '$_bt_role'"
      return 1
      ;;
  esac

  eval "_bt_val=\${$_bt_var:-}"
  if [ -n "$_bt_val" ]; then
    BT_PATTERN=$_bt_val
    BT_PATTERN_SOURCE="env $_bt_var"
    return 0
  fi

  # sem default no xrescat para distinguir "chave ausente" (rc=1) de "sem
  # display" (rc≠0) — nesse último cai no default e guarda o aviso pro clique.
  _bt_xr=$(xrescat "$_bt_key" 2>/dev/null)
  _bt_rc=$?
  if [ "$_bt_rc" -eq 0 ] && [ -n "$_bt_xr" ]; then
    BT_PATTERN=$_bt_xr
    BT_PATTERN_SOURCE="xrdb $_bt_key"
    return 0
  fi

  BT_PATTERN=$_bt_def
  BT_PATTERN_SOURCE="default do script"
  if [ "$_bt_rc" -ne 0 ] && [ "$_bt_rc" -ne 1 ]; then
    BT_PATTERN_ERRO="xrescat falhou (rc $_bt_rc) em '$_bt_key' — sem DISPLAY/xrdb? usando o default"
  fi
  return 0
}

# Nomes (Alias) dos devices pareados, um por linha.
bt_known_names() {
  bluetoothctl devices 2>/dev/null | sed -n 's/^Device [^ ]*  *//p'
}

bt_is_connected() {
  bluetoothctl info "$1" 2>/dev/null | grep -q 'Connected: yes'
}

# Casa o padrão SÓ no Alias (não no MAC nem no "Device"), preferindo um device
# conectado se mais de um casar. Deixa BT_MAC, BT_ALIAS, BT_MATCH_COUNT.
# Retorno: 0 achou, 1 não achou, 2 padrão vazio.
bt_lookup() {
  BT_MAC=""
  BT_ALIAS=""
  BT_MATCH_COUNT=0
  _bt_padrao=$1
  [ -n "$_bt_padrao" ] || return 2

  _bt_linhas=$(bluetoothctl devices 2>/dev/null)
  _bt_n=0
  _bt_first_mac=""
  _bt_first_alias=""
  while IFS= read -r _bt_linha; do
    case "$_bt_linha" in
      "Device "*) ;;
      *) continue ;;
    esac
    _bt_rest=${_bt_linha#Device }
    _bt_mac=${_bt_rest%% *}
    case "$_bt_rest" in
      *" "*) _bt_alias=${_bt_rest#* } ;;
      *) _bt_alias="" ;;
    esac
    printf '%s\n' "$_bt_alias" | grep -Eq -- "$_bt_padrao" || continue
    _bt_n=$((_bt_n + 1))
    if [ -z "$_bt_first_mac" ]; then
      _bt_first_mac=$_bt_mac
      _bt_first_alias=$_bt_alias
    fi
    if [ -z "$BT_MAC" ] && bt_is_connected "$_bt_mac"; then
      BT_MAC=$_bt_mac
      BT_ALIAS=$_bt_alias
    fi
  done <<EOF
$_bt_linhas
EOF

  BT_MATCH_COUNT=$_bt_n
  [ "$_bt_n" -gt 0 ] || return 1
  if [ -z "$BT_MAC" ]; then
    BT_MAC=$_bt_first_mac
    BT_ALIAS=$_bt_first_alias
  fi
  return 0
}

# Lê a bateria para o device casado, em ordem de confiança:
#   1) BlueZ: `bluetoothctl info <MAC>` -> Battery Percentage (ao vivo)
#   2) UPower: casa por serial (MAC) ou native-path dev_<MAC>; dá percentage e
#      state (charging/discharging) — cobre o HID++ (hidpp_battery_N) sem solaar
#   3) solaar: só último recurso, por nome (`solaar show "<alias>"`), se ainda
#      não houver percentual e o device estiver conectado
# Args: $1=MAC, $2=alias, $3=conectado (yes/no, default yes).
# Deixa BT_BATT_PCT, BT_BATT_STATE (pt-BR, se conhecido), BT_BATT_SOURCE,
# BT_CHARGING (yes/vazio). Retorna 0 se achou percentual.
bt_battery() {
  BT_BATT_PCT=""
  BT_BATT_STATE=""
  BT_BATT_SOURCE=""
  BT_CHARGING=""
  _bt_mac=$1
  _bt_alias=${2:-}
  _bt_conn=${3:-yes}
  [ -n "$_bt_mac" ] || return 1

  _bt_info=$(bluetoothctl info "$_bt_mac" 2>/dev/null)
  _bt_pct=$(printf '%s\n' "$_bt_info" |
    sed -n 's/.*Battery Percentage: 0x[0-9a-fA-F]* (\([0-9]\{1,3\}\)).*/\1/p' |
    head -1)
  if [ -n "$_bt_pct" ]; then
    BT_BATT_PCT=$_bt_pct
    BT_BATT_SOURCE="BlueZ"
  fi

  _bt_mac_l=$(printf '%s' "$_bt_mac" | tr '[:upper:]' '[:lower:]')
  _bt_mac_u=$(printf '%s' "$_bt_mac_l" | tr ':' '_')
  for _bt_dev in $(upower -e 2>/dev/null); do
    case "$_bt_dev" in
      *line_power*|*DisplayDevice*) continue ;;
    esac
    _bt_ui=$(upower -i "$_bt_dev" 2>/dev/null)
    _bt_serial=$(printf '%s\n' "$_bt_ui" |
      sed -n 's/^ *serial: *//p' | head -1 | tr '[:upper:]' '[:lower:]')
    _bt_native=$(printf '%s\n' "$_bt_ui" |
      sed -n 's/^ *native-path: *//p' | head -1 | tr '[:upper:]' '[:lower:]')
    _bt_casou=no
    [ "$_bt_serial" = "$_bt_mac_l" ] && _bt_casou=yes
    case "$_bt_native" in
      *"dev_${_bt_mac_u}"*) _bt_casou=yes ;;
    esac
    [ "$_bt_casou" = yes ] || continue

    _bt_upct=$(printf '%s\n' "$_bt_ui" |
      sed -n 's/^ *percentage: *\([0-9]\{1,3\}\)%.*/\1/p' | head -1)
    _bt_ustate=$(printf '%s\n' "$_bt_ui" |
      sed -n 's/^ *state: *//p' | head -1)
    if [ -z "$BT_BATT_PCT" ] && [ -n "$_bt_upct" ]; then
      BT_BATT_PCT=$_bt_upct
      BT_BATT_SOURCE="UPower"
    fi
    case "$_bt_ustate" in
      charging)
        BT_BATT_STATE="carregando"
        BT_CHARGING=yes
        ;;
      discharging) BT_BATT_STATE="descarregando" ;;
      fully-charged) BT_BATT_STATE="cheia" ;;
    esac
    break
  done

  if [ -z "$BT_BATT_PCT" ] && [ "$_bt_conn" = yes ] && [ -n "$_bt_alias" ] &&
    command -v solaar >/dev/null 2>&1; then
    _bt_sol=$(timeout 12 solaar show "$_bt_alias" 2>/dev/null)
    _bt_pct=$(printf '%s\n' "$_bt_sol" |
      grep -oE 'Battery: [0-9]+%' | tail -1 | grep -oE '[0-9]+')
    if [ -n "$_bt_pct" ]; then
      BT_BATT_PCT=$_bt_pct
      BT_BATT_SOURCE="solaar"
      if [ -z "$BT_BATT_STATE" ]; then
        if printf '%s\n' "$_bt_sol" | grep -qE 'BatteryStatus\.(CHARGING|RECHARGING)'; then
          BT_BATT_STATE="carregando"
          BT_CHARGING=yes
        elif printf '%s\n' "$_bt_sol" | grep -qE 'BatteryStatus\.DISCHARGING'; then
          BT_BATT_STATE="descarregando"
        fi
      fi
    fi
  fi

  [ -n "$BT_BATT_PCT" ]
}

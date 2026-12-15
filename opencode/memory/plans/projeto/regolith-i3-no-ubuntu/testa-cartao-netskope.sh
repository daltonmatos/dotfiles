#!/bin/sh
# Testa o cartão do clique esquerdo do módulo do Netskope (`module-detail.sh
# netskope`) **sem tocar no cliente real**: monta um `stAgentCli` de mentira
# (com estado) e um `notify-send` de mentira (que simula o clique no botão).
#
# Por que existe: o caminho "a config MUDOU" não dá pra provocar no cliente de
# verdade (quem decide é o gateway), e rodar o `update-config` real mexe no
# cliente corporativo. Aqui os 4 caminhos rodam em segundos, sem clique.
#
# Uso: testa-cartao-netskope.sh [module-detail.sh]
#   Default: ~/.i3/polybar/scripts/module-detail.sh (o symlink do dotfiles).
#
# O script **regenera** a cópia do `module-detail.sh` a cada execução (troca só
# a linha do binário), então não existe cópia velha pra desatualizar. Sai 0 se
# os 4 casos baterem; 1 se algum divergir (aí imprime o cartão recebido).

set -u

DETAIL=${1:-$HOME/.i3/polybar/scripts/module-detail.sh}
if [ ! -x "$DETAIL" ]; then
  echo "não achei o module-detail.sh em: $DETAIL" >&2
  exit 2
fi

T=$(mktemp -d) || exit 2
trap 'rm -rf "$T"' EXIT INT TERM
mkdir -p "$T/bin"

# ---- o "CLI" falso: show-pa, show-config (com estado) e update-config --------
cat > "$T/stAgentCli" <<'STUB'
#!/bin/sh
S=$NS_STUB_STATE
case "$1" in
  show-pa)
    printf '\n\tStatus: Connected (User Tunnel)\n'
    printf '\tSent: 1048576 bytes\n\tReceived: 2097152 bytes\n' ;;
  show-config)
    ts=$(cat "$S" 2>/dev/null || printf '%s' "$NS_STUB_TS")
    printf '\tGateway: gw.exemplo.com\n'
    printf '\tGateway IP: 10.0.0.1, POP: BR-TEST\n'
    printf '\tOrganization: Org de Teste\n'
    printf '\tClient Configuration: [CC] - Linux\n'
    printf '\tTunnel Protocol: DTLS\n'
    printf '\tPrivate Access: Connected (User Tunnel)\n'
    printf '\tPrivate Access Gateway IP: 10.0.0.2\n'
    printf '\tTraffic Steering Type: All Web Traffic\n'
    printf '\tConfig Updated: %s\n' "$ts"
    # o aviso só aparece enquanto a "config nova" não foi aplicada
    [ -f "$S" ] || printf '\tconfiguration update avaliable.\n' ;;
  update-config)
    printf '%s\n' "$NS_STUB_NEWTS" > "$S"
    printf 'Update configuration in progress....\n'
    printf 'startConfigUpdate->bNeedUpdate=1\n' ;;
esac
STUB
chmod +x "$T/stAgentCli"

# ---- o "notify-send" falso: registra o cartão e simula o clique -------------
cat > "$T/bin/notify-send" <<'STUB'
#!/bin/sh
printf '%s\n' "$@" >> "$NS_STUB_CARDS"
printf -- '----\n' >> "$NS_STUB_CARDS"
[ -n "$NS_STUB_CLIQUE" ] && printf '%s\n' "$NS_STUB_CLIQUE"
exit 0
STUB
chmod +x "$T/bin/notify-send"

# ---- a cópia do script, apontando pro CLI de mentira ------------------------
sed "s#^\( *\)bin=/opt/netskope/stagent/stAgentCli#\1bin=$T/stAgentCli#" \
  "$DETAIL" > "$T/detail.sh"
chmod +x "$T/detail.sh"
cp "$(dirname "$DETAIL")/bt-lib.sh" "$T/" 2>/dev/null

# ---- os casos ---------------------------------------------------------------
FALHAS=0

# caso <nome> <novo Config Updated> <o que o botão responde> <esperados...>
caso() {
  nome=$1 novo=$2 clique=$3
  shift 3
  : > "$T/cards"
  rm -f "$T/state"
  env PATH="$T/bin:$PATH" \
      NS_STUB_STATE="$T/state" NS_STUB_CARDS="$T/cards" \
      NS_STUB_TS='13:30:43, 15th Dec, 2026' \
      NS_STUB_NEWTS="$novo" NS_STUB_CLIQUE="$clique" \
      "$T/detail.sh" netskope >/dev/null 2>&1
  faltou=
  for esperado in "$@"; do
    grep -qF -- "$esperado" "$T/cards" || faltou="$faltou
      esperava: $esperado"
  done
  if [ -z "$faltou" ]; then
    echo "  ok    $nome"
  else
    echo "  FALHA $nome$faltou"
    echo "        cartão recebido:"
    grep -v '^-\+$\|^-r$\|^5016$\|^-a$\|^Polybar$\|^-i$\|^network-vpn$\|^-u$\|^normal$\|^-t$\|^[0-9]*$' \
      "$T/cards" | sed 's/^/          /'
    FALHAS=$((FALHAS + 1))
  fi
}

echo "cartão do Netskope ($DETAIL):"
# o botão responde "update" nos 3 primeiros (é o nome da ação do notify-send)
caso 'botão: config sem mudança' '13:30:43, 15th Dec, 2026' update \
  'Netskope · config (sem mudança)' \
  'sem mudança — Config Updated segue 13:30:43, 15th Dec, 2026'
caso 'botão: config mudou' '14:20:11, 15th Dec, 2026' update \
  'Netskope · config atualizada' \
  'Config Updated: 14:20:11, 15th Dec, 2026' \
  '(antes: 13:30:43, 15th Dec, 2026)'
caso 'botão: releitura não veio (cai no que o CLI disse)' '' update \
  'startConfigUpdate->bNeedUpdate=1'
# sem clique: o cartão sai com o botão fixo e nada mais acontece
caso 'cartão com o botão fixo' '14:20:11, 15th Dec, 2026' '' \
  'Netskope · Connected' \
  'IP: 10.0.0.1  ·  POP: BR-TEST'
# e o cartão sem clique NÃO pode ter rodado o update (1 cartão só)
if [ "$(grep -c '^----$' "$T/cards")" = 1 ] \
   && ! grep -q 'config (sem mudança)\|config atualizada' "$T/cards"; then
  echo '  ok    sem clique: um cartão só, sem update-config'
else
  echo '  FALHA sem clique: rodou o update-config à toa'
  FALHAS=$((FALHAS + 1))
fi

echo
if [ "$FALHAS" = 0 ]; then
  echo 'tudo ok'
  exit 0
fi
echo "$FALHAS caso(s) divergiu(ram)"
exit 1

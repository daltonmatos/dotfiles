#!/usr/bin/env bash
#
# Módulo `gpg-key-status` da polybar: quantos dias faltam para a chave expirar.
#
# Duas regras que vieram de um incidente (14ª rodada, 2026-12-14):
#
#  1. **Não invocar o gpg a cada rodada.** O dado (a validade) é estático; agora o
#     valor fica num **cache** com TTL longo e o gpg só é consultado quando o cache
#     vence. Um processo `gpg` a cada 5 s é desperdício — e é tráfego que não se
#     quer no agente de um cartão.
#  2. **Sempre com `--batch`**: listar chaves nunca deve pedir PIN. Sem isso,
#     qualquer mudança de estado do agente pode fazer o `pinentry` aparecer por
#     causa de um módulo de barra.
#
# O valor sai de `--with-colons` (não depende do idioma: o texto normal muda com o
# locale — "expires" × "expira") e é o **menor** vencimento entre a chave primária
# e as subchaves (nesta chave a primária não expira; as subchaves, sim).
set -u

KEY_EMAIL="${1:-}"
[ -n "$KEY_EMAIL" ] || { printf '\n'; exit 0; }

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/i3-gpg-key-expire"
CACHE_FILE="$CACHE_DIR/$(printf '%s' "$KEY_EMAIL" | tr -c 'A-Za-z0-9@._-' '_')"
TTL_SECONDS=$((12 * 60 * 60))   # 12 h
NOW_SECONDS=$(date +%s)
ONE_DAY_SECONDS=$((60 * 60 * 24))

# Menor vencimento **futuro** entre primária e subchaves (vazio = nenhuma expira
# ou só há vencimentos passados). O `--with-colons` lista também as subchaves
# revogadas/expiradas que a listagem normal esconde — por isso os filtros.
fetch_expire_epoch() {
  timeout 10 gpg --batch --no-tty --with-colons --fixed-list-mode -k "$KEY_EMAIL" 2>/dev/null \
    | awk -F: -v now="$(date +%s)" '
        ($1 == "pub" || $1 == "sub" || $1 == "ssb") \
        && $2 != "r" && $2 != "e" && $7 != "" && $7 + 0 > now { print $7 }' \
    | sort -n | head -1
}

# 1) O cache ainda vale?
EXPIRE_EPOCH=""
if [ -f "$CACHE_FILE" ]; then
  _ts=$(stat -c %Y "$CACHE_FILE" 2>/dev/null || echo 0)
  [ $((NOW_SECONDS - _ts)) -lt "$TTL_SECONDS" ] && EXPIRE_EPOCH=$(cat "$CACHE_FILE" 2>/dev/null)
fi

# 2) Venceu: consulta o gpg. Se falhar, mantém o valor antigo (a barra não pisca
#    por causa de um agente ocupado).
if [ -z "$EXPIRE_EPOCH" ]; then
  _novo=$(fetch_expire_epoch || true)
  if [ -n "${_novo:-}" ]; then
    mkdir -p "$CACHE_DIR" 2>/dev/null
    printf '%s\n' "$_novo" > "$CACHE_FILE" 2>/dev/null
    EXPIRE_EPOCH="$_novo"
  elif [ -f "$CACHE_FILE" ]; then
    EXPIRE_EPOCH=$(cat "$CACHE_FILE" 2>/dev/null)
  fi
fi

# Sem validade conhecida → módulo vazio.
[ -n "$EXPIRE_EPOCH" ] || { printf '\n'; exit 0; }

EXPIRES_IN=$(( (EXPIRE_EPOCH - NOW_SECONDS) / ONE_DAY_SECONDS ))

if [ ${EXPIRES_IN} -gt 60 ];then
    echo ""
    exit 0
fi
if [ ${EXPIRES_IN} -le 7 ];then
  echo "%{+u}%{B#ef5450}%{u#ef5350}  ${EXPIRES_IN}d %{u- B-}%{-u}"
elif [ ${EXPIRES_IN} -le 30 ];then
  echo "%{+u}%{u#ef5350}  ${EXPIRES_IN}d %{u-}%{-u}"
else
  echo " ${EXPIRES_IN}d"
fi

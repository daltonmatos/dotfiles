#!/usr/bin/env bash
# Instala o monitor-input-switch nesta máquina (script, regra udev e config).
# Uso: sudo ./install.sh --input-code 0x0090 [--trigger-id 046d:b034] \
#        [--trigger-vendor 046d --trigger-product b034] [--trigger-reason nome] \
#        [--monitor-name "LG HDR WFHD"] [--force]
#
# A config vai para ~/.config/monitor-input-switch.conf do usuário que chamou o
# sudo (ficando editável sem sudo); a regra udev gerada passa esse caminho para
# o script via --config. O script em si fica em /usr/local/sbin (root-owned),
# porque o udev o executa como root.
#
# Gatilho (padrão): mouse MX Master 3S — vendor 046d, product b034. Passe
# --trigger-id/--trigger-vendor/--trigger-product para escolher outro
# dispositivo Bluetooth; a regra udev só dispara para UMA combinação (gatilho
# único).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_DEST="/usr/local/sbin/monitor-input-switch"
RULES_DEST="/etc/udev/rules.d/99-monitor-input-switch.rules"
RULES_TEMPLATE="${SCRIPT_DIR}/99-monitor-input-switch.rules.in"

INPUT_CODE=""
MONITOR_NAME="LG HDR WFHD"
TRIGGER_VENDOR="046d"
TRIGGER_PRODUCT="b034"
TRIGGER_REASON=""
FORCE=0

normalize_hex4() {
  local value="${1,,}"
  if [[ ! "${value}" =~ ^[0-9a-f]{1,4}$ ]]; then
    echo "valor hex inválido (esperado 1-4 dígitos hex, ex.: 046d): '$1'" >&2
    exit 1
  fi
  printf '%04x' "$((16#${value}))"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --input-code)
      INPUT_CODE="${2:-}"
      shift 2
      ;;
    --monitor-name)
      MONITOR_NAME="${2:-}"
      shift 2
      ;;
    --trigger-id)
      trigger_id="${2:-}"
      if [[ ! "${trigger_id}" =~ ^[^:]+:[^:]+$ ]]; then
        echo "use VENDOR:PRODUCT (ex.: 046d:b034): '${trigger_id}'" >&2
        exit 1
      fi
      trigger_vendor="$(normalize_hex4 "${trigger_id%%:*}")"
      trigger_product="$(normalize_hex4 "${trigger_id##*:}")"
      shift 2
      TRIGGER_VENDOR="${trigger_vendor}"
      TRIGGER_PRODUCT="${trigger_product}"
      ;;
    --trigger-vendor)
      TRIGGER_VENDOR="$(normalize_hex4 "${2:-}")"
      shift 2
      ;;
    --trigger-product)
      TRIGGER_PRODUCT="$(normalize_hex4 "${2:-}")"
      shift 2
      ;;
    --trigger-reason)
      TRIGGER_REASON="${2:-}"
      shift 2
      ;;
    --force)
      FORCE=1
      shift
      ;;
    -h|--help)
      sed -n '2,17p' "$0"
      exit 0
      ;;
    *)
      echo "opção desconhecida: $1" >&2
      exit 1
      ;;
  esac
done

if [[ -z "${TRIGGER_REASON}" ]]; then
  if [[ "${TRIGGER_VENDOR}" == "046d" && "${TRIGGER_PRODUCT}" == "b034" ]]; then
    TRIGGER_REASON="mx-master-3s"
  else
    TRIGGER_REASON="trigger"
  fi
fi
if [[ ! "${TRIGGER_REASON}" =~ ^[A-Za-z0-9._-]+$ ]]; then
  echo "trigger-reason inválido (use letras, números, ., _, -): '${TRIGGER_REASON}'" >&2
  exit 1
fi

if [[ "${EUID}" -ne 0 ]]; then
  echo "rode com sudo: sudo $0 --input-code 0x0090" >&2
  exit 1
fi

TARGET_USER="${SUDO_USER:-}"
if [[ -z "${TARGET_USER}" || "${TARGET_USER}" == "root" ]]; then
  echo "rode via sudo a partir do seu usuário (SUDO_USER não definido)" >&2
  exit 1
fi
TARGET_HOME="$(getent passwd "${TARGET_USER}" | cut -d: -f6)"
TARGET_GROUP="$(id -gn "${TARGET_USER}")"
if [[ -z "${TARGET_HOME}" || ! -d "${TARGET_HOME}" ]]; then
  echo "não achei o home de ${TARGET_USER}" >&2
  exit 1
fi
CONF_DEST="${TARGET_HOME}/.config/monitor-input-switch.conf"

if [[ -z "${INPUT_CODE}" && ( ! -f "${CONF_DEST}" || "${FORCE}" -eq 1 ) ]]; then
  echo "informe --input-code (0x0090 para HDMI-1, 0x0091 para HDMI-2)" >&2
  exit 1
fi

TMP_CONF=""
TMP_RULES=""
cleanup() {
  [[ -n "${TMP_CONF}" ]] && rm -f "${TMP_CONF}"
  [[ -n "${TMP_RULES}" ]] && rm -f "${TMP_RULES}"
}
trap cleanup EXIT

install -D -m 0755 "${SCRIPT_DIR}/monitor-input-switch" "${SCRIPT_DEST}"

if [[ ! -f "${CONF_DEST}" || "${FORCE}" -eq 1 ]]; then
  TMP_CONF="$(mktemp)"
  cat > "${TMP_CONF}" <<EOF
# Configuração do monitor-input-switch (arquivo do usuário, editável sem sudo).

# Código da entrada HDMI desta máquina no canal lateral LG (VCP xF4):
#   0x0090 = HDMI-1
#   0x0091 = HDMI-2
INPUT_CODE=${INPUT_CODE}

# Trecho do nome do monitor no EDID, para achar o barramento I2C automaticamente.
MONITOR_NAME=${MONITOR_NAME}

# Debounce (segundos) para eventos repetidos/rapidamente.
DEBOUNCE_SECONDS=3
EOF
  if [[ ! -d "${TARGET_HOME}/.config" ]]; then
    install -d -m 0700 -o "${TARGET_USER}" -g "${TARGET_GROUP}" "${TARGET_HOME}/.config"
  fi
  install -m 0644 -o "${TARGET_USER}" -g "${TARGET_GROUP}" "${TMP_CONF}" "${CONF_DEST}"
  echo "config criada em ${CONF_DEST} (INPUT_CODE=${INPUT_CODE})"
else
  echo "config mantida em ${CONF_DEST} (use --force para sobrescrever)"
fi

TMP_RULES="$(mktemp)"
sed \
  -e "s|@CONFIG_PATH@|${CONF_DEST}|g" \
  -e "s|@TRIGGER_VENDOR@|${TRIGGER_VENDOR}|g" \
  -e "s|@TRIGGER_PRODUCT@|${TRIGGER_PRODUCT}|g" \
  -e "s|@TRIGGER_REASON@|${TRIGGER_REASON}|g" \
  "${RULES_TEMPLATE}" > "${TMP_RULES}"
install -D -m 0644 "${TMP_RULES}" "${RULES_DEST}"

udevadm control --reload-rules
echo "instalado: ${SCRIPT_DEST}, ${RULES_DEST}"
echo "gatilho udev: vendor=${TRIGGER_VENDOR} product=${TRIGGER_PRODUCT} reason=${TRIGGER_REASON}"
echo "teste manual: sudo ${SCRIPT_DEST} --config ${CONF_DEST} --dry-run --force --verbose"

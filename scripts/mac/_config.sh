#!/usr/bin/env bash
# Carga config.env desde la raíz del repositorio. Lo usan los demás scripts de Mac.
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CONFIG="$REPO_DIR/config.env"

if [ ! -f "$CONFIG" ]; then
  echo "No existe config.env. Créalo con: cp config.example.env config.env"
  exit 1
fi

# shellcheck disable=SC1090
source "$CONFIG"

EC2_USER="${EC2_USER:-admin}"
LOCAL_PORT="${LOCAL_PORT:-3000}"

if [ -z "${EC2_IP:-}" ] || [ "$EC2_IP" = "0.0.0.0" ]; then
  echo "Configura EC2_IP en config.env con la IP pública de la instancia."
  exit 1
fi

if [ ! -f "$KEY_PATH" ]; then
  echo "No encuentro la llave en: $KEY_PATH"
  exit 1
fi

chmod 400 "$KEY_PATH" 2>/dev/null || true

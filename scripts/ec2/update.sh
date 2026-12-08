#!/usr/bin/env bash
# Actualiza Open WebUI (imagen nueva) y Ollama. Usuarios y chats se conservan.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "Descargando la última imagen de Open WebUI..."
docker pull ghcr.io/open-webui/open-webui:main
bash "$SCRIPT_DIR/open-webui-run.sh"

echo "Actualizando Ollama..."
curl -fsSL https://ollama.com/install.sh | sh

echo "Actualización completa."

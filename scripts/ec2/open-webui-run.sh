#!/usr/bin/env bash
# Crea (o recrea) el contenedor de Open WebUI conectado a Ollama nativo.
# Lo usan setup.sh y update.sh. Los datos viven en el volumen "open-webui".
set -euo pipefail

DOCKER="docker"
if ! docker info >/dev/null 2>&1; then
  DOCKER="sudo docker"
fi

$DOCKER volume create open-webui >/dev/null

if $DOCKER ps -a --format '{{.Names}}' | grep -qx open-webui; then
  echo "Eliminando contenedor anterior (los datos se conservan en el volumen)..."
  $DOCKER rm -f open-webui >/dev/null
fi

$DOCKER run -d --name open-webui \
  --network host \
  -e OLLAMA_BASE_URL=http://127.0.0.1:11434 \
  -e HOST=127.0.0.1 \
  -e PORT=8080 \
  -e ENABLE_OPENAI_API=false \
  -v open-webui:/app/backend/data \
  --restart unless-stopped \
  ghcr.io/open-webui/open-webui:main

echo "Open WebUI creado. Escucha en 127.0.0.1:8080 (usa el túnel SSH para verlo)."

#!/usr/bin/env bash
# Apaga Open WebUI y Ollama dentro de la EC2. Los datos se conservan.
set -euo pipefail

echo "Apagando Open WebUI..."
docker stop open-webui >/dev/null || true

echo "Apagando Ollama..."
sudo systemctl stop ollama

echo "Servicios detenidos. Recuerda detener la instancia en AWS (Stop, no Terminate) si no la vas a usar."

#!/usr/bin/env bash
# Muestra el estado de los servicios, modelos y memoria.
set -uo pipefail

echo "== Ollama: $(systemctl is-active ollama)"
echo
echo "== Contenedor Open WebUI"
docker ps -a --filter name=open-webui --format 'table {{.Names}}\t{{.Status}}'
echo
echo "== Modelos descargados"
ollama list
echo
echo "== Modelos cargados en memoria"
ollama ps
echo
echo "== Memoria y swap"
free -h
echo
echo "== Puertos (deben estar en 127.0.0.1)"
sudo ss -tlnp | grep -E ':8080|:11434' || echo "Ningún servicio escuchando."

#!/usr/bin/env bash
# Enciende Ollama y Open WebUI dentro de la EC2.
set -euo pipefail

echo "Encendiendo Ollama..."
sudo systemctl start ollama

echo "Encendiendo Open WebUI..."
docker start open-webui >/dev/null

echo -n "Esperando a Open WebUI"
for _ in $(seq 1 60); do
  if curl -s http://127.0.0.1:8080/health >/dev/null 2>&1; then
    echo " listo."
    echo "Abre el túnel desde tu Mac y entra a http://localhost:3000"
    exit 0
  fi
  echo -n "."
  sleep 2
done

echo
echo "Open WebUI todavía no responde. Revisa: docker logs --tail 50 open-webui"
exit 1

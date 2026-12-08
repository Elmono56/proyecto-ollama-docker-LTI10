#!/usr/bin/env bash
# Crea el túnel SSH y abre Open WebUI en el navegador.
# Uso:  ./scripts/mac/tunel.sh   (Control+C para cerrarlo)
set -euo pipefail
source "$(dirname "$0")/_config.sh"

echo "Túnel activo: http://localhost:$LOCAL_PORT  ->  $EC2_IP:8080"
echo "Deja esta ventana abierta. Control+C para cerrar el túnel."

# Abre el navegador unos segundos después de levantar el túnel
( sleep 3 && open "http://localhost:$LOCAL_PORT" ) &

ssh -i "$KEY_PATH" -N -L "$LOCAL_PORT:127.0.0.1:8080" "$EC2_USER@$EC2_IP"

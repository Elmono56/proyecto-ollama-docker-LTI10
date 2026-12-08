#!/usr/bin/env bash
# Copia los scripts de scripts/ec2 a la instancia (~/scripts).
# Uso:  ./scripts/mac/subir-scripts.sh
set -euo pipefail
source "$(dirname "$0")/_config.sh"

scp -i "$KEY_PATH" -r "$REPO_DIR/scripts/ec2" "$EC2_USER@$EC2_IP:~/scripts"
ssh -i "$KEY_PATH" "$EC2_USER@$EC2_IP" 'chmod +x ~/scripts/*.sh'

echo "Scripts copiados a ~/scripts en la instancia."
echo "Dentro de la EC2: bash ~/scripts/setup.sh (instalación) o bash ~/scripts/start.sh"

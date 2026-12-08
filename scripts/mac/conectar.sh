#!/usr/bin/env bash
# Abre una sesión SSH en la EC2.
# Uso:  ./scripts/mac/conectar.sh
set -euo pipefail
source "$(dirname "$0")/_config.sh"

ssh -i "$KEY_PATH" "$EC2_USER@$EC2_IP"

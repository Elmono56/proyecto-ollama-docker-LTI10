#!/usr/bin/env bash
# Instalación completa en una EC2 Debian nueva (usuario admin).
# Instala utilidades, 4 GB de swap, Ollama + smollm2:360m, Docker y Open WebUI.
# Uso:  bash setup.sh
set -euo pipefail

MODEL="${MODEL:-smollm2:360m}"
SWAP_SIZE="${SWAP_SIZE:-4G}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "==> 1/5 Actualizando Debian e instalando utilidades"
sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get -y upgrade
sudo apt-get install -y curl ca-certificates zstd htop
sudo timedatectl set-timezone America/Costa_Rica || true

echo "==> 2/5 Configurando swap de ${SWAP_SIZE}"
if ! sudo swapon --show | grep -q /swapfile; then
  sudo fallocate -l "$SWAP_SIZE" /swapfile
  sudo chmod 600 /swapfile
  sudo mkswap /swapfile
  sudo swapon /swapfile
  grep -q '^/swapfile ' /etc/fstab || echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
else
  echo "    El swap ya existe, se omite."
fi
echo 'vm.swappiness=10' | sudo tee /etc/sysctl.d/99-swappiness.conf >/dev/null
sudo sysctl --system >/dev/null

echo "==> 3/5 Instalando Ollama y descargando ${MODEL}"
if ! command -v ollama >/dev/null 2>&1; then
  curl -fsSL https://ollama.com/install.sh | sh
fi
for _ in $(seq 1 30); do
  curl -s http://127.0.0.1:11434 >/dev/null && break
  sleep 2
done
ollama pull "$MODEL"

echo "==> 4/5 Instalando Docker Engine"
if ! command -v docker >/dev/null 2>&1; then
  sudo install -m 0755 -d /etc/apt/keyrings
  sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
  sudo chmod a+r /etc/apt/keyrings/docker.asc
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
    | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
  sudo apt-get update
  sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
fi
sudo usermod -aG docker "$USER"

echo "==> 5/5 Desplegando Open WebUI"
bash "$SCRIPT_DIR/open-webui-run.sh"

echo
echo "Listo. Sal con 'exit' y vuelve a entrar para usar docker sin sudo."
echo "Luego, desde tu Mac, abre el túnel con scripts/mac/tunel.sh"
echo "La primera carga de Open WebUI puede tardar unos minutos."

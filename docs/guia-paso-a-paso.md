# Guía paso a paso

Instalación manual completa. El script `scripts/ec2/setup.sh` automatiza los pasos 3 a 6.

## Paso 1: crear la instancia EC2

En la consola de AWS, abre EC2, elige tu región y pulsa **Launch instances**.

1. **Name:** `ollama-smollm2`.
2. **AMI:** Debian 13 (o 12), 64-bit (x86). Para `t4g.small` elige la AMI 64-bit (Arm).
3. **Instance type:** `t3.small` (2 vCPU, 2 GB de RAM).
4. **Key pair:** crea uno (RSA, `.pem`) o reutiliza el que tienes. Guárdalo fuera del repositorio.
5. **Network settings:** VPC por defecto, subred pública, **Auto-assign public IP** activado.
6. **Security group:** una sola regla de entrada: SSH, TCP 22, origen **My IP**.
7. **Storage:** 30 GiB, gp3.
8. **Advanced details → Termination protection:** Enable.
9. **Launch instance**, espera los *status checks* 2/2 y copia la **Public IPv4 address**.

## Paso 2: conectarse desde macOS

El usuario de las AMI de Debian es `admin`. La llave debe tener permisos 400.

```bash
cd ~/Documents/"Licenciatura ULatina"/"Visualización de Datos"
chmod 400 mac.pem
ssh -i mac.pem admin@IP_PUBLICA
```

La primera vez responde `yes` a la pregunta de confianza del servidor.

## Paso 3: preparar Debian y swap

```bash
sudo apt update && sudo apt -y upgrade
sudo apt install -y curl ca-certificates zstd htop
sudo timedatectl set-timezone America/Costa_Rica
```

Con 2 GB de RAM el swap es indispensable:

```bash
sudo fallocate -l 4G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
echo 'vm.swappiness=10' | sudo tee /etc/sysctl.d/99-swappiness.conf
sudo sysctl --system
swapon --show
```

## Paso 4: instalar Ollama y el modelo

```bash
curl -fsSL https://ollama.com/install.sh | sh
systemctl status ollama --no-pager
curl http://127.0.0.1:11434          # responde "Ollama is running"
ollama pull smollm2:360m
ollama list
ollama run smollm2:360m "Explain edge computing in two sentences."
```

El aviso de "no GPU detectada" es normal: trabaja en modo CPU. SmolLM2 se entrenó sobre todo en inglés; en español responde con más errores.

## Paso 5: instalar Docker Engine

```bash
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo usermod -aG docker $USER
exit    # vuelve a entrar para usar docker sin sudo
```

## Paso 6: desplegar Open WebUI

```bash
docker volume create open-webui
docker run -d --name open-webui \
  --network host \
  -e OLLAMA_BASE_URL=http://127.0.0.1:11434 \
  -e HOST=127.0.0.1 \
  -e PORT=8080 \
  -e ENABLE_OPENAI_API=false \
  -v open-webui:/app/backend/data \
  --restart unless-stopped \
  ghcr.io/open-webui/open-webui:main
```

- `--network host` permite llegar a Ollama en `127.0.0.1:11434` sin exponerlo.
- `HOST=127.0.0.1` deja la interfaz solo en local.
- `ENABLE_OPENAI_API=false` desactiva conexiones a APIs externas.
- El volumen `open-webui` guarda usuarios, configuración y chats.

Verificación:

```bash
docker ps
docker logs -f open-webui                     # Control+C para salir
sudo ss -tlnp | grep -E '8080|11434'          # ambos en 127.0.0.1
```

## Paso 7: túnel SSH desde el Mac

En otra pestaña de Terminal (Cmd+T):

```bash
ssh -i mac.pem -N -L 3000:127.0.0.1:8080 admin@IP_PUBLICA
```

Abre `http://localhost:3000`, crea tu cuenta, elige `smollm2:360m` y aplica el ajuste de **Function Calling** descrito en el README.

## Respaldo

Con todo funcionando, crea una imagen: **EC2 → instancia → Actions → Image and templates → Create image**. Si algo se rompe (o terminas la instancia por error), lanzas una nueva desde esa AMI y la recuperas tal cual.

## Alternativa: imagen todo en uno del laboratorio

En lugar de los pasos 4 y 6 (no combinar ambos):

```bash
docker volume create ollama
docker volume create open-webui
docker run -d --name open-webui \
  -p 127.0.0.1:3000:8080 \
  -v ollama:/root/.ollama \
  -v open-webui:/app/backend/data \
  --restart unless-stopped \
  ghcr.io/open-webui/open-webui:ollama
docker exec -it open-webui ollama pull smollm2:360m
```

Túnel: `ssh -i mac.pem -N -L 3000:127.0.0.1:3000 admin@IP_PUBLICA`.

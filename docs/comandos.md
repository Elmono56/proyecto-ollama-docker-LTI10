# Comandos diarios (sin scripts)

Reemplaza `IP_PUBLICA` por la IP actual de la instancia.

## 1. Conectarse (pestaña 1 del Mac)

```bash
cd ~/Documents/"Licenciatura ULatina"/"Visualización de Datos"
ssh -i mac.pem admin@IP_PUBLICA
```

## 2. Encender Ollama y Open WebUI (dentro de la EC2)

```bash
sudo systemctl start ollama
docker start open-webui
systemctl status ollama --no-pager
docker ps
```

## 3. Túnel (pestaña 2 del Mac, Cmd+T)

```bash
cd ~/Documents/"Licenciatura ULatina"/"Visualización de Datos"
ssh -i mac.pem -N -L 3000:127.0.0.1:8080 admin@IP_PUBLICA
```

Abre `http://localhost:3000`.

## 4. Apagar

1. Pestaña 2: Control+C (cierra el túnel).
2. Pestaña 1, dentro de la EC2:

    ```bash
    docker stop open-webui
    sudo systemctl stop ollama
    exit
    ```

3. Si no la vas a usar, en la consola de AWS: **Instance state → Stop instance** (nunca *Terminate*).

## Arranque manual en lugar de automático

Por defecto ambos servicios arrancan solos al encender la instancia. Para encenderlos solo a mano:

```bash
sudo systemctl disable ollama
docker update --restart no open-webui
```

Para volver al arranque automático:

```bash
sudo systemctl enable ollama
docker update --restart unless-stopped open-webui
```

## Útiles

```bash
ollama list                         # modelos descargados
ollama ps                           # modelos cargados en memoria
docker logs --tail 50 open-webui    # últimos logs
docker stats open-webui --no-stream # CPU y RAM del contenedor
free -h                             # memoria y swap
htop                                # monitor de procesos
```

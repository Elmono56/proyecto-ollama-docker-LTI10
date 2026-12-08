# Solución de problemas

| Síntoma | Causa probable | Qué hacer |
| --- | --- | --- |
| `Permission denied (publickey)` | Falta el usuario `admin` o la llave | `ssh -i mac.pem admin@IP_PUBLICA` (sin `admin@` usa el usuario del Mac) |
| `UNPROTECTED PRIVATE KEY FILE` | Permisos de la llave muy abiertos | `chmod 400 mac.pem` |
| SSH se queda esperando (timeout) | Cambió tu IP o la de la instancia | Actualiza la regla SSH a **My IP** y revisa la IP pública actual |
| `REMOTE HOST IDENTIFICATION HAS CHANGED` | Instancia nueva con IP reutilizada | `ssh-keygen -R IP_PUBLICA` |
| `does not support tools` en Open WebUI | Function Calling en modo Native o herramientas activas | Function Calling → Default en el modelo y en tu usuario; quitar herramientas; chat nuevo |
| Open WebUI no muestra modelos | No alcanza a Ollama | `curl http://127.0.0.1:11434`; contenedor con `--network host` y `OLLAMA_BASE_URL` correcto |
| `localhost:3000` no carga | Túnel cerrado o Open WebUI arrancando | Deja abierto el túnel; `docker logs --tail 50 open-webui` |
| Sugerencias "Suggested next message 1/2/3" | El modelo es muy pequeño para generarlas | Desactivar sugerencias de seguimiento en Configuración → Interfaz |
| Contenedor se reinicia o el sistema va lento | Falta de memoria | `free -h`, `swapon --show`; subir a t3.medium si persiste |
| Respuestas muy lentas | Créditos de CPU agotados (t3) | CloudWatch → *CPUCreditBalance*; esperar o activar *Unlimited* |
| El script de Ollama falla al descomprimir | Falta `zstd` | `sudo apt install -y zstd` |
| `permission denied` con `docker` | El grupo docker no aplica aún | Salir y volver a entrar por SSH |
| Terminé la instancia por error | *Terminate* borra instancia y disco | Recrear desde una AMI de respaldo o con `setup.sh`; activar Termination protection |

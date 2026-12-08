# SmolLM2 360M con Ollama y Open WebUI en AWS EC2

Modelo de lenguaje pequeño (**smollm2:360m**) ejecutándose **solo con CPU** en una instancia **EC2 Debian (t3.small)**, servido por **Ollama** y con **Open WebUI** como interfaz de chat. El acceso es privado: ningún puerto de la aplicación se abre a Internet, se entra por un **túnel SSH** desde macOS.

Basado en el laboratorio [Open WebUI con Ollama en CPU](https://github.com/carlos-mendez9/visualizacion-datos/blob/main/laboratorio_open_webui_ollama_cpu.md), adaptado a la nube.

## Arquitectura

```
Mac (Safari)                         EC2 Debian t3.small
http://localhost:3000                ┌──────────────────────────────────────┐
        │                            │  Open WebUI (Docker)  127.0.0.1:8080 │
        └── túnel SSH (puerto 22) ──►│          │                           │
                                     │          ▼                           │
                                     │  Ollama (systemd)    127.0.0.1:11434 │
                                     │          │                           │
                                     │          ▼                           │
                                     │  smollm2:360m (CPU)                  │
                                     └──────────────────────────────────────┘
Security group: solo SSH (22) desde tu IP.
```

| Componente | Detalle |
| --- | --- |
| Instancia | t3.small (2 vCPU, 2 GB RAM) + 4 GB de swap |
| Sistema | Debian 13 (o 12), 64 bits |
| Disco | 30 GiB gp3 |
| Motor de modelos | Ollama nativo (servicio `systemd`) |
| Modelo | `smollm2:360m` |
| Interfaz | Open WebUI en Docker (`ghcr.io/open-webui/open-webui:main`) |
| Acceso | Túnel SSH a `http://localhost:3000` |

## Estructura del repositorio

```
.
├── README.md
├── config.example.env          # Plantilla de configuración para tu Mac
├── .gitignore                  # Excluye llaves .pem y config.env
├── docs/
│   ├── guia-paso-a-paso.md     # Instalación completa explicada
│   ├── comandos.md             # Chuleta de comandos diarios
│   ├── mediciones.md           # Pruebas y tabla de resultados del laboratorio
│   └── solucion-de-problemas.md
└── scripts/
    ├── ec2/                    # Se ejecutan DENTRO de la instancia
    │   ├── setup.sh            # Instalación completa (una vez)
    │   ├── open-webui-run.sh   # Crea el contenedor de Open WebUI
    │   ├── start.sh            # Enciende Ollama y Open WebUI
    │   ├── stop.sh             # Apaga Ollama y Open WebUI
    │   ├── status.sh           # Estado, modelos, memoria y puertos
    │   └── update.sh           # Actualiza Open WebUI y Ollama
    └── mac/                    # Se ejecutan en tu Mac
        ├── conectar.sh         # SSH a la instancia
        ├── tunel.sh            # Túnel + abre Open WebUI en el navegador
        └── subir-scripts.sh    # Copia scripts/ec2 a la instancia
```

## Inicio rápido

### 1. Crear la instancia en AWS

Debian, `t3.small`, 30 GiB gp3, tu *key pair* `.pem`, y un security group con **una sola regla: SSH (22) desde My IP**. Activa **Termination protection**. Detalle en [docs/guia-paso-a-paso.md](docs/guia-paso-a-paso.md).

### 2. Configurar tu Mac

```bash
git clone https://github.com/TU_USUARIO/ollama-openwebui-ec2.git
cd ollama-openwebui-ec2
cp config.example.env config.env
open -e config.env            # pon EC2_IP y KEY_PATH
chmod +x scripts/mac/*.sh
```

### 3. Instalar todo en la EC2

```bash
./scripts/mac/subir-scripts.sh
./scripts/mac/conectar.sh
# ya dentro de la instancia:
bash ~/scripts/setup.sh
exit
```

### 4. Abrir Open WebUI

```bash
./scripts/mac/tunel.sh
```

Se abre `http://localhost:3000`. Crea tu cuenta (la primera queda como administradora) y aplica el ajuste de **Function Calling** de la sección siguiente.

## Ajuste obligatorio: Function Calling

`smollm2:360m` no soporta *tools*. Si Open WebUI se las envía, aparece el error:

```
registry.ollama.ai/library/smollm2:360m does not support tools
```

Solución: en **Panel de administración → Configuración → Modelos → smollm2:360m → Parámetros avanzados**, cambia **Function Calling** a **Default**, sin herramientas ni capacidades extra (búsqueda web, intérprete de código). Revisa también **Configuración → General → Parámetros avanzados** de tu usuario y abre un chat nuevo.

## Uso diario

| Acción | Dónde | Comando |
| --- | --- | --- |
| Conectarse | Mac | `./scripts/mac/conectar.sh` |
| Encender servicios | EC2 | `bash ~/scripts/start.sh` |
| Ver estado | EC2 | `bash ~/scripts/status.sh` |
| Abrir interfaz | Mac (otra pestaña) | `./scripts/mac/tunel.sh` |
| Apagar servicios | EC2 | `bash ~/scripts/stop.sh` |
| Actualizar | EC2 | `bash ~/scripts/update.sh` |

Versión sin scripts en [docs/comandos.md](docs/comandos.md).

> **Detener ≠ Terminar.** En la consola de AWS usa **Stop**. **Terminate** borra la instancia y su disco para siempre. Al hacer Stop/Start la IP pública cambia: actualiza `EC2_IP` en `config.env`.

## Seguridad

- Solo el puerto 22 está abierto, y únicamente desde tu IP.
- Open WebUI y Ollama escuchan en `127.0.0.1`; no se exponen a Internet.
- Las llaves `.pem` y `config.env` están en `.gitignore`. **Nunca los subas al repositorio.**
- Desactiva el registro de usuarios nuevos en Open WebUI tras crear tu cuenta.
- No uses datos sensibles con el modelo.

## Costos

La instancia cobra por hora mientras está encendida; el disco cobra aunque esté detenida. Detén la instancia cuando no la uses y termínala (borrando también snapshots e IPs elásticas) al cerrar el proyecto.

## Créditos

- Laboratorio base: [carlos-mendez9/visualizacion-datos](https://github.com/carlos-mendez9/visualizacion-datos)
- [Ollama](https://ollama.com) · [Open WebUI](https://github.com/open-webui/open-webui) · [SmolLM2](https://ollama.com/library/smollm2)

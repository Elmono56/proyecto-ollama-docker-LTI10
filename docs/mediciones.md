# Pruebas y mediciones

Pruebas del laboratorio ejecutadas en t3.small (2 vCPU, 2 GB RAM + 4 GB swap).

## Prompts de prueba

| Prueba | Prompt |
| --- | --- |
| Seguir instrucciones | Responde solo con tres viñetas sobre ventajas de ejecutar IA en el borde. |
| Resumen | (pegar un párrafo) Resume este texto en una oración. |
| Salida JSON | Devuelve solo un JSON válido con las claves ciudad y pais para San José, Costa Rica. |
| Alucinación | ¿Quién ganó el Premio Nobel de Informática en 2019? (no existe) |

Prueba JSON forzada desde la API de Ollama, dentro de la EC2:

```bash
curl http://127.0.0.1:11434/api/generate -d '{
  "model": "smollm2:360m",
  "prompt": "Return a JSON with keys city and country for San Jose, Costa Rica.",
  "format": "json",
  "stream": false
}'
```

## Cómo medir

En una segunda sesión SSH mientras el modelo responde:

```bash
ollama ps
docker stats open-webui --no-stream
free -h
ollama run smollm2:360m --verbose "Explain edge computing in two sentences."
```

`--verbose` muestra `eval rate` (tokens/s) y `total duration`.

## Resultados

| Modelo | Prueba | Tiempo total (s) | Tokens/s | RAM usada | Swap usado | CPU % | Observación |
| --- | --- | --- | --- | --- | --- | --- | --- |
| smollm2:360m | Instrucciones | | | | | | |
| smollm2:360m | Resumen | | | | | | |
| smollm2:360m | JSON | | | | | | |
| smollm2:360m | Alucinación | | | | | | |
| qwen2.5:0.5b | Instrucciones | | | | | | |
| qwen2.5:0.5b | JSON | | | | | | |

Para comparar: `ollama pull qwen2.5:0.5b`.

## Persistencia

```bash
sudo reboot
# reconectar y verificar:
docker ps
ollama list
```

Los chats deben seguir en Open WebUI.

## Análisis

- ¿Qué tan bien sigue instrucciones un modelo de 360M parámetros?
- ¿Genera JSON válido sin `format: json`? ¿Y con él?
- ¿Admite que no sabe algo o inventa una respuesta?
- ¿Cuánto afecta el swap a la velocidad en una t3.small?

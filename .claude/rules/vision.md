---
description: Protege el rendimiento y el aislamiento del detector de cartas y la trazabilidad del modelo.
paths:
  - "lib/features/card_detection/**"
  - "ml/**"
  - "assets/models/**"
---

# Visión y modelo

Regla obligatoria. Si crees que no encaja en un caso concreto, pregunta antes de saltártela.

- **Nunca** ejecutes la inferencia en el isolate de UI; procesa un fotograma cada vez y descarta los que lleguen mientras tanto. → [DT 10.2](../../docs/design/technical-design.md#102-reglas) (regla 1)
- **Siempre** aísla en `data` la conversión de imagen (YUV420 / BGRA8888); `CardFrame` no lleva tipos de `camera`. → [DT 10.2](../../docs/design/technical-design.md#102-reglas) (regla 2) · [DT 10.1](../../docs/design/technical-design.md#101-diseño)
- **Siempre** mantén `StabilityTracker` como Dart puro en el dominio, probado sin cámara. → [DT 10.2](../../docs/design/technical-design.md#102-reglas) (regla 3)
- **Siempre** libera el controlador de la cámara en `dispose` y al pasar a segundo plano. → [DT 10.2](../../docs/design/technical-design.md#102-reglas) (regla 4)
- **Nunca** guardes una puntuación escaneada sin pasar por `ConfirmHandScreen`. → [DT 10.2](../../docs/design/technical-design.md#102-reglas) (regla 5)
- **Nunca** acoples UI ni dominio al modelo o al plugin: todo pasa por `CardDetector`. → [DT 10.2](../../docs/design/technical-design.md#102-reglas) (regla 6)
- **Siempre** pasa a entrada manual sin bloquear la partida si el modelo no carga o no hay permiso de cámara. → [DT 10.2](../../docs/design/technical-design.md#102-reglas) (regla 7)
- **Nunca** fijes en el código el orden de canales, el tamaño de entrada ni los nombres de los tensores: léelos del modelo al cargarlo. → [DT 10.2](../../docs/design/technical-design.md#102-reglas) (regla 8)
- **Siempre** mantén el orden de clases de `data.yaml` igual al de `labels.txt` y `CardLabelMapper`. → [DT 19.3](../../docs/design/technical-design.md#193-dataset-y-anotación)
- **Siempre** fija la versión de Ultralytics en `ml/requirements.txt`. → [DT 19.2](../../docs/design/technical-design.md#192-versión-de-ultralytics-y-formato-de-exportación)
- **Nunca** versiones imágenes del dataset ni salidas de `ml/runs/` (salvo los pesos publicados). → [DT 19.8](../../docs/design/technical-design.md#198-reproducibilidad-carpeta-ml)
- **Siempre** actualiza `assets/models/MODEL_INFO.md` (versión de Ultralytics, fecha, `imgsz`, cuantización, métricas, versión del dataset) al cambiar el modelo. → [DT 19.7](../../docs/design/technical-design.md#197-integración-en-la-app)

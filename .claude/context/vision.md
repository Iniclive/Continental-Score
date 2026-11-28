---
description: Índice de visión por computador y entrenamiento del detector (DF 6, DT 10, DT 18-19). Léelo para cámara, detector, modelo o la carpeta ml/.
---

# Visión y modelo: índice operativo

## Funcional (DF 6)

- **Planteamiento:** detección de objetos, no OCR; 14 clases por valor, sin palo. La v1 se publica con el escáner implementado aunque el modelo no esté optimizado.
  → [DF 6.1](../../docs/design/functional-design.md#61-planteamiento) · título: "6.1 Planteamiento"
- **Captura en directo:** rectángulo guía, cajas detectadas, contador "7 cartas · 38 pts", verde al estabilizarse y captura automática tras algo más de 1 s; botón manual siempre disponible. Objetivo: 5-15 fps en gama media.
  → [DF 6.2](../../docs/design/functional-design.md#62-captura-en-directo) · título: "6.2 Captura en directo"
- **Riesgos:** doble conteo (índice en dos esquinas, no se puede deduplicar por valor), cartas solapadas, iluminación y licencia.
  → [DF 6.3](../../docs/design/functional-design.md#63-riesgos-conocidos) · título: "6.3 Riesgos conocidos"
- **Flujo de puntuar:** escáner y entrada manual en la misma pantalla; sin cámara o sin modelo, entrada manual directa; siempre se pasa por la confirmación.
  → [DF 5.6](../../docs/design/functional-design.md#56-puntuar-escáner-y-entrada-manual) · título: "5.6 Puntuar (escáner y entrada manual)"

## Técnico (DT 10)

- **Interfaz `CardDetector`** (`load`, `detect(CardFrame)`, `dispose`) en el dominio; `CardFrame` sin tipos de `camera`. Implementaciones: `TfliteCardDetector` (isolate + `CardLabelMapper`) y `FakeCardDetector`.
  → [DT 10.1](../../docs/design/technical-design.md#101-diseño) · título: "10.1 Diseño"
- **Reglas:**
  1. Inferencia fuera del isolate de UI, un fotograma cada vez; se descartan los que llegan mientras tanto.
  2. Conversión YUV420/BGRA8888 aislada en `data`.
  3. `StabilityTracker` puro en el dominio.
  4. Liberar la cámara en `dispose` y al pasar a segundo plano.
  5. Riesgos de DF 6.3 en el prototipo; siempre `ConfirmHandScreen`.
  6. La licencia queda aislada tras la interfaz.
  7. Sin modelo o sin permiso, entrada manual.
  8. Formas de tensores leídas del modelo al cargar.

  → [DT 10.2](../../docs/design/technical-design.md#102-reglas) · título: "10.2 Reglas"
- **Widgets del escáner:** `ScannerView`, `DetectionOverlay` (`CustomPainter` con `RepaintBoundary`), `LiveHandCounter`, `ScanActions`.
  → [DT 6.3](../../docs/design/technical-design.md#63-mapa-de-widgets-por-pantalla) · título: "6.3 Mapa de widgets por pantalla" (subapartado "Puntuar (DF 5.6)")

## Entrenamiento y modelo (DT 19)

- **Versión y formato:** fijar `ultralytics==X.Y.Z` en `ml/requirements.txt`. A partir de 8.4.83 la exportación es `format=litert` con entrada NCHW; antes era `tflite` con NHWC.
  → [DT 19.2](../../docs/design/technical-design.md#192-versión-de-ultralytics-y-formato-de-exportación) · título: "19.2 Versión de Ultralytics y formato de exportación"
- **Dataset:** 14 clases en `data.yaml` (su orden = índice de `CardLabelMapper`); LabelMe; reparto por sesión de fotos; test solo con fotos reales.
  → [DT 19.3](../../docs/design/technical-design.md#193-dataset-y-anotación) · título: "19.3 Dataset y anotación"
- **Entrenamiento y exportación:** comando base `yolov8n.pt`, `imgsz=640`, sin volteo; variantes FP32, FP16 e INT8.
  → [DT 19.4](../../docs/design/technical-design.md#194-entrenamiento) · título: "19.4 Entrenamiento" · [DT 19.5](../../docs/design/technical-design.md#195-exportación-a-tflitelitert) · título: "19.5 Exportación a TFLite/LiteRT"
- **Validación fuera de Flutter:** comparar `.pt` con `.tflite`; de 5 a 10 fotos de referencia en `ml/fixtures/`.
  → [DT 19.6](../../docs/design/technical-design.md#196-validación-fuera-de-flutter) · título: "19.6 Validación fuera de Flutter"
- **Integración:** `assets/models/card_detector.tflite`, `labels.txt` y `MODEL_INFO.md` (versión de Ultralytics, fecha, `imgsz`, cuantización, métricas y versión del dataset); decodificar la salida clásica con NMS por clase o la salida sin NMS.
  → [DT 19.7](../../docs/design/technical-design.md#197-integración-en-la-app) · título: "19.7 Integración en la app"
- **Carpeta `ml/`:** estructura de scripts y `fixtures/`; las imágenes del dataset no se versionan; pesos publicados.
  → [DT 19.8](../../docs/design/technical-design.md#198-reproducibilidad-carpeta-ml) · título: "19.8 Reproducibilidad: carpeta `ml/`"
- **Criterios de aceptación:** precisión por clase, comodín, doble conteo, fps en tres móviles, tamaño, `.pt` frente a `.tflite`, trazabilidad.
  → [DT 19.9](../../docs/design/technical-design.md#199-criterios-de-aceptación-de-un-modelo) · título: "19.9 Criterios de aceptación de un modelo"

## Licencia (DT 18)

- **AGPL-3.0 por Ultralytics:** el modelo afinado es obra derivada; hay que publicar el código, `ml/` y los pesos, y poner una etiqueta Git por versión publicada. Riesgo residual en la App Store aceptado; plan B en 19.10.
  → [DT 18.3](../../docs/design/technical-design.md#183-obligaciones-y-cómo-se-cumplen) · título: "18.3 Obligaciones y cómo se cumplen" · [DT 19.10](../../docs/design/technical-design.md#1910-plan-b-modelo-de-licencia-permisiva) · título: "19.10 Plan B: modelo de licencia permisiva"

## Pendiente: no decidir sin preguntar

- **Plugin TFLite definitivo** (fase 2) y sus criterios → [DT 16.2](../../docs/design/technical-design.md#162-pendientes-que-se-resolverán-durante-el-desarrollo), punto 2.
- **Umbrales de aceptación del modelo:** se fijan en la fase 2 con medidas reales (DT 19.9).
- **Granularidad de las cajas** (zona visible / índice): provisional hasta la fase 2 (DT 19.3).
- **Modelo de partida** `yolov8n` o más reciente, y si se usa el **plugin oficial de Ultralytics** en vez de `CardDetector` propio (DT 19.4 y 19.7).
- **`permission_handler`:** marcado como opcional en DT 12.1.

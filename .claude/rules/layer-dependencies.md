---
description: Protege la separación de capas, la ubicación de los providers y las dependencias permitidas en lib/.
paths:
  - "lib/**"
---

# Capas y dependencias

Regla obligatoria. Si crees que no encaja en un caso concreto, pregunta antes de saltártela.

- **Nunca** importes Flutter, Firebase, Riverpod ni otra capa desde `domain`; solo `freezed_annotation`, las librerías `dart:` puras (`dart:math`…) y los archivos de Dart puro de `core/constants/` y `core/error/failure.dart` (nunca `failure_message.dart`, que depende de Flutter). → [DT 3.1](../../docs/design/technical-design.md#31-capas-por-feature) · [DT 9.4](../../docs/design/technical-design.md#94-errores-coreerror)
- **Nunca** importes `data` desde `presentation`: usa casos de uso y repositorios por su interfaz. → [DT 3.1](../../docs/design/technical-design.md#31-capas-por-feature)
- **Nunca** saques de `data` un DTO, `Timestamp` o `DocumentSnapshot`: conviértelos con un mapeador. → [DT 3.1](../../docs/design/technical-design.md#31-capas-por-feature)
- **Nunca** importes la `presentation` de otra feature: lo compartido sube a `game`, `shared/widgets` o `core`. → [DT 3.1](../../docs/design/technical-design.md#31-capas-por-feature)
- **Siempre** pon el cableado (Firestore, repositorios, fuentes de datos) en `data/providers/`, devolviendo el tipo de la interfaz, y los casos de uso, streams y controladores en `presentation/providers/`. → [DT 3.2](../../docs/design/technical-design.md#32-dónde-viven-los-providers)
- **Siempre** pon la lógica de negocio en clases puras del dominio, nunca en widgets ni en el acceso a datos. → [DT 3.3](../../docs/design/technical-design.md#33-flujo-de-datos-típico)
- **Siempre** crea solo las carpetas que la feature necesita. → [DT 4.1](../../docs/design/technical-design.md#41-estructura-interna-de-una-feature)
- **Siempre** haz un caso de uso por clase, con un único `call` e interfaces recibidas por constructor. → [DT 9.3](../../docs/design/technical-design.md#93-casos-de-uso)
- **Siempre** usa enums con nombre en el dominio; la conversión a claves de Firestore va solo en los DTO. → [DT 9.1](../../docs/design/technical-design.md#91-entidades-principales-todas-freezed-inmutables)
- **Siempre** modela los errores con `Failure` (`sealed`, en `core/error`); ninguna excepción de Firebase sale de `data`. → [DT 9.4](../../docs/design/technical-design.md#94-errores-coreerror)
- **Siempre** usa imports `package:` y un archivo por clase pública; archivos en `snake_case`. → [DT 13.1](../../docs/design/technical-design.md#131-estructura-y-organización)
- **Nunca** uses `dynamic` ni el operador `!`. → [DT 13.4](../../docs/design/technical-design.md#134-datos-y-dominio)
- **Nunca** añadas `get_it`, `injectable`, `provider`, `bloc`, `dartz`, `fpdart`, `firebase_dynamic_links`, Cloud Functions ni Cloud Storage. → [DT 12.3](../../docs/design/technical-design.md#123-decisiones-sobre-lo-que-no-se-añade)
- **Nunca** importes `package:flutter/material.dart`: Material viene de `package:material_ui/material_ui.dart`. → [DT 12.1](../../docs/design/technical-design.md#121-de-ejecución-dependencies)
- **Nunca** añadas un paquete que no esté en DT 12 sin preguntar. → [DT 12](../../docs/design/technical-design.md#12-dependencias)

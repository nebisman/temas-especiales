# Temas Especiales de Automatización

Repositorio de trabajo para la materia **Temas Especiales de Automatización** (2026-II). Contiene modelos y documentación relacionados con la herramienta [Eclipse ESCET](https://eclipse.dev/escet/) y el lenguaje CIF para el modelado y análisis de sistemas de eventos discretos.

## Estructura

- `documentacion_escet/` — Documentación de referencia de Eclipse ESCET/CIF.
- `modelos/` — Proyectos de modelado en CIF (workspace de Eclipse ESCET):
  - `button_lamp/` — Modelo de un botón que controla una lámpara.
  - `tanque/` — Modelo de un tanque con sensor de nivel.
  - `tanque_sensor/` — Variante del modelo de tanque con sensor.

## Requisitos

- [Eclipse ESCET](https://eclipse.dev/escet/) para abrir y simular los modelos `.cif`.

## Uso

1. Clonar el repositorio.
2. Abrir la carpeta `modelos/` como workspace en Eclipse ESCET.
3. Importar los proyectos existentes (`File > Import > Existing Projects into Workspace`).

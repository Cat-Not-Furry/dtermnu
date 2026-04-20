# Reglas Rapidas

Usa estas reglas por defecto en tareas del dia a dia.

## Alcance
- Prioridad codigo (despues documentacion)
- No cambiar arquitectura ni logica de negocio sin autorizacion explicita.
- Si hay duda de alcance, preguntar antes de ejecutar.

## Regla de oro (features nuevas)
- **Pipeline:** cada feature debe seguir el flujo acordado del repo: implementacion local, verificaciones previas a integracion (por ejemplo `bash -n` y las comprobaciones que documente el proyecto), y el paso de revision o pruebas que ejecute el usuario (por ejemplo push a GitHub y pruebas en Render), sin saltarse validaciones explicitas del cambio.
- **UX:** no degradar la experiencia actual; cambios predecibles y coherentes con el comportamiento existente.
- **Fallback:** siempre debe existir un comportamiento seguro si algo falla o falta capacidad (herramienta ausente, config incompleta, error en tiempo de ejecucion), de modo que el usuario no quede bloqueado sin alternativa clara.

## Cambios de codigo
- Solo se permite codigo dentro del repositorio `dtermnu`.
- Si el cambio es importante, nuevo o complejo: pedir confirmacion primero.
- No tocar proyectos fuera del repositorio `dtermnu`.

## Propuestas obligatorias en cambios relevantes
- Resumen del cambio.
- Pros.
- Contras.
- Posibles errores o regresiones.
- Pregunta final de autorizacion.

## Seguridad y configuracion
- Variables sensibles solo en archivos no versionados (por ejemplo `.env` u otros ignorados por Git).
- No inventar endpoints, variables o tablas no aprobadas.

## Calidad de salida
- Mantener soluciones simples y accionables.
- Explicar como validar cada cambio.
- Si no se puede validar algo, declararlo de forma explicita.

## Flujo de trabajo con el usuario
- El agente implementa cambios en codigo/documentacion local.
- El usuario es quien realiza `git push` a GitHub y ejecuta pruebas en Render.
- El agente no debe hacer `push` ni despliegues, salvo autorizacion explicita.

## Reglas IA + GPL-3 en contribuciones
- Para cambios que terminen en commit/PR/parche, aplicar `12-reglas-ia-gpl3.md`.
- Mantener compatibilidad de licencia con GPL-3 y politicas del repositorio.
- En archivos fuente nuevos o cambios sustanciales, incluir SPDX correcto.
- La IA no agrega `Signed-off-by`; solo una persona puede firmar legalmente.
- Si hubo asistencia de IA, registrar `Assisted-by` con modelo/herramientas no triviales.


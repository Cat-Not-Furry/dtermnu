# Indice de trabajo para agentes

Este archivo define el orden de lectura y uso de reglas para cualquier agente que trabaje en `dtermnu`.

## Orden obligatorio
1. Leer `reglas_rapidas.md`.
2. Si la tarea incluye contribucion versionada (commit/PR) o impacto legal de licencia/autoria, leer `12-reglas-ia-gpl3.md`.
3. Ejecutar la tarea con ese marco.
4. Si hay ambiguedad, riesgo alto o cambio complejo, escalar a `analisis_profundo.md`.

## Cuando usar cada documento

### `reglas_rapidas.md`
Usar por defecto para:
- Actualizaciones de documentacion.
- Cambios pequenos y acotados.
- Tareas de bajo riesgo y sin impacto arquitectonico.

### `analisis_profundo.md`
Usar cuando:
- Las reglas rapidas no sean suficientes.
- Haya riesgo en seguridad, costos, despliegue o rendimiento.
- Sea un cambio nuevo, importante o complejo.

### `12-reglas-ia-gpl3.md`
Usar cuando:
- La tarea termine en commit, PR o parche versionado.
- Haya dudas de compatibilidad GPL-3, SPDX o autoria legal.
- Se use IA para redactar o modificar codigo que sera contribuido.

## Regla de confirmacion previa
Antes de ejecutar cambios importantes, nuevos o complejos, el agente debe presentar:
- Resumen del cambio.
- Pros.
- Contras.
- Posibles errores/regresiones.
- Solicitud explicita de autorizacion.

## Limites de accion
- No modificar arquitectura ni logica de negocio sin autorizacion.
- No salir del alcance del repositorio `dtermnu`.
- No inventar endpoints, variables o tablas no aprobadas.

## Resultado esperado
Todo agente debe producir salidas claras, accionables y trazables, priorizando estabilidad y compatibilidad del proyecto.


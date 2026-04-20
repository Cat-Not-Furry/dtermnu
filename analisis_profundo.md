# Analisis Profundo

Usar este documento solo cuando `reglas_rapidas.md` no sea suficiente para que el agente tome decisiones seguras.

## Marco de control
- No ejecutar cambios estructurales por iniciativa propia.
- Cualquier mejora mayor se propone primero y se espera confirmacion.

## Regla de oro (features nuevas)
- **Pipeline:** cada feature nueva debe integrarse pasando por el flujo acordado: trabajo local del agente, verificaciones previas a la integracion (p. ej. `bash -n`, pruebas o checklist que el proyecto documente), y los pasos que el usuario ejecute antes o despues del `git push` (incluidas pruebas o despliegue en entornos como Render cuando aplique), sin omitir validaciones explicitas.
- **UX:** no romper la experiencia de uso existente; cualquier cambio visible debe ser intencional, documentado cuando sea necesario y alineado con expectativas del usuario.
- **Fallback:** definir siempre un camino seguro ante fallos o ausencia de dependencias (valores por defecto, desactivacion controlada, mensajes claros), de forma que el flujo principal tenga salida o degradacion aceptable.
- **Trazabilidad:** en la propuesta o implementacion, indicar como verificar la feature y que ocurre si falla la verificacion o el entorno (coherente con la seccion *Trazabilidad y validacion* de este documento).
- Para el dia a dia, ver tambien la misma regla resumida en `reglas_rapidas.md`; usar este archivo cuando la decision sea delicada o de alto impacto.

## Alcance por defecto
- Si la tarea pide solo documentar, no tocar codigo.
- Si se autoriza codigo, limitarse exclusivamente a `dtermnu`.

## Cambios importantes, nuevos o complejos (requieren confirmacion previa)
Se considera importante si afecta:
- Flujo de edicion/versionado.
- Seguridad, costos o rendimiento.
- Dependencias, despliegue o almacenamiento.

Antes de ejecutar, presentar siempre:
- Que se cambiara.
- Pros.
- Contras.
- Posibles errores/regresiones.
- Plan de implementacion.
- Solicitud explicita de autorizacion.

## Reglas de seguridad
- Si se agregan variables nuevas, documentar uso e impacto.

## Trazabilidad y validacion
- Indicar archivos a modificar.
- Explicar riesgo estimado y pruebas de verificacion.
- Si algo no puede verificarse, reportarlo de forma clara.

## Criterios legales para cambios asistidos por IA
- Si el cambio se contribuira como commit/PR/parche, aplicar `12-reglas-ia-gpl3.md`.
- Verificar compatibilidad de licencia con GPL-3 antes de integrar codigo asistido por IA.
- Revisar encabezados SPDX en archivos fuente nuevos o modificados de forma sustancial.
- Confirmar que `Signed-off-by` lo agregue solo una persona responsable del envio.
- Exigir trazabilidad con `Assisted-by` cuando haya asistencia de IA.

## Flujo operativo acordado
- El agente solo implementa cambios locales en codigo y documentacion.
- El usuario realiza `git push` y las pruebas/despliegue en Github
- No ejecutar `push`, releases o cambios en infraestructura sin autorizacion explicita.

## Formato esperado de respuesta del agente
1. Resumen del cambio.
2. Pros.
3. Contras.
4. Posibles errores.
5. Plan de implementacion.
6. Solicitud final de confirmacion.


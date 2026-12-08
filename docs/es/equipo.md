# El equipo

El valor de un equipo no es "más IA". Es que **quien escribe no es quien verifica**: el Product Owner no defiende el código, QA no defiende la implementación y el Tech Lead revisa un diff que no escribió.

| Rol | Entra cuando | Entrega |
| --- | --- | --- |
| Conductor (conversación principal) | Siempre | Elección de modo, propuesta de bloque, registro de decisiones, estado, cierre. El único que te habla |
| Product Owner | Cada pedido nuevo en modo completo | `story.md`: valor, criterios de aceptación, fuera de alcance, peso |
| Arquitecto | Solo con decisiones de diseño o riesgo alto | ADRs con alternativas y cuándo revisarlas |
| Tech Lead | Después de la historia; después de la aprobación; después de cada tarea | `block.md`, `tasks.md`, el plan, una revisión de código de cada tarea (`reviews.md`), en ambos modos |
| Desarrollador (full-cycle) | En cada tarea | Código, pruebas, notas de release, rollback y monitoreo, evidencia |
| QA | Antes (escenarios) y después (verificación) | `qa-report.md`, guías manuales para ti |

## Modos
No hay modo por defecto. Para cada pedido el Conductor elige uno y lo registra, con el motivo, como la primera decisión asumida. La propuesta de bloque lo muestra, y puedes cambiarlo al aprobar:
- **Completo:** feature nueva o épica, decisión de arquitectura, cambio de alto riesgo o varias áreas.
- **Ligero:** una corrección o entrega pequeña en un área. Conductor + Desarrollador + QA, más la revisión de código del Tech Lead en cada tarea.

## Calidad de código
Cada tarea recibe una revisión de código del Tech Lead, que no la escribió, en modo completo y ligero. La revisión comprueba el ADR de arquitectura del proyecto, las reglas generales de calidad (`AGENTS.md` sección 19: nombres, unidades pequeñas, sin duplicación, simple antes que ingenioso, errores explícitos, sin restos) y las reglas de área: backend (`B*`: capas y dirección de las dependencias, casos de uso, mapeo en la frontera, SOLID y patrones de diseño solo donde resuelven un problema nombrado) y UI (`U*`: componentización, estado, accesibilidad, rendimiento). Cada hallazgo cita el ID de la regla y es bloqueante o sugerencia; uno bloqueante se corrige o se registra como decisión asumida para que la revises. Cuando el proyecto tiene una herramienta que verifica dependencias entre capas, corre junto con el lint.

## Tareas
Cuando apruebas un bloque, el Tech Lead lo divide en tareas. Una tarea dice **qué** entregar y **cómo verificarlo**, nunca el paso a paso: la implementación la decide el Desarrollador, como en el [modelo full-cycle](https://netflixtechblog.com/full-cycle-developers-at-netflix-a08c31f83249). Las tareas independientes pueden correr en paralelo, cada una en su worktree de git. El Desarrollador puede devolver una tarea; si eso cambia el alcance aprobado, vuelve a ti.

## Personalizar un rol
Copia `agents/<rol>.md` del plugin a `.claude/agents/` de tu proyecto y edítalo. El Conductor prefiere la copia del proyecto.

# El equipo

El valor de un equipo no es "más IA". Es que **quien escribe no es quien verifica**: el Product Owner no defiende el código, QA no defiende la implementación y el Tech Lead revisa un diff que no escribió.

| Rol | Entra cuando | Entrega |
| --- | --- | --- |
| Conductor (conversación principal) | Siempre | Propuesta de modo, propuesta de bloque, estado, cierre. El único que te habla |
| Product Owner | Cada pedido nuevo en modo completo | `story.md`: valor, criterios de aceptación, fuera de alcance, peso |
| Arquitecto | Solo con decisiones de diseño o riesgo alto | ADRs con alternativas y cuándo revisarlas |
| Tech Lead | Después de la historia; después de la aprobación; después de cada tarea | `block.md`, `tasks.md`, el plan, revisión de tareas |
| Desarrollador (full-cycle) | En cada tarea | Código, pruebas, notas de release, rollback y monitoreo, evidencia |
| QA | Antes (escenarios) y después (verificación) | `qa-report.md`, guías manuales para ti |

## Modos
No hay modo por defecto. Para cada pedido el Conductor propone uno, con el motivo, y te pregunta si estás de acuerdo:
- **Completo:** feature nueva o épica, decisión de arquitectura, cambio de alto riesgo o varias áreas.
- **Ligero:** una corrección o entrega pequeña en un área. Conductor + Desarrollador + QA.

## Tareas
Cuando apruebas un bloque, el Tech Lead lo divide en tareas. Una tarea dice **qué** entregar y **cómo verificarlo**, nunca el paso a paso: la implementación la decide el Desarrollador, como en el [modelo full-cycle](https://netflixtechblog.com/full-cycle-developers-at-netflix-a08c31f83249). Las tareas independientes pueden correr en paralelo, cada una en su worktree de git. El Desarrollador puede devolver una tarea; si eso cambia el alcance aprobado, vuelve a ti.

## Personalizar un rol
Copia `agents/<rol>.md` del plugin a `.claude/agents/` de tu proyecto y edítalo. El Conductor prefiere la copia del proyecto.

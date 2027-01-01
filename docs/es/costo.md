# Costo y modelos

Beltcrew gasta tokens de dos formas: el **modelo** en que corre cada rol y el **contexto** que carga cada rol. La mayor parte del costo está en el segundo, y en un solo lugar: tu conversación principal.

## Adónde van los tokens (medido)

Dos proyectos móviles reales, en noviembre y diciembre de 2026 (Beltcrew 0.1 a 0.3; la mayor parte del proyecto B es anterior a que adoptara Beltcrew), con los tokens de los logs locales a precios de lista:

| Proyecto | Conductor (conversación principal) | Desarrollador | Tech Lead + QA | PO + Arquitecto |
| --- | --- | --- | --- | --- |
| A: 25 bloques, la mayoría sin Tech Lead ni QA | 60% | 26% | 12% | 2% |
| B: casi todo en conversación común, sin el equipo | 96% | 2% | 2% | 0% |

- **Apagar a los revisores mueve el costo más de lo que lo recorta.** En los días en que el proyecto A trabajó solo con Conductor y Desarrollador, el Conductor fue el 92% del costo: asumió las pruebas y el emulador.
- **Las sesiones largas salen caras.** Duraron días y pasaron de 360 mil tokens, releídos en cada paso. Solo la relectura por encima de 100 mil tokens fue el 11% del costo en A y el 27% en B.

Qué hace la 0.4 al respecto:

| Antes (0.3) | Ahora (0.4) |
| --- | --- |
| Bloques encadenados en la misma conversación | El cierre termina con `/clear` y la línea para empezar el siguiente bloque; `/beltcrew:start` solo retoma; aparece un aviso por encima de 150 mil tokens |
| Salida de pruebas, builds y emulador en la conversación principal | `run-check.sh` guarda el log en un archivo; QA hace las pruebas y devuelve un informe corto |
| Plan sin límite (37 KB en el proyecto A), leído en casi cada revisión | Se toca dos veces por bloque, con aviso por encima de 8 KB |
| Un `tasks.md` con todas las tareas | Un archivo por tarea, que indica por dónde empezar |
| Modo ligero con dos verificadores | Una verificación única |

Estos cambios aún no se han medido. Compara tus propios bloques con `/beltcrew:usage`.

**Planificación (0.9).** En un bloque en modo completo con cuatro entregas (unos US$ 16,20), planificar y escribir las tareas llevó el 49%, y solo se construyó la primera entrega. Una segunda ronda de revisión del plan, de unos US$ 3,10, fue casi toda sobre las otras tres. Ahora solo la próxima entrega se planifica en detalle, y el plan tiene una ronda de revisión. Es un solo bloque, y el ahorro aún no se ha medido.

## Modelo por rol

`.beltcrew/config.json` define un modelo por rol. `/beltcrew:init` pregunta qué preset usar; puedes editar cualquier valor después.

| Rol | economy | balanced (por defecto) | quality |
| --- | --- | --- | --- |
| product-owner | haiku | sonnet | inherit |
| architect | sonnet | inherit | inherit |
| tech-lead | sonnet | sonnet | inherit |
| developer | sonnet | sonnet | inherit |
| qa | haiku | haiku | inherit |

`tech-lead` vale para los dos archivos del rol, planificación y revisión. `inherit` es el modelo de tu conversación principal. El Conductor pasa el modelo configurado cada vez que llama a un rol.

```json
"costPreset": "balanced",
"models": { "product-owner": "sonnet", "architect": "inherit", "tech-lead": "sonnet", "developer": "sonnet", "qa": "haiku" },
"escalation": { "model": "opus", "afterFailedChecks": 2 }
```

**Por qué QA puede correr en un modelo pequeño:** la mayor parte del trabajo de QA es leer un diff, correr pruebas y cruzar resultados con escenarios. Nunca decide solo cuando tiene dudas: cada informe de QA termina con `Confidence: high | medium | low`.

## Escalado al modelo más fuerte

El Conductor cambia una llamada a `escalation.model` cuando:

| Señal | Qué corre en el modelo más fuerte |
| --- | --- |
| QA dice `Confidence: low`, o no pudo correr un escenario que debía | QA de nuevo, antes de actuar sobre el informe |
| La misma tarea falla una verificación dos veces (fallo de QA o "changes requested") | La siguiente ronda del Desarrollador y la siguiente verificación |
| Bloque de alto riesgo (identidad, cobros, migración de datos, respaldo, permisos) | El informe final de QA al cerrar el bloque |

Cada escalado queda en la evidencia de la tarea y en el cierre del bloque, para que quien revise el PR vea dónde no se confió en el camino barato.

## Menos contexto, mismas verificaciones (0.3)

| Antes (0.2) | Ahora (0.3) |
| --- | --- |
| Cada rol debía leer `AGENTS.md`, que Claude Code ya carga en cada subagente: las reglas se pagaban dos veces por llamada | Los roles saben que las reglas ya están en el contexto |
| Tech Lead, QA y Desarrollador corrían las mismas pruebas en cada tarea | El Desarrollador las corre, QA las corre de forma independiente, el Tech Lead revisa con esa salida |
| Una revisión y una llamada de QA por tarea | Las tareas de la misma entrega se verifican juntas, salvo si otra depende de ella o es de alto riesgo |
| Logs de prueba completos pasando entre roles | Reporters silenciosos; solo se citan el resumen y los fallos |
| Documentación de librerías buscada de nuevo en cada tarea | Se busca una vez por bloque; lo verificado queda en la evidencia de la tarea |
| Los archivos de memoria de los roles podían llegar a 25 KB, cargados en cada ejecución | Se mantienen por debajo de 40 líneas |
| Archivos pegados en el pedido de delegación | Solo rutas e IDs |

## Ahorro estimado

Una **estimación, no una medición**, hecha para la 0.3. Cuenta solo las llamadas del equipo, no la conversación principal, así que el ahorro real sobre el total es menor: un bloque en modo completo con 4 tareas en 2 entregas, todo en Claude Opus 5.5 en la 0.2, precios de lista de la API (US$ 4/20 por millón de tokens de entrada/salida en Opus 5.5, US$ 2/10 en Sonnet 5.5, US$ 0,10/0,50 en Haiku 5.5). Supuestos por llamada: unos 15 mil tokens fijos de inicio (prompt de sistema, herramientas, `AGENTS.md`), Desarrollador 60 mil de entrada y 15 mil de salida por tarea, revisión del Tech Lead 15 mil de entrada, verificación de QA 20 mil de entrada, salida de pruebas 10 mil antes y 3 mil después. La caché de prompts reduce todas las filas en un factor parecido, así que los porcentajes valen más que los montos.

| Configuración | Llamadas por bloque | Costo estimado por bloque | Frente a 0.2 |
| --- | --- | --- | --- |
| 0.2, todo en Opus | 16 | unos US$ 5,20 | — |
| 0.3 **quality** (solo cambios de contexto) | 12 | unos US$ 4,40 | cerca de 15% menos |
| 0.3 **balanced** | 12 | unos US$ 3,50 | cerca de 35% menos |
| 0.3 **economy** | 12 | unos US$ 1,70 | cerca de 65% menos |

Los escalados devuelven parte del costo cuando ocurren; espéralos en una minoría de tareas. Con una suscripción de Claude, las mismas proporciones aplican a tus límites de uso en lugar de dólares.

Para comprobarlo en tu proyecto, ejecuta `/beltcrew:usage`: lee los conteos de tokens de tus logs locales y muestra el costo por rol y por bloque. Los dólares son precios de lista, no tu factura.

## Compromisos

- **balanced** mantiene las decisiones de diseño (architect) en tu modelo principal y ejecuta planificación, revisión e implementación en Sonnet; las revisiones de alto riesgo y los fallos repetidos suben al modelo de escalado. El riesgo está en QA con Haiku: puede dejar pasar un fallo sutil. La línea de confianza, las reglas de escalado, la propia revisión del Tech Lead y la validación completa al cierre son las redes de seguridad.
- **economy** pone al Desarrollador en Sonnet. Bueno para trabajo rutinario en una base bien probada; espera más rondas de "changes requested" en tareas difíciles, y cada fallo repetido escala a Opus. Evítalo en épicas de alto riesgo.
- **quality** es el comportamiento de la 0.2 solo con el ahorro de contexto. Úsalo en una épica crítica, o para comparar.
- Verificar por entrega significa que un problema en la primera tarea de una entrega aparece un poco después. Las tareas de las que dependen otras, y las de alto riesgo, se siguen verificando solas.
- En modo completo el Tech Lead no vuelve a correr las pruebas: lo hace QA. En el ligero las corre el Tech Lead, porque es el único verificador. Un par de ojos deja pasar más que dos; usa el completo cuando eso importe.
- El modo MVP cambia revisión por velocidad. Úsalo para saber si una idea tiene sentido, no para mantener un producto del que la gente depende.
- El modo Squad cambia tokens por tiempo: carga más contexto a la vez, además de un contrato y una tarea de integración. En la primera prueba (una app nueva y pequeña, una ola de 3 tareas cortas, unos US$ 4,20), la ola tardó 1,3 minutos en lugar de unos 3, en un bloque de 25: la planificación, la revisión y QA se llevaron el resto. Solo compensa cuando cada tarea de la ola es larga. `/beltcrew:usage` muestra, por bloque, el tiempo que trabajó el equipo y el tiempo de reloj: si son casi iguales, la división no compensó.

# Costo y modelos

Beltcrew gasta tokens de dos formas: el **modelo** en que corre cada rol y el **contexto** que carga cada rol. La versión 0.3 reduce ambas cosas sin quitar ninguna verificación: cada tarea sigue revisada, cada escenario sigue verificado y cada afirmación sigue respaldada por evidencia.

## Modelo por rol

`.beltcrew/config.json` define un modelo por rol. `/beltcrew:init` pregunta qué preset usar; puedes editar cualquier valor después.

| Rol | economy | balanced (por defecto) | quality |
| --- | --- | --- | --- |
| product-owner | haiku | sonnet | inherit |
| architect | sonnet | inherit | inherit |
| tech-lead | sonnet | inherit | inherit |
| developer | sonnet | inherit | inherit |
| qa | haiku | haiku | inherit |

`inherit` es el modelo de tu conversación principal. El Conductor pasa el modelo configurado cada vez que llama a un rol.

```json
"costPreset": "balanced",
"models": { "product-owner": "sonnet", "architect": "inherit", "tech-lead": "inherit", "developer": "inherit", "qa": "haiku" },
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

## Menos contexto, mismas verificaciones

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

Una **estimación, no una medición**: un bloque en modo completo con 4 tareas en 2 entregas, todo en Claude Opus 5.5 en la 0.2, precios de lista de la API (US$ 4/20 por millón de tokens de entrada/salida en Opus 5.5, US$ 2/10 en Sonnet 5.5, US$ 0,10/0,50 en Haiku 5.5). Supuestos por llamada: unos 15 mil tokens fijos de inicio (prompt de sistema, herramientas, `AGENTS.md`), Desarrollador 60 mil de entrada y 15 mil de salida por tarea, revisión del Tech Lead 15 mil de entrada, verificación de QA 20 mil de entrada, salida de pruebas 10 mil antes y 3 mil después. La caché de prompts reduce todas las filas en un factor parecido, así que los porcentajes valen más que los montos.

| Configuración | Llamadas por bloque | Costo estimado por bloque | Frente a 0.2 |
| --- | --- | --- | --- |
| 0.2, todo en Opus | 16 | unos US$ 5,20 | — |
| 0.3 **quality** (solo cambios de contexto) | 12 | unos US$ 4,40 | cerca de 15% menos |
| 0.3 **balanced** | 12 | unos US$ 3,50 | cerca de 35% menos |
| 0.3 **economy** | 12 | unos US$ 1,70 | cerca de 65% menos |

El modo ligero no tiene Product Owner y llama al Tech Lead solo para la revisión de código (unos 15k tokens de entrada por tarea o entrega, desde la próxima versión), así que la parte de QA es mayor y el preset balanced ahorra proporcionalmente más. Los escalados devuelven parte del costo cuando ocurren; espéralos en una minoría de tareas. Con una suscripción de Claude, las mismas proporciones aplican a tus límites de uso en lugar de dólares.

Para comprobarlo en tu proyecto, compara el costo o el uso de dos bloques parecidos, antes y después, por ejemplo con `/cost` en Claude Code o en la página de uso de la Console.

## Compromisos

- **balanced** mantiene la planificación y la implementación en tu modelo principal. El riesgo está en QA con Haiku: puede dejar pasar un fallo sutil. La línea de confianza, las reglas de escalado, la propia revisión del Tech Lead y la validación completa al cierre son las redes de seguridad.
- **economy** pone al Desarrollador en Sonnet. Bueno para trabajo rutinario en una base bien probada; espera más rondas de "changes requested" en tareas difíciles, y cada fallo repetido escala a Opus. Evítalo en épicas de alto riesgo.
- **quality** es el comportamiento de la 0.2 solo con el ahorro de contexto. Úsalo en una épica crítica, o para comparar.
- Verificar por entrega significa que un problema en la primera tarea de una entrega aparece un poco después. Las tareas de las que dependen otras, y las de alto riesgo, se siguen verificando solas.
- El Tech Lead ya no vuelve a correr las pruebas. La independencia la mantiene QA, que sigue corriéndolas por su cuenta.

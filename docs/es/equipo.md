# El equipo

El valor de un equipo no es "más IA". Es que **quien escribe no es quien verifica**: el Product Owner no defiende el código, QA no defiende la implementación y el Tech Lead revisa un diff que no escribió.

| Rol | Entra cuando | Entrega |
| --- | --- | --- |
| Conductor (conversación principal) | Siempre | Elección de modo, propuesta de bloque, registro de decisiones, estado, cierre. El único que te habla |
| Product Owner | Cada pedido nuevo en modo completo | `story.md`: valor, criterios de aceptación con ejemplos concretos, fuera de alcance, peso |
| Arquitecto | Solo con decisiones de diseño o riesgo alto | ADRs con alternativas y cuándo revisarlas; contratos entre las partes; la auditoría de arquitectura |
| Tech Lead | Después de la historia; después de la aprobación; después de cada entrega | `block.md`, las tareas, el plan, una revisión de código de cada entrega (`reviews.md`); en modo ligero, la verificación única |
| Desarrollador (full-cycle) | En cada tarea | Código, pruebas, notas de release, rollback y monitoreo, evidencia |
| QA | Modo completo y riesgo alto: antes (escenarios) y después (verificación). Cualquier modo: pruebas en build, emulador o navegador | `qa-report.md`, con intentos de romper la entrega; guías manuales para ti |

## Modos
Puedes fijar el modo en el pedido (`/beltcrew:start lean ...`) o en todo el proyecto (`defaultMode` en `.beltcrew/config.json`). Si no, el Conductor elige completo o ligero y registra la elección, con el motivo, como la primera decisión asumida. La propuesta de bloque lo muestra, y puedes cambiarlo al aprobar.

| Modo | Para | Quién trabaja | Quién verifica |
| --- | --- | --- | --- |
| **Completo** (`full`) | Feature nueva o épica, decisión de arquitectura, riesgo alto, varias áreas | Todo el equipo | El Tech Lead revisa el código, QA verifica los escenarios |
| **Ligero** (`lean`) | Una corrección o entrega pequeña en un área | Conductor + Desarrollador | El Tech Lead, en una verificación única. QA entra con riesgo alto |
| **MVP** (`mvp`) | Probar rápido si una idea tiene sentido | La conversación principal, sola | Nadie, salvo una revisión de lanzamiento obligatoria cuando hay pagos, login, datos personales o subidas de archivos |
| **Refactor** (`refactor`) | Pagar deuda técnica en un producto que funciona | Todo el equipo | QA protege el comportamiento actual con pruebas antes del primer cambio; el Tech Lead revisa |
| **Squad** (`squad`) | Terminar antes un bloque grande con partes independientes | Todo el equipo, con hasta 3 desarrolladores al mismo tiempo | Como en el completo, con las partes ya unidas |

### Modo MVP
`/beltcrew:start mvp <idea>` escribe una página para que la apruebes: el flujo que prueba la idea, el alcance cerrado, el stack fijado y las reglas de oro que nunca pueden romperse. Después construye una etapa a la vez. Desde la primera pantalla, el producto queda abierto para que lo pruebes, y cada etapa se mira y se corrige antes de la siguiente. Las pruebas solo son obligatorias donde un error sale caro, y cada atajo queda registrado como `Debt:`. El Conductor nunca elige este modo por su cuenta. Cerrar el bloque no significa que la idea quedó probada: pruébala, cuenta cómo fue, y la respuesta queda guardada en la misma página. Cuando la idea funcione, vuelve a `auto` y paga primero las deudas donde el producto más va a cambiar.

### Modo Refactor
`/beltcrew:refactor` audita el proyecto sin cambiar nada. El Arquitecto mira arquitectura, herramientas y dependencias; el Tech Lead mira el código, empezando por los archivos que más cambian, porque la deuda en código que nadie toca no cuesta nada. Recibes hasta 10 deudas en `docs/architecture/tech-debt.md`, cada una con evidencia de lo que cuesta, y eliges cuáles pagar: `/beltcrew:start refactor T1 T3`. Lo que ven las personas no cambia. Los bugs encontrados en el camino se informan, no se corrigen en silencio.

### Modo Squad
`/beltcrew:start squad <pedido>` es el modo completo con hasta 3 desarrolladores trabajando al mismo tiempo. Compra tiempo, no tokens: espera el mismo costo o un poco más. El bloque avanza en olas: primero una **base** (el contrato entre las partes, tipos, base de datos), después 2 o 3 tareas **juntas**, cada una dueña de sus archivos, y al final una **integración** que las conecta. Cada desarrollador trabaja en una copia separada del proyecto (un worktree de git que incluye lo que aún no tiene commit), y el resultado vuelve sin tocar tu rama, tus commits ni tu index. La revisión y QA se hacen sobre el conjunto. Si el pedido no se divide en tareas independientes, la propuesta lo avisa y recomienda el modo completo. El Conductor puede ofrecer este modo, pero nunca lo elige por su cuenta.

## Calidad de código
Cada entrega recibe una revisión de código del Tech Lead, que no la escribió, en modo completo y ligero. La revisión comprueba el ADR de arquitectura del proyecto, las reglas generales de calidad (`AGENTS.md` sección 19: nombres, unidades pequeñas, sin duplicación, simple antes que ingenioso, errores explícitos, sin restos) y las reglas de área: backend (`B*`: capas y dirección de las dependencias, casos de uso, mapeo en la frontera, SOLID y patrones de diseño solo donde resuelven un problema nombrado) y UI (`U*`: componentización, estado, accesibilidad, rendimiento). Los bugs y la seguridad van primero, cada uno con la entrada que lo provoca; después las reglas, cada hallazgo con su ID. Un hallazgo es bloqueante o sugerencia; uno bloqueante se corrige o se registra como decisión asumida para que la revises. Cuando el proyecto tiene una herramienta que verifica dependencias entre capas, corre junto con el lint.

## Pantallas vistas funcionando
Las pruebas de componentes no miden el diseño en pantalla. Por eso, un bloque que cambia una pantalla solo se cierra después de que alguien la abrió y la miró, en dos tamaños, junto a tu diseño cuando existe. El equipo lo hace con `look.mjs`, que abre el producto en un navegador local sin ventana (Chrome, Chromium o Edge; Node 22 o posterior), recorre el flujo tocando los botones, guarda las imágenes en `.beltcrew/logs/look/` y lista botones gigantes o tapados, páginas demasiado anchas, imágenes rotas y errores. Cuando el producto no abre en el navegador, te pide que mires. En una app móvil, esto prueba el diseño y el flujo, no el dispositivo.

## Servicios fuera del código
`/beltcrew:connect` configura lo que vive en paneles web: tiendas, cobros, anuncios, nube, webhooks. Lee el proyecto, mira los paneles y compara los nombres entre ellos, porque un nombre distinto rompe el producto sin mostrar error. Después recibes una tabla, "sitio, campo, valor", y la apruebas una vez. El equipo la rellena con una herramienta de navegador como [Claude in Chrome](https://code.claude.com/docs/en/chrome), con las cuentas en las que ya iniciaste sesión, y revisa la pantalla antes y después de cada guardado. Sin herramienta de navegador, recibes un paso a paso.

El inicio de sesión, los códigos, las contraseñas, las claves secretas y los datos de tarjeta quedan contigo. Activar una venta, publicar, gastar dinero, borrar y dar acceso siempre piden otra aprobación. El estado queda en `docs/ops-status.md`, sin secretos ni IDs de cuenta, para que puedas parar y continuar después; `/beltcrew:connect check` solo verifica. La primera receta cubre suscripciones de Google Play con RevenueCat; para otros servicios, el equipo lee la documentación oficial.

## Tareas
Cuando apruebas un bloque, el Tech Lead lo divide en tareas. Cada tarea es un archivo que indica por dónde empieza el trabajo. Abre con su valor en lenguaje sencillo, lo que ganan las personas cuando esté lista, y es lo primero que muestra `/beltcrew:panel`. Una tarea dice **qué** entregar y **cómo verificarlo**, nunca el paso a paso: la implementación la decide el Desarrollador, como en el [modelo full-cycle](https://netflixtechblog.com/full-cycle-developers-at-netflix-a08c31f83249). Las tareas corren de una en una, excepto en el modo Squad. El Desarrollador puede devolver una tarea, y debe hacerlo tras dos intentos sin avance; si eso cambia el alcance aprobado, vuelve a ti.

En un bloque con varias entregas, solo la próxima se planifica en detalle. Las demás quedan como un esbozo corto, con los permisos y dependencias que se espera que necesiten, y reciben sus escenarios y tareas cuando llega su turno. Apruebas el bloque una vez; solo hay otra pregunta si una entrega posterior necesita algo de alto riesgo que la aprobación no mencionó.

## Personalizar un rol
El Tech Lead tiene dos archivos: `tech-lead.md` planifica, `tech-lead-review.md` revisa. Copia `agents/<rol>.md` del plugin a `.claude/agents/` de tu proyecto y edítalo. El Conductor prefiere la copia del proyecto.

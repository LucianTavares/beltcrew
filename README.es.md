<div align="center">

# Beltcrew

**Convierte Claude Code en un equipo de ingeniería completo: PO, Arquitecto, Tech Lead, Desarrollador y QA.**<br>
Apruebas el alcance una vez. El equipo planifica, implementa, revisa y prueba, y nada se declara terminado sin evidencia.

[![Licencia: MIT](https://img.shields.io/badge/licencia-MIT-blue.svg)](LICENSE)
[![Versión](https://img.shields.io/github/v/tag/LucianTavares/beltcrew?label=versi%C3%B3n&color=informational)](CHANGELOG.md)
[![Checks](https://github.com/LucianTavares/beltcrew/actions/workflows/check.yml/badge.svg)](https://github.com/LucianTavares/beltcrew/actions/workflows/check.yml)
[![Plugin de Claude Code](https://img.shields.io/badge/Claude_Code-plugin-D97757)](#inicio-rápido)
[![Funciona también con](https://img.shields.io/badge/funciona_tambi%C3%A9n_con-Codex_·_Cursor_·_Copilot_·_Gemini_CLI-555)](#funciona-más-allá-de-claude-code)
[![Estrellas en GitHub](https://img.shields.io/github/stars/LucianTavares/beltcrew?style=social)](https://github.com/LucianTavares/beltcrew/stargazers)

[English](README.md) · [Português](README.pt-BR.md) · **Español**

<img src="docs/assets/demo.svg" alt="Demo de Beltcrew: instalar el plugin, ejecutar /beltcrew:init y luego /beltcrew:start entrega un bloque tarea por tarea con revisión de código y QA" width="860">

<sub>Sesión ilustrativa y resumida. La salida real es más larga y en el idioma que elijas.</sub>

</div>

> Beltcrew significa "equipo de la cinta": un equipo de especialistas en una línea continua, del pedido a producción, con verificación en cada etapa.

## Inicio rápido

```bash
claude plugin marketplace add LucianTavares/beltcrew
claude plugin install beltcrew@beltcrew
```

Después, dentro de Claude Code, en cualquier proyecto (nuevo o existente):

```text
/beltcrew:init
/beltcrew:start agregar una pantalla de login con correo y contraseña
```

`/beltcrew:init` detecta tu stack, muestra una vista previa y no escribe nada hasta que apruebes. Nunca hace commit.

## Por qué usar Beltcrew

Los agentes de código con IA son rápidos, pero solos se saltan las etapas que un buen equipo nunca se salta. Beltcrew devuelve esas etapas, sin que tengas que vigilar cada paso.

| Sin un harness | Con Beltcrew |
| --- | --- |
| Explicas tus reglas otra vez en cada sesión | `AGENTS.md`, reglas por área y perfiles de stack se cargan siempre |
| El agente pregunta todo, o no pregunta nada | Apruebas el bloque **una vez**; solo se detiene ante lo irreversible, lo externo o lo que cambia el objetivo |
| "¡Listo!" sin prueba | Escenarios de prueba escritos antes del código, verificados por QA, evidencia simulada siempre declarada |
| Código que nadie revisó | Revisión del Tech Lead en cada entrega (menos en el modo MVP, que lo avisa), cada hallazgo citando una regla (Clean Architecture, SOLID, accesibilidad, rendimiento) |
| Pequeñas decisiones tomadas en silencio | Decisiones de bajo riesgo registradas con el motivo y cómo revertirlas, listadas en el PR |
| Cada llamada en el modelo más caro | Un modelo por rol (QA en uno pequeño), escalando solo cuando una verificación tiene dudas o falla repetidamente |
| Un `git push` con pruebas rotas, o un secreto en el chat | Hooks que bloquean el push cuando la validación falla y mantienen los secretos fuera de la conversación |

Nació de un método de trabajo refinado durante meses desarrollando apps móviles con Claude Code. Cada regla trae el motivo por el que existe, muchas veces un incidente que evita.

## Qué obtienes

- **Un equipo de cinco roles** como subagentes de Claude Code, cada uno con un contexto pequeño y enfocado, y un Conductor (tu conversación principal) que elige el modo **completo** o **ligero** para cada pedido, salvo que fijes uno. El modo **MVP** existe para probar una idea rápido, el **refactor** para pagar deuda técnica, y el **squad** para hasta 3 desarrolladores al mismo tiempo.
- **Bloques aprobados una vez.** Apruebas el alcance, no cada paso.
- **Decisiones asumidas, revisadas al final**, en el cierre del bloque y en el PR.
- **Revisión de código contra reglas de arquitectura y calidad** en cada entrega, en los modos completo y ligero.
- **Escenarios de prueba antes del código**, cada uno con su medio de prueba: automatizado, entorno real o tus propias manos.
- **Pantallas vistas antes de cerrar:** el equipo abre el producto en el navegador, recorre el flujo y lo compara con tu diseño.
- **También la configuración fuera del código:** apruebas una lista, y el equipo rellena los paneles en tu propio navegador. El inicio de sesión, los secretos, la publicación y el dinero quedan contigo.
- **Salvaguardas aplicadas, no solo escritas:** permisos, validación antes del push, protección de secretos.
- **Perfiles de stack:** `mobile-expo`, `mobile-flutter`, `web-next`, `api-node`, `python`, `go` y `generic`. El núcleo nunca nombra herramientas; los perfiles sí.
- **Costo bajo control:** presets **economy**, **balanced** y **quality**; ver [docs/es/costo.md](docs/es/costo.md).
- **Documentación en inglés, portugués y español.** El equipo te habla en el idioma que elijas.

### Funciona más allá de Claude Code

El `AGENTS.md` generado lo leen Codex, Cursor, GitHub Copilot y Gemini CLI. En esas herramientas no hay subagentes, así que el asistente asume cada rol por turno.

### Actualizar

```bash
claude plugin marketplace update beltcrew
claude plugin update beltcrew@beltcrew
```

Reinicia Claude Code y ejecuta `/beltcrew:update` en cada proyecto. Muestra un diff de lo que cambia la nueva versión y conserva las reglas propias del proyecto. El [CHANGELOG](CHANGELOG.md) lista lo que cambia cada versión.

## Comandos

| Comando | Qué hace |
| --- | --- |
| `/beltcrew:init` | Configura Beltcrew en el proyecto: perfiles, `AGENTS.md`, `CLAUDE.md`, permisos, reglas por área, plan y adaptadores |
| `/beltcrew:start [full\|lean\|mvp\|refactor\|squad] <pedido>` | Elige el modo (o usa el tuyo), arma la propuesta de bloque y conduce el bloque aprobado tarea por tarea. Sin pedido, continúa el bloque actual |
| `/beltcrew:close-block` | Ejecuta la validación completa, reúne el informe de QA, actualiza el plan y sugiere el siguiente bloque |
| `/beltcrew:refactor` | Audita un proyecto existente y lista hasta 10 deudas técnicas, con evidencia, para que elijas. No cambia código |
| `/beltcrew:connect [servicio \| check]` | Configura servicios fuera del código (tiendas, cobros, nube, webhooks): apruebas una lista de sitio, campo y valor, y el equipo rellena los paneles en tu navegador y prueba que la conexión funciona |
| `/beltcrew:panel [stop]` | Abre una página local, solo de lectura, con el bloque en curso: quién trabaja y en qué, tareas, revisión, pruebas y lo que te espera. `/beltcrew:start` ya abre la página; usa este comando para reabrirla o detenerla |
| `/beltcrew:usage` | Muestra tokens y costo aproximado por rol y por bloque, a partir de tus logs locales |
| `/beltcrew:release` | Versión, checklist de producción y notas de "qué cambia para quien lo usa" |
| `/beltcrew:update` | Actualiza los archivos de Beltcrew del proyecto a la versión instalada, con un diff para aprobar |

## Cómo fluye un bloque

```text
Tú ──► Product Owner ──► Arquitecto (solo para decisiones de diseño) ──► Tech Lead + QA
                                                                        │ propuesta de bloque
                                                              Apruebas una vez
                                                                        │
         Cierre ◄── QA verifica ◄── Tech Lead revisa ◄── Desarrollador, tarea por tarea
                         │ escenario falló          │ tarea devuelta
                         └──────────► vuelve al Desarrollador
```

Más detalles en [docs/es/equipo.md](docs/es/equipo.md) y [docs/es/primeros-pasos.md](docs/es/primeros-pasos.md).

## Estado

Versión 0.8. Probado primero en apps móviles con Expo, ahora con perfiles para web, APIs, Python y Go. Comentarios y nuevos perfiles son bienvenidos: consulta [CONTRIBUTING.md](CONTRIBUTING.md).

## ¿Te gusta? Dale una estrella ⭐

Si Beltcrew te ahorra una ronda de revisión o atrapa un bug antes de producción, una [estrella en GitHub](https://github.com/LucianTavares/beltcrew/stargazers) ayuda a otros desarrolladores a encontrarlo. Los issues contando qué funcionó y qué no son igual de bienvenidos.

## Contribuciones y seguridad

Las contribuciones son bienvenidas: consulta [CONTRIBUTING.md](CONTRIBUTING.md) y el [código de conducta](CODE_OF_CONDUCT.md). Los issues y PRs pueden escribirse en español. Las vulnerabilidades se reportan en privado, como explica [SECURITY.md](SECURITY.md).

## Licencia

[MIT](LICENSE)

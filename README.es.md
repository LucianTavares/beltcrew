# Beltcrew

[English](README.md) · [Português](README.pt-BR.md) · **Español**

> Beltcrew significa "equipo de la cinta": un equipo de especialistas en una línea continua, del pedido a producción, con verificación en cada etapa.

Un harness para agentes de código basados en LLM, de código abierto y agnóstico de stack. Empieza cualquier proyecto con un equipo de IA listo para trabajar como trabaja un buen equipo.

Beltcrew convierte tu asistente de código en un equipo: **Product Owner, Arquitecto, Tech Lead, Desarrollador full-cycle y QA**. Apruebas el alcance de un bloque de trabajo **una sola vez**; el equipo planifica, lo divide en tareas, implementa, revisa y verifica, y solo se detiene en lo que realmente te necesita. Nada se declara terminado sin evidencia.

Nació de un método de trabajo refinado durante meses desarrollando apps móviles con Claude Code. Cada regla trae el motivo por el que existe, muchas veces un incidente que evita.

## Qué obtienes

- **Orquestación multiagente de LLMs:** un equipo de cinco roles como subagentes de Claude Code, cada uno con un contexto pequeño y enfocado, y un Conductor (tu conversación principal) que elige el modo de cada tarea, **completo** o **ligero**, y lo muestra en la propuesta de bloque.
- **Bloques aprobados una vez.** Apruebas el alcance, no cada paso. El equipo solo se detiene ante lo irreversible, lo externo o lo que cambia el objetivo, y ante fallas que no puede resolver.
- **Decisiones asumidas, revisadas al final.** Las elecciones de bajo riesgo (reversibles, locales, dentro del objetivo) se toman como el equipo las recomendaría y se registran con el motivo y cómo revertirlas. Revisas la lista en el cierre del bloque y en el PR, en lugar de responder una por una en el camino.
- **Revisión de código contra reglas de arquitectura y calidad** en cada tarea, en ambos modos: Clean Architecture y SOLID en el backend, componentización, estado, accesibilidad y rendimiento en la UI, patrones de diseño solo donde resuelven un problema nombrado. Cada hallazgo cita el ID de la regla; los bloqueantes se corrigen o se listan para tu revisión.
- **Escenarios de prueba antes del código**, cada uno con su medio de prueba (automatizado, entorno real o tus propias manos), y la evidencia simulada siempre declarada como simulada.
- **Salvaguardas aplicadas, no solo escritas:** permisos que dejan correr lecturas y pruebas libremente, hooks que bloquean el push cuando la validación falla y mantienen los secretos fuera de la conversación.
- **Perfiles de stack:** `mobile-expo`, `mobile-flutter`, `web-next`, `api-node`, `python`, `go` y `generic`. El núcleo nunca nombra herramientas; los perfiles sí.
- **Funciona más allá de Claude Code:** el `AGENTS.md` generado lo leen Codex, Cursor, GitHub Copilot y Gemini CLI.
- **Costo bajo control:** cada rol corre en el LLM definido para él (QA en un modelo pequeño por defecto), escalando a uno más fuerte cuando una verificación tiene dudas o falla repetidamente. Presets **economy**, **balanced** y **quality**; ver [docs/es/costo.md](docs/es/costo.md).
- **Documentación en inglés, portugués y español.** El equipo te habla en el idioma que elijas.

## Inicio rápido (Claude Code)

```bash
# 1. Agrega el marketplace e instala el plugin
claude plugin marketplace add LucianTavares/beltcrew
claude plugin install beltcrew@beltcrew

# 2. En tu proyecto, abre Claude Code y ejecuta
/beltcrew:init

# 3. Pide algo
/beltcrew:start agregar una pantalla de login con correo y contraseña
```

`/beltcrew:init` detecta tu stack, muestra una vista previa y no escribe nada hasta que apruebes. Nunca hace commit.

### Actualizar

```bash
# En la terminal
claude plugin marketplace update beltcrew
claude plugin update beltcrew@beltcrew
```

Reinicia Claude Code y ejecuta `/beltcrew:update` en cada proyecto. Muestra un diff de lo que cambia la nueva versión y conserva las reglas propias del proyecto. El [CHANGELOG](CHANGELOG.md) lista lo que cambia cada versión.

## Comandos

| Comando | Qué hace |
| --- | --- |
| `/beltcrew:init` | Configura Beltcrew en el proyecto: perfiles, `AGENTS.md`, `CLAUDE.md`, permisos, reglas por área, plan y adaptadores |
| `/beltcrew:start <pedido>` | Elige el modo, arma la propuesta de bloque con el equipo y conduce el bloque aprobado tarea por tarea |
| `/beltcrew:close-block` | Ejecuta la validación completa, reúne el informe de QA, actualiza el plan y sugiere el siguiente bloque |
| `/beltcrew:release` | Versión, checklist de producción y notas de "qué cambia para quien lo usa" |
| `/beltcrew:update` | Actualiza los archivos de Beltcrew del proyecto a la versión instalada, con un diff para aprobar |

Más detalles en [docs/es/equipo.md](docs/es/equipo.md) y [docs/es/primeros-pasos.md](docs/es/primeros-pasos.md).

## Contribuciones y seguridad

Las contribuciones son bienvenidas: consulta [CONTRIBUTING.md](CONTRIBUTING.md) y el [código de conducta](CODE_OF_CONDUCT.md). Los issues y PRs pueden escribirse en español. Las vulnerabilidades se reportan en privado, como explica [SECURITY.md](SECURITY.md).

## Licencia

[MIT](LICENSE)

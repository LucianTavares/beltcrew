# Pitcrew

[English](README.md) · [Português](README.pt-BR.md) · **Español**

> Pitcrew significa "equipo de boxes": el equipo de especialistas que deja el auto listo, rápido y con verificación.

Un harness de ingeniería con IA, de código abierto y agnóstico de stack. Empieza cualquier proyecto con un equipo de IA listo para trabajar como trabaja un buen equipo.

Pitcrew convierte tu asistente de código en un equipo: **Product Owner, Arquitecto, Tech Lead, Desarrollador full-cycle y QA**. Apruebas el alcance de un bloque de trabajo **una sola vez**; el equipo planifica, lo divide en tareas, implementa, revisa y verifica, y solo se detiene en lo que realmente te necesita. Nada se declara terminado sin evidencia.

Nació de un método de trabajo refinado durante meses desarrollando apps móviles con Claude Code. Cada regla trae el motivo por el que existe, muchas veces un incidente que evita.

## Qué obtienes

- **Un equipo de cinco roles** como subagentes de Claude Code, y un Conductor (tu conversación principal) que propone el modo de cada tarea, **completo** o **ligero**, y te pregunta si estás de acuerdo.
- **Bloques aprobados una vez.** Apruebas el alcance, no cada paso. El equipo solo se detiene por decisiones de diseño, alcance que crece, comandos de build o fallas que no puede resolver.
- **Escenarios de prueba antes del código**, cada uno con su medio de prueba (automatizado, entorno real o tus propias manos), y la evidencia simulada siempre declarada como simulada.
- **Salvaguardas aplicadas, no solo escritas:** permisos que dejan correr lecturas y pruebas libremente, hooks que envían ediciones por script a aprobación, bloquean el push cuando la validación falla y mantienen los secretos fuera de la conversación.
- **Perfiles de stack:** `mobile-expo`, `mobile-flutter`, `web-next`, `api-node`, `python`, `go` y `generic`. El núcleo nunca nombra herramientas; los perfiles sí.
- **Funciona más allá de Claude Code:** el `AGENTS.md` generado lo leen Codex, Cursor, GitHub Copilot y Gemini CLI.
- **Documentación en inglés, portugués y español.** El equipo te habla en el idioma que elijas.

## Inicio rápido (Claude Code)

```bash
# 1. Agrega el marketplace e instala el plugin
claude plugin marketplace add LucianTavares/pitcrew
claude plugin install pitcrew@pitcrew

# 2. En tu proyecto, abre Claude Code y ejecuta
/pitcrew:init

# 3. Pide algo
/pitcrew:start agregar una pantalla de login con correo y contraseña
```

`/pitcrew:init` detecta tu stack, muestra una vista previa y no escribe nada hasta que apruebes. Nunca hace commit.

## Comandos

| Comando | Qué hace |
| --- | --- |
| `/pitcrew:init` | Configura Pitcrew en el proyecto: perfiles, `AGENTS.md`, `CLAUDE.md`, permisos, reglas por área, plan y adaptadores |
| `/pitcrew:start <pedido>` | Propone el modo, arma la propuesta de bloque con el equipo y conduce el bloque aprobado tarea por tarea |
| `/pitcrew:close-block` | Ejecuta la validación completa, reúne el informe de QA, actualiza el plan y sugiere el siguiente bloque |
| `/pitcrew:release` | Versión, checklist de producción y notas de "qué cambia para quien lo usa" |
| `/pitcrew:update` | Actualiza los archivos de Pitcrew del proyecto a la versión instalada, con un diff para aprobar |

Más detalles en [docs/es/equipo.md](docs/es/equipo.md) y [docs/es/primeros-pasos.md](docs/es/primeros-pasos.md).

## Licencia

[MIT](LICENSE)

# Primeros pasos

## 1. Instalar
```bash
claude plugin marketplace add LucianTavares/beltcrew
claude plugin install beltcrew@beltcrew
```

Para probar una copia local sin instalar: `claude --plugin-dir /ruta/a/beltcrew`.

## 2. Configurar un proyecto
Abre Claude Code en el proyecto (nuevo o existente) y ejecuta `/beltcrew:init`. Va a:
1. leer el proyecto (manifiestos, scripts, CI, hooks de git, instrucciones de IA existentes);
2. proponer los perfiles de stack y los comandos que se ejecutan sin aprobación;
3. hacer algunas preguntas de una vez: tu idioma, política de commit, archivo de plan, preset de costo (ver [costo.md](costo.md)), otras herramientas de IA, hook de pre-push;
4. mostrar una vista previa y esperar tu aprobación;
5. escribir los archivos, combinándolos con lo que ya existe, y listarlos. Nunca hace commit.

| Creado | Para qué |
| --- | --- |
| `AGENTS.md` | Las reglas, que lee cualquier herramienta de IA |
| `CLAUDE.md` | Importa `AGENTS.md` y agrega lo específico de Claude Code |
| `.claude/settings.json` | Permisos: lectura y validación libres; commit, push y borrados piden aprobación; secretos bloqueados |
| `.claude/rules/` | Reglas que solo se cargan en los archivos correspondientes (interfaz, backend, stack) |
| `.beltcrew/config.json` | Idioma, perfiles, comandos, archivo de plan, modo por defecto, modelo por rol |
| `.beltcrew/bin/` | `run-check.sh`: ejecuta los comandos de validación y muestra solo el resultado |
| `.beltcrew/templates/` | Plantillas de bloque, tarea, ADR, PR, incidente y release |
| `.beltcrew/work/` | Una carpeta por bloque con la historia, el plan, las tareas y el informe de QA |
| `PLAN.md` | Solo el estado actual |

## 3. Trabajar
```text
/beltcrew:start <lo que quieres>
```
El Conductor elige el modo **completo** o **ligero** (o usa el que indiques: `/beltcrew:start mvp <idea>`; ver [equipo.md](equipo.md)) y te trae una propuesta de bloque para aprobar, con las preguntas que realmente te necesitan. Dentro del bloque, el equipo toma solo las decisiones de bajo riesgo (reversibles, locales, dentro del objetivo) y registra cada una en `decisions.md`; revisas esa lista en el cierre y en el PR. Solo pregunta antes de algo irreversible, externo o que cambie el objetivo.

Cuando un bloque se cierre, usa `/clear` antes del siguiente: todo lo necesario está en disco, y una conversación larga es lo que más cuesta. Para continuar un bloque más tarde, ejecuta `/beltcrew:start` sin pedido.

Para seguir el trabajo en el navegador no hace falta ejecutar nada: `/beltcrew:start` abre el panel cuando un bloque empieza o continúa (`"panel": false` en `.beltcrew/config.json` lo desactiva, y `/beltcrew:panel` lo reabre o lo detiene). Es una página de solo lectura, en tu propia máquina, con el agente activo y lo que está haciendo, las tareas, la revisión, las pruebas y un aviso cuando la conversación te espera. Sigues respondiendo en la conversación. La página sigue a los agentes por los logs de Claude Code; los bloques hechos en otras herramientas de IA muestran solo sus archivos.

## Otras herramientas de IA
Codex y Cursor leen `AGENTS.md` directamente. `/beltcrew:init` crea `GEMINI.md` para Gemini CLI y `.github/copilot-instructions.md` para GitHub Copilot cuando los eliges. En esas herramientas no hay subagentes: el asistente asume cada rol por turnos, siguiendo la sección 5 de `AGENTS.md`.

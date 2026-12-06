# Primeros pasos

## 1. Instalar
```bash
claude plugin marketplace add LucianTavares/beltcrew
claude plugin install beltcrew@beltcrew
```
Mientras el repositorio sea privado, tus credenciales de GitHub necesitan acceso a él.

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
| `.beltcrew/config.json` | Idioma, perfiles, comandos, archivo de plan, modelo por rol |
| `.beltcrew/templates/` | Plantillas de bloque, tarea, ADR, PR, incidente y release |
| `.beltcrew/work/` | Una carpeta por bloque con la historia, el plan, las tareas y el informe de QA |
| `PLAN.md` | Solo el estado actual |

## 3. Trabajar
```text
/beltcrew:start <lo que quieres>
```
El Conductor elige el modo **completo** o **ligero** y te trae una propuesta de bloque para aprobar, con las preguntas que realmente te necesitan. Dentro del bloque, el equipo toma solo las decisiones de bajo riesgo (reversibles, locales, dentro del objetivo) y registra cada una en `decisions.md`; revisas esa lista en el cierre y en el PR. Solo pregunta antes de algo irreversible, externo o que cambie el objetivo.

## Otras herramientas de IA
Codex y Cursor leen `AGENTS.md` directamente. `/beltcrew:init` crea `GEMINI.md` para Gemini CLI y `.github/copilot-instructions.md` para GitHub Copilot cuando los eliges. En esas herramientas no hay subagentes: el asistente asume cada rol por turnos, siguiendo la sección 5 de `AGENTS.md`.

# Primeiros passos

## 1. Instalar
```bash
claude plugin marketplace add LucianTavares/beltcrew
claude plugin install beltcrew@beltcrew
```

Para testar uma cópia local sem instalar: `claude --plugin-dir /caminho/para/beltcrew`.

## 2. Configurar um projeto
Abra o Claude Code no projeto (novo ou existente) e rode `/beltcrew:init`. Ele vai:
1. ler o projeto (manifestos, scripts, CI, hooks do git, instruções de IA existentes);
2. propor os perfis de stack e os comandos que rodam sem aprovação;
3. fazer algumas perguntas de uma vez: seu idioma, política de commit, arquivo de plano, preset de custo (veja [custo.md](custo.md)), outras ferramentas de IA, hook de pre-push;
4. mostrar uma prévia e esperar sua aprovação;
5. gravar os arquivos, juntando com o que já existe, e listá-los. Ele nunca faz commit.

| Criado | Para quê |
| --- | --- |
| `AGENTS.md` | As regras, lidas por qualquer ferramenta de IA |
| `CLAUDE.md` | Importa o `AGENTS.md` e acrescenta o que é específico do Claude Code |
| `.claude/settings.json` | Permissões: leitura e validação livres; commit, push e remoções pedem OK; segredos bloqueados |
| `.claude/rules/` | Regras que só carregam nos arquivos correspondentes (interface, backend, stack) |
| `.beltcrew/config.json` | Idioma, perfis, comandos, arquivo de plano, modo padrão, modelo por papel |
| `.beltcrew/bin/` | `run-check.sh`: roda os comandos de validação e mostra só o resultado |
| `.beltcrew/templates/` | Modelos de bloco, task, ADR, PR, incidente e release |
| `.beltcrew/work/` | Uma pasta por bloco com história, plano, tasks e relatório do QA |
| `PLAN.md` | Só o estado vigente |

## 3. Trabalhar
```text
/beltcrew:start <o que você quer>
```
O Condutor escolhe o modo **completo** ou **enxuto** (ou usa o que você indicar: `/beltcrew:start mvp <ideia>`; veja [equipe.md](equipe.md)) e traz uma proposta de bloco para você aprovar, junto com as perguntas que realmente precisam de você. Dentro do bloco, a equipe toma sozinha as decisões de baixo risco (reversíveis, locais, dentro do objetivo) e registra cada uma em `decisions.md`; você revisa essa lista no fechamento e no PR. Ela só pergunta antes de algo irreversível, externo ou que muda o objetivo.

Quando um bloco fechar, use `/clear` antes do próximo: tudo o que é preciso está em disco, e conversa longa é o que mais custa. Para continuar um bloco depois, rode `/beltcrew:start` sem pedido.

Para acompanhar o trabalho no navegador, não precisa rodar nada: o `/beltcrew:start` abre o painel quando um bloco começa ou continua (`"panel": false` no `.beltcrew/config.json` desliga, e `/beltcrew:panel` reabre ou para). É uma página só de leitura, na sua própria máquina, com o agente ativo e o que ele está fazendo, as tasks, a revisão, as provas e um destaque quando a conversa espera você. A resposta continua sendo na conversa. A página acompanha os agentes pelos logs do Claude Code; blocos feitos em outras ferramentas de IA mostram só os arquivos.

## Outras ferramentas de IA
Codex e Cursor leem o `AGENTS.md` direto. O `/beltcrew:init` cria o `GEMINI.md` para o Gemini CLI e o `.github/copilot-instructions.md` para o GitHub Copilot quando você os escolhe. Nessas ferramentas não há subagents: o assistente faz cada papel por vez, seguindo a seção 5 do `AGENTS.md`.

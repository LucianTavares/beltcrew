# Beltcrew

[English](README.md) · **Português** · [Español](README.es.md)

> Beltcrew significa "equipe da esteira": um time de especialistas numa linha contínua, do pedido à produção, com checagem em cada etapa.

Um harness para agentes de código baseados em LLM, open source e agnóstico de stack. Comece qualquer projeto com uma equipe de IA pronta para trabalhar do jeito que um bom time trabalha.

O Beltcrew transforma seu assistente de código em uma equipe: **Product Owner, Arquiteto, Tech Lead, Desenvolvedor full-cycle e QA**. Você aprova o escopo de um bloco de trabalho **uma única vez**; a equipe planeja, quebra em tasks, implementa, revisa e verifica, e só para no que realmente precisa de você. Nada é declarado pronto sem evidência.

Nasceu de um método de trabalho refinado em meses de desenvolvimento de apps mobile com o Claude Code. Cada regra traz o motivo de existir, muitas vezes um incidente que ela evita.

## O que você recebe

- **Orquestração multiagente de LLMs:** uma equipe de cinco papéis como subagents do Claude Code, cada um com um contexto pequeno e focado, e um Condutor (sua conversa principal) que escolhe o modo de cada tarefa, **completo** ou **enxuto**, e o mostra na proposta de bloco.
- **Blocos aprovados uma vez.** Você aprova o escopo, não cada passo. A equipe só para no que é irreversível, externo ou muda o objetivo, e em falhas que não consegue resolver.
- **Decisões assumidas, revisadas no final.** Escolhas de baixo risco (reversíveis, locais, dentro do objetivo) são tomadas como a equipe recomendaria e registradas com o motivo e como desfazer. Você revisa a lista no fechamento do bloco e no PR, em vez de responder uma por uma no caminho.
- **Revisão de código contra regras de arquitetura e qualidade** em toda task, nos dois modos: Clean Architecture e SOLID no back-end, componentização, estado, acessibilidade e performance na UI, padrões de projeto só onde resolvem um problema nomeado. Cada apontamento cita o ID da regra; os bloqueantes são corrigidos ou listados para sua revisão.
- **Cenários de teste antes do código**, cada um com o meio de prova (automatizado, ambiente real ou suas próprias mãos), e evidência simulada sempre declarada como simulada.
- **Garantias aplicadas, não só escritas:** permissões que deixam leitura e testes rodarem livres, hooks que bloqueiam o push quando a validação falha e mantêm segredos fora da conversa.
- **Perfis de stack:** `mobile-expo`, `mobile-flutter`, `web-next`, `api-node`, `python`, `go` e `generic`. O núcleo nunca cita ferramenta; os perfis citam.
- **Funciona além do Claude Code:** o `AGENTS.md` gerado é lido por Codex, Cursor, GitHub Copilot e Gemini CLI.
- **Custo sob controle:** cada papel roda no LLM definido para ele (o QA num modelo pequeno por padrão), escalando para um mais forte quando uma verificação fica em dúvida ou falha repetidamente. Presets **economy**, **balanced** e **quality**; veja [docs/pt-BR/custo.md](docs/pt-BR/custo.md).
- **Documentação em inglês, português e espanhol.** A equipe fala com você no idioma que você escolher.

## Começo rápido (Claude Code)

```bash
# 1. Adicione o marketplace e instale o plugin
claude plugin marketplace add LucianTavares/beltcrew
claude plugin install beltcrew@beltcrew

# 2. No seu projeto, abra o Claude Code e rode
/beltcrew:init

# 3. Peça algo
/beltcrew:start adicionar uma tela de login com e-mail e senha
```

O `/beltcrew:init` detecta sua stack, mostra uma prévia e não grava nada antes da sua aprovação. Ele nunca faz commit.

### Atualizar

```bash
# No terminal
claude plugin marketplace update beltcrew
claude plugin update beltcrew@beltcrew
```

Reinicie o Claude Code e rode `/beltcrew:update` em cada projeto. Ele mostra um diff do que a nova versão muda e mantém as regras próprias do projeto. O [CHANGELOG](CHANGELOG.md) lista o que cada versão muda.

## Comandos

| Comando | O que faz |
| --- | --- |
| `/beltcrew:init` | Configura o Beltcrew no projeto: perfis, `AGENTS.md`, `CLAUDE.md`, permissões, regras por área, plano e adaptadores |
| `/beltcrew:start <pedido>` | Escolhe o modo, monta a proposta de bloco com a equipe e conduz o bloco aprovado task por task |
| `/beltcrew:close-block` | Roda a validação completa, junta o relatório do QA, atualiza o plano e sugere o próximo bloco |
| `/beltcrew:release` | Versão, roteiro de produção e notas de "o que muda para quem usa" |
| `/beltcrew:update` | Atualiza os arquivos do Beltcrew no projeto para a versão instalada, com diff para aprovação |

Mais detalhes em [docs/pt-BR/equipe.md](docs/pt-BR/equipe.md) e [docs/pt-BR/primeiros-passos.md](docs/pt-BR/primeiros-passos.md).

## Contribuições e segurança

Contribuições são bem-vindas: veja o [CONTRIBUTING.md](CONTRIBUTING.md) e o [código de conduta](CODE_OF_CONDUCT.md). Issues e PRs podem ser escritos em português. Falhas de segurança são reportadas em privado, como explica o [SECURITY.md](SECURITY.md).

## Licença

[MIT](LICENSE)

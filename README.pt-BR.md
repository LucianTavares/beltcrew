<div align="center">

# Beltcrew

**Transforme o Claude Code numa equipe de engenharia completa: PO, Arquiteto, Tech Lead, Desenvolvedor e QA.**<br>
Você aprova o escopo uma vez. A equipe planeja, implementa, revisa e testa, e nada é declarado pronto sem evidência.

[![Licença: MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-blue.svg)](LICENSE)
[![Versão](https://img.shields.io/github/v/tag/LucianTavares/beltcrew?label=vers%C3%A3o&color=informational)](CHANGELOG.md)
[![Checks](https://github.com/LucianTavares/beltcrew/actions/workflows/check.yml/badge.svg)](https://github.com/LucianTavares/beltcrew/actions/workflows/check.yml)
[![Plugin do Claude Code](https://img.shields.io/badge/Claude_Code-plugin-D97757)](#começo-rápido)
[![Funciona também com](https://img.shields.io/badge/funciona_tamb%C3%A9m_com-Codex_·_Cursor_·_Copilot_·_Gemini_CLI-555)](#funciona-além-do-claude-code)
[![Estrelas no GitHub](https://img.shields.io/github/stars/LucianTavares/beltcrew?style=social)](https://github.com/LucianTavares/beltcrew/stargazers)

[English](README.md) · **Português** · [Español](README.es.md)

<img src="docs/assets/demo.svg" alt="Demo do Beltcrew: instalar o plugin, rodar /beltcrew:init e depois /beltcrew:start entrega um bloco task por task com revisão de código e QA" width="860">

<sub>Sessão ilustrativa e resumida. A saída real é mais longa e no idioma que você escolher.</sub>

</div>

> Beltcrew significa "equipe da esteira": um time de especialistas numa linha contínua, do pedido à produção, com checagem em cada etapa.

## Começo rápido

```bash
claude plugin marketplace add LucianTavares/beltcrew
claude plugin install beltcrew@beltcrew
```

Depois, dentro do Claude Code, em qualquer projeto (novo ou existente):

```text
/beltcrew:init
/beltcrew:start adicionar uma tela de login com e-mail e senha
```

O `/beltcrew:init` detecta sua stack, mostra uma prévia e não grava nada antes da sua aprovação. Ele nunca faz commit.

## Por que usar o Beltcrew

Agentes de código com IA são rápidos, mas sozinhos pulam as etapas que um bom time nunca pula. O Beltcrew devolve essas etapas, sem você precisar vigiar cada passo.

| Sem um harness | Com o Beltcrew |
| --- | --- |
| Você explica suas regras de novo a cada sessão | `AGENTS.md`, regras por área e perfis de stack carregam sempre |
| O agente pergunta tudo, ou não pergunta nada | Você aprova o bloco **uma vez**; ele só para no que é irreversível, externo ou muda o objetivo |
| "Pronto!" sem prova | Cenários de teste escritos antes do código, verificados pelo QA, evidência simulada sempre declarada |
| Código que ninguém revisou | Revisão do Tech Lead em toda entrega (menos no modo MVP, que avisa isso), cada apontamento citando uma regra (Clean Architecture, SOLID, acessibilidade, performance) |
| Escolhas pequenas feitas em silêncio | Decisões de baixo risco registradas com o motivo e como desfazer, listadas no PR |
| Toda chamada no modelo mais caro | Um modelo por papel (QA num pequeno), escalando só quando uma verificação fica em dúvida ou falha repetidamente |
| `git push` com testes quebrados, ou segredo no chat | Hooks que bloqueiam o push quando a validação falha e mantêm segredos fora da conversa |

Nasceu de um método de trabalho refinado em meses de desenvolvimento de apps mobile com o Claude Code. Cada regra traz o motivo de existir, muitas vezes um incidente que ela evita.

## O que você recebe

- **Uma equipe de cinco papéis** como subagents do Claude Code, cada um com um contexto pequeno e focado, e um Condutor (sua conversa principal) que escolhe o modo **completo** ou **enxuto** para cada pedido, a menos que você fixe um. O modo **MVP** existe para provar uma ideia rápido, o **refactor** para pagar débito técnico, e o **squad** para até 3 desenvolvedores ao mesmo tempo.
- **Blocos aprovados uma vez.** Você aprova o escopo, não cada passo.
- **Decisões assumidas, revisadas no final**, no fechamento do bloco e no PR.
- **Revisão de código contra regras de arquitetura e qualidade** em toda entrega, nos modos completo e enxuto.
- **Cenários de teste antes do código**, cada um com o meio de prova: automatizado, ambiente real ou suas próprias mãos.
- **Telas vistas antes de fechar:** a equipe abre o produto no navegador, percorre o fluxo e compara com o seu design.
- **Configuração fora do código também:** você aprova uma lista, e a equipe preenche os painéis no seu próprio navegador. Login, segredos, publicação e dinheiro ficam com você.
- **Garantias aplicadas, não só escritas:** permissões, validação antes do push, proteção de segredos.
- **Perfis de stack:** `mobile-expo`, `mobile-flutter`, `web-next`, `api-node`, `python`, `go` e `generic`. O núcleo nunca cita ferramenta; os perfis citam.
- **Custo sob controle:** presets **economy**, **balanced** e **quality**; veja [docs/pt-BR/custo.md](docs/pt-BR/custo.md).
- **Documentação em inglês, português e espanhol.** A equipe fala com você no idioma que você escolher.

### Funciona além do Claude Code

O `AGENTS.md` gerado é lido por Codex, Cursor, GitHub Copilot e Gemini CLI. Nessas ferramentas não há subagents, então o assistente faz cada papel por vez.

### Atualizar

```bash
claude plugin marketplace update beltcrew
claude plugin update beltcrew@beltcrew
```

Reinicie o Claude Code e rode `/beltcrew:update` em cada projeto. Ele mostra um diff do que a nova versão muda e mantém as regras próprias do projeto. O [CHANGELOG](CHANGELOG.md) lista o que cada versão muda.

## Comandos

| Comando | O que faz |
| --- | --- |
| `/beltcrew:init` | Configura o Beltcrew no projeto: perfis, `AGENTS.md`, `CLAUDE.md`, permissões, regras por área, plano e adaptadores |
| `/beltcrew:start [full\|lean\|mvp\|refactor\|squad] <pedido>` | Escolhe o modo (ou usa o seu), monta a proposta de bloco e conduz o bloco aprovado task por task. Sem pedido, continua o bloco atual |
| `/beltcrew:close-block` | Roda a validação completa, junta o relatório do QA, atualiza o plano e sugere o próximo bloco |
| `/beltcrew:refactor` | Audita um projeto existente e lista até 10 débitos técnicos, com evidência, para você escolher. Não altera código |
| `/beltcrew:connect [serviço \| check]` | Configura serviços fora do código (lojas, cobrança, nuvem, webhooks): você aprova uma lista de site, campo e valor, e a equipe preenche os painéis no seu navegador e prova que a conexão funciona |
| `/beltcrew:panel [stop]` | Abre uma página local, só de leitura, com o bloco em andamento: quem está trabalhando e em quê, tasks, revisão, provas e o que espera você. O `/beltcrew:start` já abre a página; use este comando para reabrir ou parar |
| `/beltcrew:usage` | Mostra tokens e custo aproximado por papel e por bloco, a partir dos seus logs locais |
| `/beltcrew:release` | Versão, roteiro de produção e notas de "o que muda para quem usa" |
| `/beltcrew:update` | Atualiza os arquivos do Beltcrew no projeto para a versão instalada, com diff para aprovação |

## Como um bloco flui

```text
Você ──► Product Owner ──► Arquiteto (só para decisões de design) ──► Tech Lead + QA
                                                                        │ proposta de bloco
                                                              Você aprova uma vez
                                                                        │
     Fechamento ◄── QA verifica ◄── Tech Lead revisa ◄── Desenvolvedor, task por task
                         │ cenário falhou           │ task devolvida
                         └──────────► volta para o Desenvolvedor
```

Mais detalhes em [docs/pt-BR/equipe.md](docs/pt-BR/equipe.md) e [docs/pt-BR/primeiros-passos.md](docs/pt-BR/primeiros-passos.md).

## Status

Versão 0.8. Testado primeiro em apps mobile com Expo, agora com perfis para web, APIs, Python e Go. Feedback e novos perfis são bem-vindos: veja o [CONTRIBUTING.md](CONTRIBUTING.md).

## Gostou? Deixe uma estrela ⭐

Se o Beltcrew te poupar uma rodada de revisão ou pegar um bug antes da produção, uma [estrela no GitHub](https://github.com/LucianTavares/beltcrew/stargazers) ajuda outros devs a encontrá-lo. Issues contando o que funcionou e o que não funcionou são igualmente bem-vindas.

## Contribuições e segurança

Contribuições são bem-vindas: veja o [CONTRIBUTING.md](CONTRIBUTING.md) e o [código de conduta](CODE_OF_CONDUCT.md). Issues e PRs podem ser escritos em português. Falhas de segurança são reportadas em privado, como explica o [SECURITY.md](SECURITY.md).

## Licença

[MIT](LICENSE)

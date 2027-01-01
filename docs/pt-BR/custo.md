# Custo e modelos

O Beltcrew gasta tokens de duas formas: o **modelo** em que cada papel roda e o **contexto** que cada papel carrega. A maior parte do custo está no segundo, e num lugar só: a sua conversa principal.

## Para onde vão os tokens (medido)

Dois projetos mobile reais, em novembro e dezembro de 2026 (Beltcrew 0.1 a 0.3; a maior parte do projeto B é de antes de ele adotar o Beltcrew), com os tokens dos logs locais a preços de lista:

| Projeto | Condutor (conversa principal) | Desenvolvedor | Tech Lead + QA | PO + Arquiteto |
| --- | --- | --- | --- | --- |
| A: 25 blocos, a maioria sem Tech Lead e QA | 60% | 26% | 12% | 2% |
| B: quase todo em conversa comum, sem a equipe | 96% | 2% | 2% | 0% |

- **Desligar os revisores muda o custo de lugar mais do que corta.** Nos dias em que o projeto A trabalhou só com Condutor e Desenvolvedor, o Condutor foi 92% do custo: ele assumiu os testes e o emulador.
- **Sessão longa sai cara.** Elas duraram dias e passaram de 360 mil tokens, relidos a cada passo. Só a releitura acima de 100 mil tokens foi 11% do custo no A e 27% no B.

O que a 0.4 faz a respeito:

| Antes (0.3) | Agora (0.4) |
| --- | --- |
| Blocos encadeados na mesma conversa | O fechamento termina com `/clear` e a linha para começar o próximo bloco; `/beltcrew:start` sozinho retoma; um aviso aparece acima de 150 mil tokens |
| Saída de testes, builds e emulador na conversa principal | O `run-check.sh` guarda o log em arquivo; o QA faz as provas e devolve um relatório curto |
| Plano sem limite (37 KB no projeto A), lido em quase toda revisão | Tocado duas vezes por bloco, com aviso acima de 8 KB |
| Um `tasks.md` com todas as tasks | Um arquivo por task, apontando por onde começar |
| Modo enxuto com dois verificadores | Uma verificação única |

Estas mudanças ainda não foram medidas. Compare os seus próprios blocos com `/beltcrew:usage`.

**Planejamento (0.9).** Num bloco em modo completo com quatro entregas (cerca de US$ 16,20), planejar e escrever as tasks levou 49%, e só a primeira entrega foi construída. Uma segunda rodada de revisão do plano, de cerca de US$ 3,10, foi quase toda sobre as outras três. Agora só a próxima entrega é planejada em detalhe, e o plano tem uma rodada de revisão. É um único bloco, e a economia ainda não foi medida.

## Modelo por papel

O `.beltcrew/config.json` define um modelo por papel. O `/beltcrew:init` pergunta qual preset usar; você pode editar qualquer valor depois.

| Papel | economy | balanced (padrão) | quality |
| --- | --- | --- | --- |
| product-owner | haiku | sonnet | inherit |
| architect | sonnet | inherit | inherit |
| tech-lead | sonnet | sonnet | inherit |
| developer | sonnet | sonnet | inherit |
| qa | haiku | haiku | inherit |

`tech-lead` vale para os dois arquivos do papel, planejamento e revisão. `inherit` é o modelo da sua conversa principal. O Condutor passa o modelo configurado toda vez que chama um papel.

```json
"costPreset": "balanced",
"models": { "product-owner": "sonnet", "architect": "inherit", "tech-lead": "sonnet", "developer": "sonnet", "qa": "haiku" },
"escalation": { "model": "opus", "afterFailedChecks": 2 }
```

**Por que o QA pode rodar num modelo pequeno:** a maior parte do trabalho do QA é ler um diff, rodar testes e casar resultados com cenários. Ele nunca decide sozinho quando está em dúvida: todo relatório do QA termina com `Confidence: high | medium | low`.

## Escalonamento para o modelo mais forte

O Condutor troca uma chamada para o `escalation.model` quando:

| Sinal | O que roda no modelo mais forte |
| --- | --- |
| O QA diz `Confidence: low`, ou não conseguiu rodar um cenário que deveria | O QA de novo, antes de alguém agir sobre o relatório |
| A mesma task falha numa verificação duas vezes (falha do QA ou "changes requested") | A próxima rodada do Desenvolvedor e a próxima verificação |
| Bloco de alto risco (identidade, cobrança, migração de dados, backup, permissões) | O relatório final do QA no fechamento do bloco |

Cada escalonamento fica registrado na evidência da task e no fechamento do bloco, para quem revisa o PR ver onde o caminho barato não foi aceito.

## Menos contexto, mesmas verificações (0.3)

| Antes (0.2) | Agora (0.3) |
| --- | --- |
| Todo papel era instruído a ler o `AGENTS.md`, que o Claude Code já carrega em todo subagente: as regras eram pagas duas vezes por chamada | Os papéis sabem que as regras já estão no contexto |
| Tech Lead, QA e Desenvolvedor rodavam os mesmos testes em cada task | O Desenvolvedor roda, o QA roda de forma independente, o Tech Lead revisa usando essa saída |
| Uma revisão e uma chamada de QA por task | Tasks da mesma entrega são verificadas juntas, salvo quando outra task depende dela ou ela é de alto risco |
| Logs de teste inteiros passando entre papéis | Reporters silenciosos; só o resumo e as falhas são citados |
| Documentação de biblioteca buscada de novo em cada task | Buscada uma vez por bloco; o que foi checado fica na evidência da task |
| Arquivos de memória dos papéis podiam chegar a 25 KB, carregados em toda execução | Mantidos abaixo de 40 linhas |
| Arquivos colados no pedido de delegação | Só caminhos e IDs |

## Economia estimada

Uma **estimativa, não uma medição**, feita para a 0.3. Ela conta só as chamadas da equipe, não a conversa principal, então a economia real sobre o total é menor: um bloco no modo completo com 4 tasks em 2 entregas, tudo no Claude Opus 5.5 na 0.2, preços de lista da API (US$ 4/20 por milhão de tokens de entrada/saída no Opus 5.5, US$ 2/10 no Sonnet 5.5, US$ 0,10/0,50 no Haiku 5.5). Premissas por chamada: cerca de 15 mil tokens fixos de início (prompt de sistema, ferramentas, `AGENTS.md`), Desenvolvedor 60 mil de entrada e 15 mil de saída por task, revisão do Tech Lead 15 mil de entrada, verificação do QA 20 mil de entrada, saída de testes 10 mil antes e 3 mil depois. O cache de prompt reduz todas as linhas num fator parecido, então os percentuais valem mais que os valores em dólar.

| Configuração | Chamadas por bloco | Custo estimado por bloco | Em relação à 0.2 |
| --- | --- | --- | --- |
| 0.2, tudo no Opus | 16 | cerca de US$ 5,20 | — |
| 0.3 **quality** (só as mudanças de contexto) | 12 | cerca de US$ 4,40 | cerca de 15% menos |
| 0.3 **balanced** | 12 | cerca de US$ 3,50 | cerca de 35% menos |
| 0.3 **economy** | 12 | cerca de US$ 1,70 | cerca de 65% menos |

Escalonamentos devolvem parte do custo quando acontecem; espere-os numa minoria das tasks. Numa assinatura do Claude, as mesmas proporções valem para seus limites de uso em vez de dólares.

Para conferir no seu projeto, rode `/beltcrew:usage`: ele lê as contagens de tokens dos seus logs locais e mostra o custo por papel e por bloco. Os dólares são preços de lista, não a sua fatura.

## Trade-offs

- **balanced** mantém as decisões de design (architect) no seu modelo principal e roda planejamento, revisão e implementação no Sonnet; revisões de alto risco e falhas repetidas sobem para o modelo de escalonamento. O risco fica com o QA no Haiku: ele pode deixar passar uma falha sutil. A linha de confiança, as regras de escalonamento, a própria revisão do Tech Lead e a validação completa no fechamento são as redes de segurança.
- **economy** coloca o Desenvolvedor no Sonnet. Bom para trabalho de rotina numa base bem testada; espere mais rodadas de "changes requested" em tasks difíceis, e cada falha repetida escala para o Opus. Evite em épicos de alto risco.
- **quality** é o comportamento da 0.2 só com a economia de contexto. Use num épico crítico, ou para comparar.
- Verificar por entrega significa que um problema na primeira task de uma entrega aparece um pouco depois. Tasks das quais outras dependem, e tasks de alto risco, continuam sendo verificadas sozinhas.
- No modo completo o Tech Lead não roda os testes de novo: o QA roda. No enxuto, quem roda é o Tech Lead, porque é o único verificador. Um par de olhos deixa passar mais que dois; use o completo quando isso importar.
- O modo MVP troca revisão por velocidade. Use-o para descobrir se uma ideia faz sentido, não para manter um produto de que as pessoas dependem.
- O modo Squad troca tokens por tempo: carrega mais contexto de uma vez, além de um contrato e de uma task de integração. No primeiro teste (um app novo e pequeno, uma onda de 3 tasks curtas, cerca de US$ 4,20), a onda levou 1,3 minuto em vez de uns 3, num bloco de 25: planejamento, revisão e QA ficaram com o resto. Só compensa quando cada task da onda é longa. O `/beltcrew:usage` mostra, por bloco, o tempo que a equipe trabalhou e o tempo no relógio: se forem quase iguais, a divisão não compensou.

# Custo e modelos

O Beltcrew gasta tokens de duas formas: o **modelo** em que cada papel roda e o **contexto** que cada papel carrega. A versão 0.3 reduz as duas coisas sem tirar nenhuma verificação: toda task continua revisada, todo cenário continua verificado e toda afirmação continua com evidência.

## Modelo por papel

O `.beltcrew/config.json` define um modelo por papel. O `/beltcrew:init` pergunta qual preset usar; você pode editar qualquer valor depois.

| Papel | economy | balanced (padrão) | quality |
| --- | --- | --- | --- |
| product-owner | haiku | sonnet | inherit |
| architect | sonnet | inherit | inherit |
| tech-lead | sonnet | inherit | inherit |
| developer | sonnet | inherit | inherit |
| qa | haiku | haiku | inherit |

`inherit` é o modelo da sua conversa principal. O Condutor passa o modelo configurado toda vez que chama um papel.

```json
"costPreset": "balanced",
"models": { "product-owner": "sonnet", "architect": "inherit", "tech-lead": "inherit", "developer": "inherit", "qa": "haiku" },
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

## Menos contexto, mesmas verificações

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

Uma **estimativa, não uma medição**: um bloco no modo completo com 4 tasks em 2 entregas, tudo no Claude Opus 5.5 na 0.2, preços de lista da API (US$ 4/20 por milhão de tokens de entrada/saída no Opus 5.5, US$ 2/10 no Sonnet 5.5, US$ 0,10/0,50 no Haiku 5.5). Premissas por chamada: cerca de 15 mil tokens fixos de início (prompt de sistema, ferramentas, `AGENTS.md`), Desenvolvedor 60 mil de entrada e 15 mil de saída por task, revisão do Tech Lead 15 mil de entrada, verificação do QA 20 mil de entrada, saída de testes 10 mil antes e 3 mil depois. O cache de prompt reduz todas as linhas num fator parecido, então os percentuais valem mais que os valores em dólar.

| Configuração | Chamadas por bloco | Custo estimado por bloco | Em relação à 0.2 |
| --- | --- | --- | --- |
| 0.2, tudo no Opus | 16 | cerca de US$ 5,20 | — |
| 0.3 **quality** (só as mudanças de contexto) | 12 | cerca de US$ 4,40 | cerca de 15% menos |
| 0.3 **balanced** | 12 | cerca de US$ 3,50 | cerca de 35% menos |
| 0.3 **economy** | 12 | cerca de US$ 1,70 | cerca de 65% menos |

O modo enxuto não tem Product Owner e chama o Tech Lead só para a revisão de código (cerca de 15k tokens de entrada por task ou entrega, a partir da próxima versão), então a fatia do QA é maior e o preset balanced economiza proporcionalmente mais. Escalonamentos devolvem parte do custo quando acontecem; espere-os numa minoria das tasks. Numa assinatura do Claude, as mesmas proporções valem para seus limites de uso em vez de dólares.

Para conferir no seu projeto, compare o custo ou o uso de dois blocos parecidos, antes e depois, por exemplo com `/cost` no Claude Code ou na página de uso do Console.

## Trade-offs

- **balanced** mantém planejamento e implementação no seu modelo principal. O risco fica com o QA no Haiku: ele pode deixar passar uma falha sutil. A linha de confiança, as regras de escalonamento, a própria revisão do Tech Lead e a validação completa no fechamento são as redes de segurança.
- **economy** coloca o Desenvolvedor no Sonnet. Bom para trabalho de rotina numa base bem testada; espere mais rodadas de "changes requested" em tasks difíceis, e cada falha repetida escala para o Opus. Evite em épicos de alto risco.
- **quality** é o comportamento da 0.2 só com a economia de contexto. Use num épico crítico, ou para comparar.
- Verificar por entrega significa que um problema na primeira task de uma entrega aparece um pouco depois. Tasks das quais outras dependem, e tasks de alto risco, continuam sendo verificadas sozinhas.
- O Tech Lead não roda mais os testes de novo. A independência é mantida pelo QA, que continua rodando os testes por conta própria.

# A equipe

O valor de uma equipe não é "mais IA". É que **quem escreve não é quem verifica**: o Product Owner não defende o código, o QA não defende a implementação, e o Tech Lead revisa um diff que não escreveu.

| Papel | Entra quando | Entrega |
| --- | --- | --- |
| Condutor (conversa principal) | Sempre | Escolha de modo, proposta de bloco, registro de decisões, status, fechamento. O único que fala com você |
| Product Owner | Todo pedido novo no modo completo | `story.md`: valor, critérios de aceite, fora do escopo, peso |
| Arquiteto | Só com decisão de desenho ou risco alto | ADRs com alternativas e quando reavaliar |
| Tech Lead | Depois da história; depois da aprovação; depois de cada entrega | `block.md`, as tasks, o plano, revisão de código de cada entrega (`reviews.md`); no modo enxuto, a verificação única |
| Desenvolvedor (full-cycle) | Em cada task | Código, testes, notas de release, rollback e monitoramento, evidência |
| QA | Modo completo e risco alto: antes (cenários) e depois (verificação). Qualquer modo: provas em build, emulador ou navegador | `qa-report.md`, roteiros manuais para você |

## Modos
Você pode fixar o modo no pedido (`/beltcrew:start lean ...`) ou no projeto inteiro (`defaultMode` no `.beltcrew/config.json`). Sem isso, o Condutor escolhe completo ou enxuto e registra a escolha, com o motivo, como a primeira decisão assumida. A proposta de bloco mostra o modo, e você pode trocá-lo ao aprovar.

| Modo | Para | Quem trabalha | Quem verifica |
| --- | --- | --- | --- |
| **Completo** (`full`) | Feature nova ou épico, decisão de arquitetura, risco alto, várias áreas | A equipe toda | O Tech Lead revisa o código, o QA verifica os cenários |
| **Enxuto** (`lean`) | Correção ou entrega pequena numa área | Condutor + Desenvolvedor | O Tech Lead, numa verificação única. O QA entra em risco alto |
| **MVP** (`mvp`) | Provar rápido se uma ideia faz sentido | A conversa principal, sozinha | Ninguém, exceto uma checagem de lançamento obrigatória quando há pagamento, login, dados pessoais ou uploads |

### Modo MVP
`/beltcrew:start mvp <ideia>` escreve uma página para você aprovar: o fluxo que prova a ideia, o escopo fechado, a stack travada e as regras de ouro que nunca podem quebrar. Depois constrói, com algo para você abrir a cada etapa. Testes só são obrigatórios onde um erro sai caro, e todo atalho fica registrado como `Debt:`. O Condutor nunca escolhe este modo sozinho. Quando a ideia se provar, volte para `auto` e pague primeiro as dívidas onde o produto mais vai mudar.

## Qualidade de código
Toda entrega passa por revisão de código do Tech Lead, que não a escreveu, no modo completo e no enxuto. A revisão confere o ADR de arquitetura do projeto, as regras gerais de qualidade (`AGENTS.md` seção 19: nomes, unidades pequenas, sem duplicação, simples antes de esperto, erros explícitos, sem sobras) e as regras de área: back-end (`B*`: camadas e direção das dependências, casos de uso, mapeamento na fronteira, SOLID e padrões de projeto só onde resolvem um problema nomeado) e UI (`U*`: componentização, estado, acessibilidade, performance). Cada apontamento cita o ID da regra e é bloqueante ou sugestão; um bloqueante é corrigido ou registrado como decisão assumida para você revisar. Quando o projeto tem uma ferramenta que verifica dependências entre camadas, ela roda junto com o lint.

## Tasks
Depois que você aprova um bloco, o Tech Lead o quebra em tasks. Cada task é um arquivo, que aponta por onde o trabalho começa. A task diz **o quê** entregar e **como verificar**, nunca o passo a passo: a implementação é decisão do Desenvolvedor, como no [modelo full-cycle](https://netflixtechblog.com/full-cycle-developers-at-netflix-a08c31f83249). Tasks independentes podem rodar em paralelo, cada uma no seu worktree do git. O Desenvolvedor pode devolver uma task; se isso mudar o escopo aprovado, volta para você.

## Personalizar um papel
Copie `agents/<papel>.md` do plugin para `.claude/agents/` do seu projeto e edite. O Condutor prefere a cópia do projeto.

# A equipe

O valor de uma equipe não é "mais IA". É que **quem escreve não é quem verifica**: o Product Owner não defende o código, o QA não defende a implementação, e o Tech Lead revisa um diff que não escreveu.

| Papel | Entra quando | Entrega |
| --- | --- | --- |
| Condutor (conversa principal) | Sempre | Escolha de modo, proposta de bloco, registro de decisões, status, fechamento. O único que fala com você |
| Product Owner | Todo pedido novo no modo completo | `story.md`: valor, critérios de aceite com exemplos concretos, fora do escopo, peso |
| Arquiteto | Só com decisão de desenho ou risco alto | ADRs com alternativas e quando reavaliar; contratos entre as partes; a auditoria de arquitetura |
| Tech Lead | Depois da história; depois da aprovação; depois de cada entrega | `block.md`, as tasks, o plano, revisão de código de cada entrega (`reviews.md`); no modo enxuto, a verificação única |
| Desenvolvedor (full-cycle) | Em cada task | Código, testes, notas de release, rollback e monitoramento, evidência |
| QA | Modo completo e risco alto: antes (cenários) e depois (verificação). Qualquer modo: provas em build, emulador ou navegador | `qa-report.md`, com tentativas de quebrar a entrega; roteiros manuais para você |

## Modos
Você pode fixar o modo no pedido (`/beltcrew:start lean ...`) ou no projeto inteiro (`defaultMode` no `.beltcrew/config.json`). Sem isso, o Condutor escolhe completo ou enxuto e registra a escolha, com o motivo, como a primeira decisão assumida. A proposta de bloco mostra o modo, e você pode trocá-lo ao aprovar.

| Modo | Para | Quem trabalha | Quem verifica |
| --- | --- | --- | --- |
| **Completo** (`full`) | Feature nova ou épico, decisão de arquitetura, risco alto, várias áreas | A equipe toda | O Tech Lead revisa o código, o QA verifica os cenários |
| **Enxuto** (`lean`) | Correção ou entrega pequena numa área | Condutor + Desenvolvedor | O Tech Lead, numa verificação única. O QA entra em risco alto |
| **MVP** (`mvp`) | Provar rápido se uma ideia faz sentido | A conversa principal, sozinha | Ninguém, exceto uma checagem de lançamento obrigatória quando há pagamento, login, dados pessoais ou uploads |
| **Refactor** (`refactor`) | Pagar débito técnico num produto que funciona | A equipe toda | O QA protege o comportamento atual com testes antes da primeira mudança; o Tech Lead revisa |
| **Squad** (`squad`) | Terminar antes um bloco grande com partes independentes | A equipe toda, com até 3 desenvolvedores ao mesmo tempo | Como no completo, com as partes já juntas |

### Modo MVP
`/beltcrew:start mvp <ideia>` escreve uma página para você aprovar: o fluxo que prova a ideia, o escopo fechado, a stack travada e as regras de ouro que nunca podem quebrar. Depois constrói uma etapa por vez. Desde a primeira tela, o produto fica aberto para você testar, e cada etapa é olhada e corrigida antes da próxima. Testes só são obrigatórios onde um erro sai caro, e todo atalho fica registrado como `Debt:`. O Condutor nunca escolhe este modo sozinho. Fechar o bloco não quer dizer que a ideia se provou: teste, conte como foi, e a resposta fica guardada na mesma página. Quando a ideia se provar, volte para `auto` e pague primeiro as dívidas onde o produto mais vai mudar.

### Modo Refactor
`/beltcrew:refactor` audita o projeto sem alterar nada. O Arquiteto olha arquitetura, ferramentas e dependências; o Tech Lead olha o código, começando pelos arquivos que mais mudam, porque débito em código que ninguém toca não custa nada. Você recebe até 10 débitos em `docs/architecture/tech-debt.md`, cada um com evidência do que custa, e escolhe o que pagar: `/beltcrew:start refactor T1 T3`. O que as pessoas veem não muda. Bugs encontrados no caminho são relatados, não corrigidos em silêncio.

### Modo Squad
`/beltcrew:start squad <pedido>` é o modo completo com até 3 desenvolvedores trabalhando ao mesmo tempo. Ele compra tempo, não tokens: espere o mesmo custo ou um pouco mais. O bloco anda em ondas: primeiro uma **fundação** (o contrato entre as partes, tipos, banco), depois 2 ou 3 tasks **juntas**, cada uma dona dos seus arquivos, e por fim uma **integração** que liga tudo. Cada desenvolvedor trabalha numa cópia separada do projeto (um worktree do git que inclui o que você ainda não commitou), e o resultado volta sem mexer na sua branch, nos seus commits nem no seu index. A revisão e o QA acontecem no conjunto. Se o pedido não se divide em tasks independentes, a proposta avisa e recomenda o modo completo. O Condutor pode oferecer este modo, mas nunca o escolhe sozinho.

## Qualidade de código
Toda entrega passa por revisão de código do Tech Lead, que não a escreveu, no modo completo e no enxuto. A revisão confere o ADR de arquitetura do projeto, as regras gerais de qualidade (`AGENTS.md` seção 19: nomes, unidades pequenas, sem duplicação, simples antes de esperto, erros explícitos, sem sobras) e as regras de área: back-end (`B*`: camadas e direção das dependências, casos de uso, mapeamento na fronteira, SOLID e padrões de projeto só onde resolvem um problema nomeado) e UI (`U*`: componentização, estado, acessibilidade, performance). Bugs e segurança vêm primeiro, cada um com a entrada que o provoca; depois as regras, cada apontamento com o seu ID. Um apontamento é bloqueante ou sugestão; um bloqueante é corrigido ou registrado como decisão assumida para você revisar. Quando o projeto tem uma ferramenta que verifica dependências entre camadas, ela roda junto com o lint.

## Telas vistas rodando
Testes de componente não medem o layout. Por isso, um bloco que muda uma tela só fecha depois que alguém a abriu e olhou, em dois tamanhos, ao lado do seu design quando ele existe. A equipe faz isso com o `look.mjs`, que abre o produto num navegador local sem janela (Chrome, Chromium ou Edge; Node 22 ou mais novo), percorre o fluxo tocando nos botões, salva as imagens em `.beltcrew/logs/look/` e lista botões gigantes ou cobertos, página larga demais, imagens quebradas e erros. Quando o produto não abre no navegador, ela pede que você olhe. Num app mobile, isso prova o layout e o fluxo, não o aparelho.

## Serviços fora do código
O `/beltcrew:connect` configura o que vive em painéis na web: lojas, cobrança, anúncios, nuvem, webhooks. Ele lê o projeto, olha os painéis e compara os nomes entre eles, porque um nome diferente quebra o produto sem mostrar erro. Depois você recebe uma tabela, "site, campo, valor", e aprova uma vez. A equipe preenche usando uma ferramenta de navegador como o [Claude in Chrome](https://code.claude.com/docs/en/chrome), com as contas em que você já entrou, e confere a tela antes e depois de cada salvamento. Sem ferramenta de navegador, você recebe um passo a passo.

Login, códigos, senhas, chaves secretas e dados de cartão ficam com você. Ativar uma venda, publicar, gastar dinheiro, apagar e dar acesso sempre pedem outra aprovação. O estado fica em `docs/ops-status.md`, sem segredos nem IDs de conta, para você parar e continuar depois; `/beltcrew:connect check` só verifica. A primeira receita cobre assinaturas do Google Play com RevenueCat; para outros serviços, a equipe lê a documentação oficial.

## Tasks
Depois que você aprova um bloco, o Tech Lead o quebra em tasks. Cada task é um arquivo, que aponta por onde o trabalho começa. Ela abre com o valor em linguagem simples, o que as pessoas ganham quando ficar pronta, e é isso que o `/beltcrew:panel` mostra primeiro. A task diz **o quê** entregar e **como verificar**, nunca o passo a passo: a implementação é decisão do Desenvolvedor, como no [modelo full-cycle](https://netflixtechblog.com/full-cycle-developers-at-netflix-a08c31f83249). As tasks rodam uma de cada vez, exceto no modo Squad. O Desenvolvedor pode devolver uma task, e deve fazer isso depois de duas tentativas sem avanço; se isso mudar o escopo aprovado, volta para você.

Num bloco com várias entregas, só a próxima é planejada em detalhe. As outras ficam em um esboço curto, com as permissões e dependências que devem precisar, e ganham cenários e tasks quando chega a vez delas. Você aprova o bloco uma vez; só há nova pergunta se uma entrega seguinte precisar de algo de alto risco que a aprovação não citou.

## Personalizar um papel
O Tech Lead tem dois arquivos: `tech-lead.md` planeja, `tech-lead-review.md` revisa. Copie `agents/<papel>.md` do plugin para `.claude/agents/` do seu projeto e edite. O Condutor prefere a cópia do projeto.

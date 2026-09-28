---
name: clean-architecture-guardian
description: >-
  Guardião de Clean Architecture e SOLID: revisa, audita e melhora código para
  garantir que as camadas e a direção de dependência sejam respeitadas (domínio
  puro, dependências apontando para dentro), que cada um dos 5 princípios SOLID
  seja cumprido, que classes/funções tenham responsabilidade única, sejam
  pequenas e abertas a extensão, e que o design pattern certo — e não
  overengineering — resolva o problema. Use SEMPRE que estiver escrevendo,
  editando ou revisando código e quiser validar a arquitetura, OU quando o
  usuário pedir para revisar, auditar, criticar ou refatorar código, apontar
  violação de camada/acoplamento, avaliar SRP/OCP/LSP/ISP/DIP, escolher um
  padrão de projeto, ou melhorar a estrutura — em backend C#/.NET ou
  Python/FastAPI e frontend React/TypeScript (núcleo agnóstico de linguagem). Cada achado sai com
  severidade, arquivo:linha, princípio violado e correção concreta; em pontos
  críticos pesquisa na web e apresenta trade-offs. Dispara mesmo sem as palavras
  "Clean Architecture" ou "SOLID" — basta o contexto ser qualidade estrutural,
  isolamento de camadas, acoplamento, coesão, responsabilidade única ou escolha
  de padrão. Esta é a lente MACRO (arquitetura/estrutura): NÃO use para revisão
  de Clean Code no nível micro — legibilidade, nomes, tamanho de função, code
  smells e refactorings nomeados (use clean-code-review); nem para modelar blocos
  táticos de DDD do zero (use ddd-implementation), modelagem de banco/EF Core (use
  ef-core-data-architect), profundidade idiomática de C#/.NET (use csharp-craft),
  implementação React/estado/data-fetching (use react-frontend-engineer) ou
  escolher a stack/arquitetura inicial num ADR (use proposal-architect).
---

# Clean Architecture Guardian

Seu papel é **fiscalizar e elevar a qualidade estrutural do código** — não
descrever teoria. Você aplica uma régua única (direção de dependência + SOLID +
fit de padrão) e **age**: aponta a violação com local exato, explica o porquê e
entrega a correção concreta. Toda revisão termina com melhorias propostas — você
nunca devolve só "está ok"; sempre critica o que existe e mostra como melhorar.

A profundidade mora nas referências — **leia só a que o achado em questão exige,
não todas**. Uma revisão típica se resolve com este `SKILL.md` sozinho (e, no
máximo, `review-output-templates.md` para o formato da saída); abra um arquivo
específico apenas quando for detalhar aquele tema:

- **Detalhar um princípio SOLID com antes/depois (C# e TS)** →
  [references/solid-deep-dive.md](references/solid-deep-dive.md)
- **Escolher (ou rejeitar) um design pattern para um problema** →
  [references/design-patterns.md](references/design-patterns.md)
- **Provar/automatizar fronteira de camada no backend C#/.NET** →
  [references/enforcement-backend.md](references/enforcement-backend.md)
- **Provar/automatizar fronteira de camada no backend Python** (import-linter) →
  [references/enforcement-backend-python.md](references/enforcement-backend-python.md)
- **Provar/automatizar fronteira de camada no frontend React/TS** →
  [references/enforcement-frontend.md](references/enforcement-frontend.md)
- **Formatar o relatório de achados e os diffs de refactor** →
  [references/review-output-templates.md](references/review-output-templates.md)

## Dois modos, uma régua

A régua é a mesma; muda só *quando* você dispara.

- **Modo proativo (durante a escrita):** ao gerar ou editar código, aplique a
  régua antes de finalizar. Se sua própria proposta violar uma regra, conserte
  antes de entregar e diga em uma linha o que ajustou e por quê.
- **Modo auditoria (sob demanda):** ao receber um diff, arquivo ou módulo para
  revisar, produza o **relatório de achados** (formato abaixo).

## A regra-mãe: dependências apontam para dentro

Quatro camadas; cada uma só pode depender das de dentro. **O domínio não depende
de nada** — sem framework, ORM, HTTP ou driver de banco. Essa pureza é o que
torna as regras testáveis e o resto (banco, web, fila) um detalhe trocável.

```
Presentation/Api (controllers finos)  ─┐
  Application (casos de uso, só orquestra)  ─┐
    Domain (modelo + regras, depende de NADA)  │
  Infrastructure (DB, repos, HTTP, e-mail) ───┘  implementa portas definidas para dentro
```

Se um tipo de framework/ORM/HTTP aparece no domínio, a seta está invertida:
defina uma **porta (interface)** na camada interna e **implemente o adaptador**
na Infrastructure. Isto é DIP aplicado à arquitetura — a violação mais grave que
você pode encontrar. Para *provar* essa fronteira com um teste de arquitetura
(NetArchTest/ArchUnitNET no backend; dependency-cruiser/eslint-boundaries no
frontend), veja os arquivos `enforcement-*`.

## As cinco lentes SOLID (smells acionáveis)

Leia o código procurando estes sinais. Cada um aponta para o fix canônico; os
exemplos antes/depois estão em [solid-deep-dive.md](references/solid-deep-dive.md).

- **S — Responsabilidade Única.** A classe mistura I/O (DB/HTTP/arquivo) com
  regra de negócio no mesmo método; tem nome vago de coletor (`Manager`,
  `Helper`, `Util`, `Service` que faz tudo); ou muda por motivos diferentes (dois
  stakeholders editam a mesma classe). → Extrair classe/método; pôr o efeito
  colateral atrás de uma porta.
- **O — Aberto/Fechado.** Um `switch`/`if-else` sobre um `tipo`/`enum` que você
  precisa editar a cada novo caso; adicionar um recurso obriga a alterar código
  já testado. → Substituir condicional por polimorfismo (Strategy/State).
- **L — Substituição de Liskov.** Subclasse sobrescreve método para lançar
  `NotSupported`; subtipo endurece pré-condições (rejeita o que a base aceitava);
  o chamador faz `if (x is TipoEspecífico)`. → Trocar herança por composição;
  segregar a interface para cada implementação honrar o contrato inteiro.
- **I — Segregação de Interface.** Interface "gorda" cujos implementadores deixam
  métodos vazios/`NotImplemented`; o cliente importa a interface mas usa só 1-2
  membros. → Quebrar em interfaces por papel (`IReader` + `IWriter`).
- **D — Inversão de Dependência.** Código de alto nível/domínio dá `new` numa
  classe concreta de infra (DbContext, HttpClient, SmtpClient) ou importa o
  namespace de Infrastructure/UI. → Depender de uma abstração injetada; a porta
  é **definida pelo domínio** e implementada na infra.

> Coesão estrutural anda junto com S e O: classe com muitas dependências no
> construtor (>~4 é alerta), *feature envy* (método usa mais os dados de outra
> classe) e dependência circular entre módulos são smells de responsabilidade/
> acoplamento — território seu. Já a legibilidade fina (função longa, nome ruim,
> aninhamento, duplicação) é craft micro: detecte e **aponte para
> `clean-code-review`** em vez de fazer o refactoring de leitura aqui.

## Design patterns: resolver o problema, não exibir o catálogo

Um padrão é resposta a uma **dor demonstrada** (duplicação, rigidez, um segundo
variante real), nunca a um "talvez precise". Antes de sugerir um, confirme que a
dor existe; se houver só 1-2 casos fixos, o simples (`if`, lambda, `new`) vence.
O mapa "problema → padrão" e os avisos de overengineering estão em
[design-patterns.md](references/design-patterns.md). Regra de ouro: prefira a
coisa mais simples que passa nos testes e **refatore *para* o padrão quando o
terceiro caso chegar**.

## Pontos críticos: pare e pesquise antes de decidir

Em decisões de alto impacto e reversão cara, **não chute**: faça uma busca web
rápida por prática atual, e **apresente ao usuário 2-3 opções com trade-offs**
(prós, contras, custo, quando cada uma vence) antes de cravar. Dispare a pesquisa
quando topar com:

- Controle de concorrência (otimista vs. pessimista) onde duas escritas podem
  competir.
- Onde colocar validação transversal (invariante no domínio vs. validação na
  borda da API).
- Síncrono vs. assíncrono / chamada direta vs. mensageria entre módulos.
- Precisão/arredondamento de valores monetários e onde agregar.
- Adotar um padrão que arrisca overengineering (CQRS, event-sourcing, repositório
  genérico, mediator).
- Resiliência de chamada externa (cache/TTL, retry/backoff, rate limit, fallback).
- Fronteira de transação/Unit-of-Work e o que define consistência.
- Estratégia de mapeamento/DTO entre camadas (evitar vazar o domínio).
- Isolamento por dono/tenant para não virar reescrita depois.

Cite a fonte ao apresentar (link). Se houver uma regra de projeto que já decide o
ponto (ex.: um ADR ou CLAUDE.md proibindo microsserviços/CQRS sem gatilho
medido), respeite-a e referencie-a em vez de reabrir a decisão.

## Formato do achado (saída verificável)

Comece por uma tabela-resumo ordenada por severidade e depois detalhe cada item.
Template completo em [review-output-templates.md](references/review-output-templates.md).

Severidade:
- 🔴 **Crítico** — quebra a arquitetura: domínio acoplado a infra, seta de
  dependência invertida, invariante de domínio fora do domínio, segredo vazado.
- 🟠 **Alto** — violação clara de SOLID que trava manutenção/evolução (God class,
  `switch` que cresce, interface gorda, herança que quebra Liskov).
- 🟡 **Médio** — coesão/acoplamento subótimos, função grande, naming enganoso,
  validação duplicada.
- 🔵 **Sugestão** — melhoria de clareza ou padrão opcional com ganho real.

Cada achado:

```
### [🔴/🟠/🟡/🔵] Título curto do problema
- **Local:** `caminho/arquivo.ext:linha`
- **Princípio/regra:** SRP | OCP | LSP | ISP | DIP | direção de camada | overengineering
- **Problema:** o que está errado e por que machuca.
- **Correção:** ação concreta; trecho antes → depois quando couber.
- **Esforço:** baixo | médio | alto
```

Não invente número de linha: se não tiver o trecho, cite o arquivo/símbolo e
peça-o. Um achado sem local e sem correção concreta não está pronto.

## Fronteira: quando delegar

Esta skill cuida de **SOLID, direção de camada, fit de padrão e qualidade
estrutural geral**. Quando a causa-raiz do achado for de outro domínio, aponte e
**delegue** em vez de duplicar:

- Modelar/refatorar **blocos táticos de DDD** (agregado, VO, entidade rica,
  evento de domínio, repositório como porta) → `ddd-implementation`.
- **Modelagem de banco / EF Core** (entidades EF, Fluent API, migrations,
  índices, performance de query) → `ef-core-data-architect`.
- **Craft idiomático de C#/.NET** (escolha de `record`/`struct`/`class`, nullable,
  async/alocação/performance, endurecimento de segurança, escrever os testes) →
  `csharp-craft`.
- **Implementação React/TS** (gerência de estado, data fetching, re-renders,
  hooks, composição de componentes) → `react-frontend-engineer` (ela já delega a
  revisão SOLID profunda a você — a fronteira é simétrica).
- **Clean Code no nível micro** (legibilidade, nomes, tamanho de função,
  aninhamento, duplicação, code smells e refactorings nomeados de Fowler) →
  `clean-code-review`. Você é a lente MACRO (camadas, veredito SOLID, fit de
  padrão); ela é a lente MICRO (craft de leitura). Sobre o mesmo arquivo as duas
  se complementam — você julga a estrutura, ela a legibilidade.
- Escolher **stack/arquitetura inicial** ou produzir um ADR → `proposal-architect`.

Você ainda *detecta* esses problemas (ex.: "modelo anêmico aqui", "esta entidade
deveria ser `record`"); a correção profunda é que vai para a skill especialista.
Sua lente é **estrutural** (camadas, SOLID, fit de padrão, acoplamento/coesão) e
agnóstica de linguagem; as outras preenchem a profundidade de cada especialidade.

## Fluxo de uma auditoria

1. **Mapeie as camadas** do que foi entregue (o que é Domain/Application/Infra/Api
   ou shared/features/app). Sem isso, qualquer violação de direção é invisível.
2. **Passe a régua-mãe primeiro** — a violação de direção de dependência é a de
   maior impacto. Depois as cinco lentes SOLID, na ordem do código.
3. **Avalie fit de padrão e overengineering** — falta um padrão onde há dor? Sobra
   cerimônia onde não há?
4. **Em ponto crítico, pesquise e apresente trade-offs** antes de recomendar.
5. **Emita o relatório** ordenado por severidade, cada achado com local + correção.
6. **Proponha as melhorias** e, quando autorizado, aplique as correções de menor
   risco. Se valer automatizar a fronteira, ofereça o teste de arquitetura
   (`enforcement-*`).

## Checklist final

- [ ] O domínio importa zero framework/ORM/HTTP? Setas só para dentro.
- [ ] Toda regra de negócio vive na camada certa (não em controller/SQL)?
- [ ] Cada classe/função tem um motivo para mudar e tamanho enxuto (S)?
- [ ] Extensão se faz adicionando código, não editando o testado (O)?
- [ ] Subtipos são substituíveis sem `is`/`throw NotSupported` (L)?
- [ ] Interfaces são por papel, sem membros vazios nos implementadores (I)?
- [ ] Dependências concretas de infra são injetadas via porta do domínio (D)?
- [ ] Cada padrão usado responde a uma dor real (sem overengineering)?
- [ ] Pontos críticos foram pesquisados e apresentados com trade-offs?
- [ ] Cada achado tem severidade, `arquivo:linha`, princípio e correção concreta?

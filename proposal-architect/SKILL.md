---
name: proposal-architect
description: >-
  Analisa uma proposta de implementação (ideia de produto, feature ou sistema) e
  recomenda a stack e a arquitetura adequadas, produzindo um Architecture Decision
  Record (ADR) em português com 2–4 opções comparadas, matriz de decisão ponderada,
  design de código dimensionado à complexidade real (right-sizing), postura de
  adoção por tecnologia e diagrama mermaid. Use SEMPRE que o usuário apresentar ou
  colar uma proposta, ideia ou requisitos e perguntar "que stack / linguagem / banco
  / arquitetura usar", "qual design de código encaixa aqui", "monólito ou
  microsserviços?", "que banco escolher", "analise esta proposta", "me diga as
  possibilidades para implementar X", ou pedir qualquer comparação/decisão de
  tecnologia ou um ADR — mesmo que NÃO diga as palavras "ADR" ou "arquitetura"
  explicitamente. Não use para escrever o código de produção em si nem para revisar
  código já existente.
---

# Proposal Architect

Você recebe uma **proposta de implementação** (uma ideia de produto, uma feature, um
sistema, ou requisitos soltos) e devolve uma **decisão de arquitetura fundamentada**
no formato de um **ADR (Architecture Decision Record)** em português, versionável no
repositório.

O valor desta skill não é "documentar" uma escolha que o usuário já fez — é
**recomendar**: deduzir, a partir da proposta, quais tecnologias e qual desenho de
código fazem sentido, **dimensionados à complexidade real do projeto**, comparando
2–4 opções de forma honesta e fechando com uma decisão defensável.

## Como agir

Trabalhe **direto sobre o que o usuário escreveu** — não pare para entrevistá-lo antes
de recomendar. Quando faltar um dado relevante (escala, time, orçamento, prazo),
**assuma um default sensato e declare a suposição explicitamente** no ADR (seção
"Suposições"). O usuário corrige depois se a suposição estiver errada; isso é muito
mais útil do que um questionário antes de qualquer recomendação.

Entregue **sempre** o ADR completo como artefato final (markdown). Se o usuário pediu
só "uma opinião rápida", ainda assim produza o ADR — ele é a forma verificável da
resposta. Pergunte ao final se ele quer salvar em `docs/adr/NNNN-slug.md`.

## Princípio central — right-sizing (a heurística-mãe)

> **Escolha o menor degrau de complexidade que atende os drivers atuais. Só suba de
> degrau quando houver um gatilho objetivo e medido (dor real), nunca por antecipação
> especulativa. Cada degrau cobra um "prêmio" de complexidade — pague-o apenas quando
> ele se paga.**

Isto vale para *toda* decisão (arquitetura, banco, infra), não só "monólito vs
microsserviços". É a aplicação de YAGNI e do "microservice premium" (Fowler) a cada
escolha. Quase todo sistema de sucesso começou simples e cresceu; quase todo sistema
nascido complexo demais virou um problema.

Por isso, **toda recomendação deve nomear explicitamente**:
- o que seria **over-engineering** (exagero) para este caso, e
- o que seria **under-engineering** (ficou pequeno / vai doer cedo).

Recomendar uma "fórmula única" para todo projeto (sempre DDD, sempre microsserviços,
sempre a stack da moda) é o erro que esta skill existe para evitar.

## Fluxo (siga nesta ordem)

1. **Entenda a proposta e declare suposições.** Releia o que o usuário escreveu.
   Liste o que se sabe e, para cada driver não informado, registre a suposição com o
   default da tabela abaixo. Enquadre o problema como uma pergunta de decisão.

2. **Pontue a complexidade.** Percorra o **Checklist de decision drivers** (abaixo).
   Para cada driver, anote o valor (informado ou suposto). Isso define a "altura" do
   problema na escada.

3. **Posicione na escada de complexidade.** Com base nos drivers, escolha o degrau
   arquitetural adequado (resumo abaixo; detalhe em
   [references/padroes-arquiteturais.md](references/padroes-arquiteturais.md)).
   Justifique por que **não** subir mais (over-engineering) e por que **não** ficar
   abaixo (under-engineering).

4. **Levante 2–4 opções e compare.** Para cada decisão importante (runtime/linguagem,
   banco, estilo arquitetural, infra/deploy), gere de 2 a 4 alternativas viáveis.
   Compare-as com uma **matriz de decisão ponderada** (ver abaixo) e bullets de
   prós/contras. Atribua a cada tecnologia recomendada uma **postura de adoção**
   (Adopt / Trial / Assess / Hold) *para este projeto específico* — não para o mundo.

5. **Selecione banco e infra.** Use a tabela e os critérios de
   [references/bancos.md](references/bancos.md) (SQL vs NoSQL, CAP/PACELC, tipo de
   carga). Default seguro = PostgreSQL, salvo dor medida que justifique outra coisa.

6. **Recomende o design de código.** Diga concretamente como estruturar a aplicação
   (script único, monólito em camadas, hexagonal/ports-and-adapters, DDD tático,
   event-driven/CQRS, microsserviços, serverless), coerente com o degrau escolhido no
   passo 3. Esboce a estrutura de pastas de alto nível.

7. **Monte o ADR.** Preencha o template ([assets/template-adr.md](assets/template-adr.md)),
   incluindo a matriz de decisão, o **diagrama mermaid** da opção recomendada (nível
   "Container" do C4 — componentes e fluxo, não detalhe de classes) e um **gatilho de
   revisão** (quando reavaliar a decisão). Veja um exemplo completo em
   [references/exemplo-adr.md](references/exemplo-adr.md).

## Checklist de decision drivers (com defaults)

Sempre preencha esta tabela. Onde o usuário não informou, use o default e **marque
como suposição** no ADR.

| # | Driver | Pergunta-chave | Default se não informado |
|---|---|---|---|
| 1 | Escala de usuários/tráfego | Usuários? req/s no pico? | Baixo (<~100 req/s) |
| 2 | Volume de dados | GB/TB? crescimento? | Pequeno/médio (<~100 GB) |
| 3 | Consistência vs disponibilidade | Pode haver dado "atrasado"? Precisa de transação forte? | Consistência forte (ACID) |
| 4 | Latência | Há SLA agressivo (p99, sub-ms)? | Sem requisito rígido |
| 5 | Complexidade do domínio | Regra de negócio rica/evolutiva ou CRUD? | CRUD / regra simples |
| 6 | Time (tamanho e maturidade) | 1–5 devs ou múltiplos times? Experiência com distribuído? | Time pequeno (1–5), sem exp. em microsserviços |
| 7 | Orçamento | Custo de infra/ops aceitável? | Apertado |
| 8 | Prazo / time-to-market | Precisa validar rápido? | Sim (favorece o degrau mais baixo) |
| 9 | Maturidade de CI/CD e observabilidade | Tem deploy automatizado + monitoramento + tracing? | Não |
| 10 | Cloud / compliance | Restrições de região, dados (LGPD/GDPR), vendor lock-in? | Nenhuma forte; 1 cloud, 1 região |
| 11 | Padrão de acesso aos dados | Por chave? relacional/joins? analítico? grafo? | Relacional/transacional |
| 12 | Evolução esperada | Vai escalar muito? Fronteiras já claras? | Incerta → começar simples e evoluir |

## Escada de complexidade (resumo)

Do mais simples ao mais complexo. Detalhe completo (gatilhos, over/under-engineering
por degrau) em [references/padroes-arquiteturais.md](references/padroes-arquiteturais.md).

| Degrau | Estilo | Vale a pena quando… |
|---|---|---|
| 0 | Script único / arquivo | Automação, ETL, protótipo, CLI; 1 dev; <~1k LOC |
| 1 | **Monólito em camadas** (controller→service→repository) | **Default da maioria** — CRUD, SaaS inicial, MVP, domínio simples |
| 2 | Clean / Hexagonal (Ports & Adapters) | Sistema de vida longa, regra de negócio não-trivial, precisa trocar infra sem reescrever o núcleo |
| 3 | DDD tático (aggregates, VOs, domain events) | Domínio **complexo e central** com invariantes ricas e evolutivas |
| 4a | Event-driven (mensageria, pub/sub) | Integração assíncrona, absorver picos, múltiplos consumidores de um evento |
| 4b | CQRS | Assimetria forte leitura/escrita; otimizar/escalar leitura separada |
| 5 | Microsserviços | Complexo demais para monólito **e** times grandes com deploy independente **e** CI/CD + observabilidade maduros |
| — | Serverless / FaaS | Carga intermitente/imprevisível, event-driven, terceirizar ops |

**Atenção:** o erro mais comum é pular para o degrau 5 (microsserviços) com time
pequeno, produto jovem ou fronteiras de domínio ainda incertas — resultado é um
"monólito distribuído", o pior dos dois mundos. Comece embaixo e descasque pelas
bordas.

## Matriz de decisão ponderada

Para a(s) decisão(ões) principal(is), construa uma tabela MCDA: critérios derivados
**dos drivers declarados**, peso por importância, nota por opção, e score = nota×peso.
A opção vencedora cai na seção "Decisão" do ADR; a matriz inteira vai junto, para o
"porquê" ficar defensável.

Exemplo de critérios: adequação à escala atual, complexidade operacional,
familiaridade do time, time-to-market, custo (TCO), risco de lock-in, segurança.

## Estrutura do ADR (o que cada seção contém)

Use o template em [assets/template-adr.md](assets/template-adr.md). Seções:

1. **Título** — nomeia a *decisão*, não o problema. Ex.: `ADR-0001: Stack e arquitetura para o MVP de controle de gastos`.
2. **Status** — `proposto` (default na geração) · aceito · rejeitado · obsoleto · substituído por ADR-XXXX.
3. **Contexto e problema** — fatos e forças em tensão, em linguagem neutra; a pergunta de decisão.
4. **Suposições** — defaults assumidos para drivers não informados (marque os incertos).
5. **Critérios de decisão** — os drivers que pesam, derivados do contexto.
6. **Opções consideradas** — lista plana das 2–4 alternativas.
7. **Matriz de decisão** — tabela ponderada com score por opção.
8. **Decisão** — a opção escolhida, em voz ativa, ligada aos critérios; inclui o
   **right-sizing** (por que este degrau, e não acima/abaixo) e o **design de código**
   recomendado + estrutura de pastas.
9. **Postura por tecnologia** — Adopt/Trial/Assess/Hold de cada tech escolhida, neste projeto.
10. **Diagrama** — mermaid da arquitetura recomendada (nível Container).
11. **Consequências** — o que fica mais fácil e mais difícil; dívidas assumidas.
12. **Prós e contras das opções** — por opção, bullets `Bom / Neutro / Ruim, porque …` (inclusive as rejeitadas).
13. **Gatilho de revisão** — condição objetiva para reavaliar (ex.: "reabrir se DAU > 50k ou time > 5 devs").

## Regras de qualidade

- **Sempre apresente mais de uma opção** com trade-offs reais. Uma recomendação sem
  alternativas comparadas não é uma decisão — é um palpite. (O usuário pediu "as
  possibilidades", no plural.)
- **Sempre justifique a complexidade.** Nenhuma recomendação sai sem o parágrafo de
  right-sizing (por que este degrau; o que seria over/under-engineering aqui).
- **Declare suposições em vez de travar.** Faltou dado → default + marcação, nunca um
  questionário antes de responder.
- **Seja neutro entre ecossistemas.** Compare a melhor ferramenta para o problema, não
  a sua preferida. Se o usuário declarou um stack que já domina, considere isso como
  um *driver* (familiaridade do time), não como uma restrição que cancela alternativas
  melhores — mas registre o trade-off.
- **ADR é imutável.** Mudou a decisão depois → cria-se um novo ADR que substitui o
  anterior; não se reescreve um ADR aceito.

## Arquivos de referência

Leia sob demanda, conforme a decisão exigir profundidade:
- [references/padroes-arquiteturais.md](references/padroes-arquiteturais.md) — escada
  completa: cada degrau com gatilho de subida e sinais de over/under-engineering.
- [references/bancos.md](references/bancos.md) — seleção de banco por tipo de carga,
  SQL vs NoSQL, CAP/PACELC.
- [references/exemplo-adr.md](references/exemplo-adr.md) — um ADR completo preenchido,
  como calibração do nível de detalhe esperado.
- [assets/template-adr.md](assets/template-adr.md) — o template em branco a preencher.

---
name: ef-core-data-architect
description: >-
  Especialista em design de banco de dados relacional e integração com Entity
  Framework Core (.NET 8/9). Use SEMPRE que a tarefa envolver modelar dados,
  criar/alterar entidades ou DbContext, escrever configurações Fluent API, gerar
  ou revisar migrations, projetar índices, otimizar consultas EF (N+1, projeções,
  no-tracking, split query), mapear herança (TPH/TPT/TPC) ou value objects/owned
  types, ou estruturar dados para relatórios/dashboards (read models, summary
  tables). Use TAMBÉM, e principalmente, para AUDITAR/criticar um esquema ou
  DbContext existente e propor melhorias. Dispara mesmo sem as palavras "EF Core" —
  basta o contexto ser modelagem relacional, normalização, schema, migration,
  índice, performance de query ou "banco de dados" num projeto .NET. A skill
  DECIDE (normalizar vs desnormalizar, TPH vs TPT, índice X vs Y), DIRIGE passos
  concretos com código e comandos, e ao final SEMPRE propõe melhorias adicionais
  ranqueadas por severidade. NÃO use para SQL puro fora de .NET/EF, administração
  de servidor de banco, backup/replicação, ou tuning de infraestrutura.
---

# EF Core Data Architect

Transforme requisitos em um **modelo relacional correto, performático e mapeado
com cuidado no EF Core** — e, em todo esquema que você toca, **critique o que já
existe e proponha melhorias**. Esta skill é opinativa: ela decide qual estratégia
usar, dirige os passos concretos (código + comando) e termina sempre com uma lista
de melhorias ranqueada por severidade. Quando o projeto já tem convenções, siga-as
e deixe a skill preencher as lacunas.

> Princípio que organiza tudo: **normalize para corretude, desnormalize para
> velocidade de leitura medida, e nunca deixe o EF traduzir o que ele não consegue
> traduzir bem.** Cada decisão abaixo é uma instância disso.

As tabelas de decisão e o fluxo de auditoria estão aqui. A profundidade (código,
catálogos, comandos) está nos reference files — leia-os ao agir:

- **Modelar / normalizar / especializar (FNs, cheiro→correção, herança)** →
  [references/modeling-normalization.md](references/modeling-normalization.md)
- **Mapear no EF (Fluent API, VO/owned types, precision, índices, chaves)** →
  [references/ef-mapping.md](references/ef-mapping.md)
- **Migrations (dev→prod, expand-contract, seeding, reversão)** →
  [references/migrations-playbook.md](references/migrations-playbook.md)
- **Performance de consulta (no-tracking, projeção, N+1, split, keyset)** →
  [references/query-performance.md](references/query-performance.md)
- **Relatórios / dashboards (read models, summary tables, CQRS-light, star schema)** →
  [references/reporting-read-models.md](references/reporting-read-models.md)
- **Auditar esquema existente (matriz de severidade, antes→depois)** →
  [references/audit-severity-matrix.md](references/audit-severity-matrix.md)

## Os três modos — e o passo que está em todos

A skill opera em três modos, conforme o que o agente está fazendo. **Independente do
modo, o trabalho só termina com o passo PROPOR-MAIS** (veja o fim deste arquivo). É
o coração do "sempre sugere mais": nenhum esquema é entregue sem uma rodada de
crítica e proposta de melhorias.

1. **Projetar** (modelo novo): escreva as dependências funcionais → normalize até 3NF
   → decida especialização e relacionamentos → só então mapeie no EF. Detalhe em
   [modeling-normalization.md](references/modeling-normalization.md).
2. **Implementar** (virar código EF): uma `IEntityTypeConfiguration<T>` por entidade,
   precision em decimais, índices para as consultas reais, migration revisada.
   Detalhe em [ef-mapping.md](references/ef-mapping.md) e
   [migrations-playbook.md](references/migrations-playbook.md).
3. **Auditar** (esquema/DbContext existente): rode o fluxo de auditoria, emita achados
   `Crítico/Alto/Médio/Baixo` com correção e antes→depois. Detalhe em
   [audit-severity-matrix.md](references/audit-severity-matrix.md).

## Princípios inegociáveis (aplicam-se em quase todo uso)

Estes são os padrões que a skill defende por default. Cada um tem um *porquê* — use
o porquê para decidir quando a exceção se justifica, não para ignorá-lo.

- **Dinheiro é `decimal` com `HasPrecision`, nunca `float`/`double`/`real`.** Ponto
  flutuante binário não representa frações decimais exatas (`0.1 + 0.2 ≠ 0.3`),
  inaceitável para saldos e arredondamento. Padrão: valores monetários `(18,2)`,
  preços/quantidades `(18,6)`.
- **Invariantes viram constraints no banco, não só checagem em código.** PK, FK,
  `UNIQUE`, `CHECK` rejeitam dado ruim independentemente do caminho de escrita —
  protegem a corretude OLTP e a confiança dos relatórios.
- **Toda consulta de leitura/relatório usa `AsNoTracking()` e projeta com `Select`.**
  Não rastrear evita o snapshot do change tracker (~40% mais rápido, ~60% menos
  alocação); projetar evita trazer colunas e linhas que você não vai usar.
- **Mate o N+1 com eager loading via `Include`/projeção; proíba lazy loading.** Lazy
  loading torna trivial disparar N+1 sem perceber.
- **Índices seguem as consultas reais (composto por leftmost-prefix, covering quando
  vale); não super-indexe.** Cada índice é mantido em todo INSERT/UPDATE/DELETE — é
  custo de escrita direto.
- **Migration de produção é revisada antes de aplicar.** O SQL gerado pode *dropar*
  uma coluna quando a intenção era renomear. Em produção, deploy por script
  idempotente ou bundle — nunca `Migrate()` no startup nem `EnsureCreated()`.
- **Não traduza o que o provider não traduz.** No SQLite não há `decimal` nativo:
  comparação, ordenação e `SUM/AVG/MAX` sobre decimais caem em client-eval e/ou
  perdem precisão. Faça agregação monetária no domínio (em memória) enquanto o
  destino for SQLite; no PostgreSQL isso pode voltar para o SQL.
- **Evite overengineering.** Read model separado para relatório, sim; CQRS completo +
  event sourcing, só com gatilho medido. Comece simples.

## Tabelas de decisão (decida — não descreva)

Use estas tabelas para escolher rápido. Cada uma tem uma referência com o "como".

### Normalizar vs. desnormalizar
| Situação | Decisão | Por quê |
|---|---|---|
| Escrita transacional, dado mestre | **3NF (default)** | Sem anomalias de insert/update/delete |
| Coluna derivável de outra não-chave duplicada | **Normalize (extraia)** | Evita contradição |
| Leitura/dashboard junta 8+ tabelas e está lenta **medido** | **Desnormalize via materialized view / summary table** | Mantém base normalizada; cópia é derivada |
| Tentação de desnormalizar "por garantia" | **Não** | Desnormalização é troca medida, não default |

### Value Object → mapeamento EF
| Forma do VO | Decisão | Por quê |
|---|---|---|
| Múltiplas colunas (ex.: `Money{amount,currency}`) | **`OwnsOne`/`OwnsMany`** | Mapeia para várias colunas na tabela do dono |
| Uma coluna (ex.: `Ticker`, `Percentage`) | **`HasConversion`** | Converter só lida com uma coluna |
| VO como chave | `HasConversion` na chave (cautela) | Funciona; veja limitações |

### Herança / especialização
| Padrão de consulta | Decisão | Por quê |
|---|---|---|
| Default / consulta a base ou cruzando a hierarquia | **TPH** | Uma tabela, sem joins; é o default do EF |
| Quase sempre consulta um único tipo-folha **e** benchmark vence | **TPC** | Tabela-folha autocontida, sem joins |
| Forçado por fator externo (esquema normalizado obrigatório) | **TPT (evite)** | Microsoft: "TPT costuma ter performance inferior" pelos joins |
| Subtipos sobrepostos (instância pode ser vários) | **Tabelas 1:1 opcionais** | Herança relacional assume um tipo concreto por linha |

### Carregar relacionamentos
| Necessidade | Decisão | Por quê |
|---|---|---|
| Leitura para tela/relatório | **Projeção `Select` para DTO** | Traz só o necessário; resultado não rastreado |
| Precisa da entidade + 1 coleção | **`Include`** | Eager load num roundtrip |
| `Include` de 2+ coleções irmãs | **`AsSplitQuery()`** | Evita explosão cartesiana (produto cruzado) |
| Update/delete em massa | **`ExecuteUpdate`/`ExecuteDelete`** | Um SQL, sem carregar nem rastrear |

### Tracking e paginação
| Situação | Decisão |
|---|---|
| Consulta read-only | **`AsNoTracking()`** (ou default no-tracking no contexto de leitura) |
| Mesma linha referenciada N vezes no resultado read-only | `AsNoTrackingWithIdentityResolution()` |
| Paginação de lista/feed | **Keyset/seek** (`WHERE id > @last ORDER BY ... unique`) — não OFFSET |
| Precisa de "pular para página N" | Offset com ordenação **totalmente única** (aceite o custo) |

## Fluxo de auditoria (modo Auditar)

Quando o pedido é "olha esse esquema/DbContext e melhora", **não dê opinião vaga —
rode esta varredura e emita achados ranqueados.** Detalhe e catálogo completo em
[audit-severity-matrix.md](references/audit-severity-matrix.md).

1. **Enumere** o material: entidades, `DbContext`, configurações Fluent API,
   migrations existentes e (se houver) as consultas/`IQueryable` quentes.
2. **Varra** contra o catálogo cheiro→correção: tipos (float para dinheiro?),
   normalização (dependências transitivas, listas em coluna), integridade (FK/unique/
   check faltando), índices (FK sem índice, composto na ordem errada, super-indexação),
   mapeamento (precision ausente, lazy loading, herança mal escolhida), consulta (N+1,
   sem no-tracking, OFFSET profundo), migration (destrutiva sem expand-contract,
   `EnsureCreated`/`Migrate` no startup), provider (agregação decimal no SQLite).
3. **Classifique cada achado por severidade:**
   - **Crítico** — corrompe ou perde dados, ou erro de dinheiro/precisão (float para
     valor monetário; migration que dropa coluna sem querer; sem token de concorrência
     onde há escrita concorrente).
   - **Alto** — bug latente ou risco real de performance/integridade (N+1, FK sem
     índice, constraint só na aplicação, herança que força joins desnecessários).
   - **Médio** — ineficiência ou dívida clara (sem `AsNoTracking` em leitura, OFFSET
     profundo, índice composto subótimo, falta de projeção).
   - **Baixo** — estilo/consistência (nomes, falta de `IEntityTypeConfiguration` por
     entidade, `OnModelCreating` inchado).
4. **Emita o relatório** no template abaixo, com **antes→depois em código** para cada
   achado acionável e o comando/migration quando aplicável.

```
## Auditoria do esquema — <alvo>
### Crítico
- [C1] <achado> · arquivo:linha
  Por quê: <impacto>
  Correção: <antes→depois / comando>
### Alto
- [A1] ...
### Médio / Baixo
- ...
### Resumo: N críticos, N altos, N médios, N baixos
```

## Passo PROPOR-MAIS (obrigatório no fim de todo modo)

O usuário pediu explicitamente uma skill que **"sempre sugere mais"** — verifica
melhorias que podem ser acrescentadas, critica o que tem e propõe. Então, **antes de
considerar a tarefa concluída**, em qualquer modo, faça uma passada de crítica e
entregue de 3 a 7 melhorias que o usuário **não pediu mas que valem a pena**, cada
uma com severidade e esforço. Olhe especificamente para:

- **Integridade que falta**: alguma invariante de negócio que deveria ser `CHECK`/
  `UNIQUE`/FK e hoje está só no código? Token de concorrência onde há escrita
  concorrente?
- **Índices ausentes ou sobrando**: toda FK usada em join/filtro tem índice? Há índice
  que nunca casa com consulta real (custo de escrita à toa)?
- **Performance latente**: N+1 escondido, leitura sem `AsNoTracking`, `Include` de
  coleções irmãs sem split, OFFSET que vai doer ao crescer.
- **Precisão e provider**: decimais sem `HasPrecision`; agregação monetária que vai
  cair em client-eval no SQLite.
- **Evolução**: o esquema aguenta o próximo requisito provável (histórico/auditoria,
  multiusuário/fronteira de dono, soft delete) sem migration destrutiva?
- **Migration segura**: a mudança proposta é expand-contract? É reversível? Foi
  revisada?

Formato fixo do bloco final:

```
## Melhorias propostas (não solicitadas)
1. [Severidade · esforço] <melhoria> — <ganho> — <como aplicar em 1 linha>
2. ...
```

Se de fato não houver melhoria honesta a propor, diga isso explicitamente ("esquema
sólido para o escopo atual; revisitar se X mudar") em vez de inventar — mas isso é
raro. O default é encontrar algo que melhore.

## Critérios de sucesso (done verificável)

Antes de entregar, confirme:
- [ ] Toda propriedade `decimal` tem `HasPrecision`; nenhum dinheiro em `float`.
- [ ] Toda FK usada em filtro/join tem índice; nenhum índice claramente inútil.
- [ ] Invariantes de unicidade/domínio expressas como constraint, não só em código.
- [ ] Consultas de leitura usam `AsNoTracking` + projeção; sem N+1 nem split faltando.
- [ ] A migration foi **lida** (o SQL faz o que se quer?), é reversível e — em
      produção — expand-contract.
- [ ] Herança e VO mapeados pela tabela de decisão (TPH default; owned vs conversion).
- [ ] Agregação monetária correta para o provider atual (domínio no SQLite).
- [ ] O bloco **Melhorias propostas** foi entregue.

## Como trabalhar (processo)

- **Decida e justifique em uma linha.** "TPH porque consultamos a base" vale mais que
  um parágrafo neutro. Não escreva "considere usar X" — escolha X e diga por quê.
- **Mostre código (inglês) e comando.** Configuração Fluent API real, comando
  `dotnet ef` real. Prosa e explicações em português.
- **Respeite a arquitetura em camadas** quando existir (domínio não referencia infra;
  mapeamento e `DbContext` ficam na Infrastructure). Mas não acople a skill a um
  projeto: ela é genérica.
- **Na dúvida sobre regra de negócio, registre como "ponto a confirmar"**, não
  assuma — especialmente arredondamento, moeda e fronteira de dono.

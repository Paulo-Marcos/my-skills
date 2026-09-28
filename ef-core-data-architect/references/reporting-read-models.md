# Relatórios & Read Models (sem overengineering)

Como estruturar dados para relatórios/dashboards sem deixar a leitura poluir o modelo
de escrita — e **sem** saltar para CQRS completo + event sourcing.

## Índice
1. [A ideia central: read model separado, mesmo banco](#1-ideia)
2. [CQRS-light vs CQRS completo](#2-cqrs)
3. [Fatos vs dimensões (pensar dimensional, pragmático)](#3-fatos-dimensões)
4. [Summary tables e materialized views](#4-summary)
5. [Índices e paginação para dashboard](#5-índices-paginação)
6. [Agregação monetária e o provider](#6-agregação)
7. [Como implementar no EF](#7-no-ef)
8. [Fontes](#8-fontes)

## 1. Ideia

Mantenha um **read model** distinto para relatório, para a lógica de escrita (OLTP) e a
de leitura não se contaminarem. Read model **não** exige banco separado nem
infraestrutura nova — pode ser uma projeção, uma view ou uma summary table no **mesmo**
banco.

## 2. CQRS

- **CQRS-light:** um modelo de leitura diferente do de escrita, compartilhando o mesmo
  store. É só isso. **Não** requer event sourcing.
- **Cautela com CQRS completo:** Fowler é enfático — *"You should be very cautious about
  using CQRS"*; adiciona complexidade significativa e a maioria dos sistemas cabe num
  modelo CRUD. Use read models/views, não uma arquitetura de escrita paralela, a menos
  que domínio ou carga realmente exijam (gatilho medido).

## 3. Fatos vs dimensões

Para relatório, pense em **fato** (evento/observação com medidas numéricas, grande e
crescente — ex.: trades, dividendos) vs **dimensão** (contexto descritivo: conta, ativo,
tempo — pequena). Isso simplifica a consulta e acelera agregação.

- **Carregue cada fato num único grão consistente.** As *chaves* de dimensão definem a
  dimensionalidade; os *valores* definem a granularidade. Misturar grãos numa mesma
  tabela de fato torna os agregados errados.
- Mantenha o aparato Kimball completo (SCD types, junk/role-playing dimensions, pipeline
  de surrogate key) como reference-tier — só quando virar data warehouse de fato.

## 4. Summary

Persista agregações pesadas como **materialized view** ou **summary table** indexada, em
vez de recomputar ao vivo contra as tabelas OLTP a cada carga de dashboard.

- Materialized view tem storage próprio → pode ter índice (diferente de view comum).
- No PostgreSQL, `REFRESH MATERIALIZED VIEW CONCURRENTLY` deixa ler o snapshot antigo
  durante o refresh.
- Trate o valor agregado como **derivado** (origem vence; tenha caminho de reconstrução).
- Escolha o sync conscientemente: trigger (consistência forte, custa em todo write) vs
  refresh agendado/aplicação (mais barato, mais frouxo) — pela consistência que o
  relatório precisa.

## 5. Índices e paginação

- **Covering index** para a consulta de agregação (responde do índice, sem ir à tabela).
- **Keyset/seek** para paginar dashboards, não OFFSET — OFFSET busca e descarta as
  linhas puladas (custo cresce com a profundidade). Detalhe em
  [query-performance.md](query-performance.md#5-paginação).

## 6. Agregação

**No SQLite, não agregue dinheiro no SQL** — `SUM/AVG/MAX` sobre `decimal` cai em
client-eval e/ou perde precisão (sem decimal nativo). Faça a agregação monetária no
domínio (em memória), ou em summary table mantida pela aplicação. No **PostgreSQL** isso
volta para o SQL com segurança. Veja [ef-mapping.md](ef-mapping.md#6-provider).

## 7. No EF

- **Consulta de relatório:** sempre `AsNoTracking()` + projeção para um DTO de leitura.
  Nunca traga entidades inteiras para um dashboard.
  ```csharp
  var report = await db.Trades.AsNoTracking()
      .Where(t => t.AccountId == id && t.TradedOn >= from)
      .GroupBy(t => t.Ticker)                  // ok no Postgres; no SQLite, agregue no domínio
      .Select(g => new PositionRow(g.Key, g.Sum(x => x.Quantity)))
      .ToListAsync();
  ```
- **Mapear uma view (keyless) para leitura:**
  ```csharp
  builder.HasNoKey().ToView("vw_position_summary");
  ```
- **Summary table** = entidade normal mantida por job/`ExecuteUpdate`; indexe pelas
  colunas de filtro do dashboard.

## 8. Fontes

- CQRS: https://martinfowler.com/bliki/CQRS.html ·
  https://learn.microsoft.com/en-us/azure/architecture/patterns/cqrs
- Star schema: https://learn.microsoft.com/en-us/power-bi/guidance/star-schema ·
  https://www.kimballgroup.com/data-warehouse-business-intelligence-resources/kimball-techniques/dimensional-modeling-techniques/star-schema-olap-cube/
- Materialized views: https://www.postgresql.org/docs/current/rules-materializedviews.html ·
  https://www.crunchydata.com/blog/indexing-materialized-views-in-postgres
- Modeling for performance (desnorm., views): https://learn.microsoft.com/en-us/ef/core/performance/modeling-for-performance

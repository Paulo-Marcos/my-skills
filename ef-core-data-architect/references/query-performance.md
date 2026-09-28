# Performance de Consulta (EF Core)

Como projetar e escrever consultas para o EF **não sofrer**. Cada item tem o
*porquê* — use-o para julgar a exceção. EF Core 8/9.

## Índice
1. [Projete com `Select`](#1-projeção)
2. [Mate o N+1](#2-n1)
3. [Single vs split query (explosão cartesiana)](#3-split)
4. [Tracking vs no-tracking](#4-tracking)
5. [Paginação: keyset vs offset](#5-paginação)
6. [Índices para a consulta real](#6-índices)
7. [Bulk: ExecuteUpdate/ExecuteDelete](#7-bulk)
8. [Buffering vs streaming](#8-streaming)
9. [Parametrização e cache de plano](#9-parametrização)
10. [Avançado (reference-tier)](#10-avançado)
11. [Fontes](#11-fontes)

## 1. Projeção

Projete só o necessário com `Select` para um DTO/anônimo; consultar a entidade inteira
"frequentemente traz mais dado que o necessário", e a projeção evita colunas grandes e
duplicação por join. Resultado projetado **não** é rastreado.
```csharp
var rows = await db.Trades.AsNoTracking()
    .Where(t => t.AccountId == id)
    .Select(t => new TradeListItem(t.Id, t.Ticker.Value, t.Quantity, t.Price))
    .ToListAsync();
```

## 2. N+1

Carregue por antecipação com `Include`/projeção; **proíba lazy loading** — ele torna
trivial disparar N+1 sem perceber. Cheiro: loop que acessa `trade.Account.Name` dentro
de um `foreach` sobre trades carregados sem `Include`/projeção.

## 3. Split

Quando uma única consulta dá `Include` em **2+ coleções irmãs** no mesmo nível, há
**explosão cartesiana** (produto cruzado: 10 × 10 = 100 linhas). Use `AsSplitQuery()`.
```csharp
db.Accounts.AsSplitQuery()
  .Include(a => a.Trades).Include(a => a.Dividends);
```
Tradeoffs do split: +1 roundtrip por consulta, buffer dos resultsets anteriores em
memória, e **sem garantia de consistência** entre as consultas sob escrita concorrente
(mitigue com transação snapshot/serializable). Em EF < 10, split com `Skip`/`Take`
exige ordenação **totalmente única**. Não ligue split global sem pensar.

## 4. Tracking

`AsNoTracking()` em todo caminho read-only/relatório — pula setup do change tracker e
snapshot (~0.71× do tempo, ~60% das alocações no benchmark oficial). Para contexto de
leitura, default no-tracking:
```csharp
options.UseQueryTrackingBehavior(QueryTrackingBehavior.NoTracking);
```
Use `AsNoTrackingWithIdentityResolution()` quando o resultado read-only referencia a
mesma linha muitas vezes e você quer instâncias de-duplicadas.

## 5. Paginação

Prefira **keyset/seek** a OFFSET. OFFSET "ainda processa as N primeiras entradas" e pode
pular/duplicar linhas sob escrita concorrente; keyset usa `WHERE id > @last ... Take(n)`,
muito eficiente com índice. **Ordenação totalmente única** sempre (ex.: data **e** id).
```csharp
db.Trades.AsNoTracking()
  .Where(t => t.Id > lastId)
  .OrderBy(t => t.Id).Take(pageSize);
```
Keyset suporta próxima/anterior, não "pular para página N". Se precisar de salto
arbitrário, aceite o custo do OFFSET com ordenação única.

## 6. Índices

Indexe para o **shape real** da consulta: composto por leftmost-prefix, ordem casando o
`ORDER BY`, covering (`IncludeProperties`) para index-only scan, filtered para
subconjunto. **Toda FK usada em join/filtro tem índice.** Não super-indexe (custo de
escrita). Configuração em [ef-mapping.md](ef-mapping.md#5-índices).

## 7. Bulk

Update/delete em massa com `ExecuteUpdate`/`ExecuteDelete` — um único SQL, sem carregar
nem envolver o change tracker.
```csharp
await db.Trades.Where(t => t.AccountId == id)
    .ExecuteUpdateAsync(s => s.SetProperty(t => t.Archived, true));
```
Ressalvas: efeito imediato (sem batch com `SaveChanges`, sem transação implícita), não
atualiza o tracker (não misture com mudanças rastreadas), sem concorrência automática —
mas retorna linhas afetadas para você impor.

## 8. Streaming

`ToList`/`ToArray` bufferizam tudo em memória; `AsAsyncEnumerable`/`foreach` faz
streaming linha a linha. **Não** chame `ToList` antes de aplicar mais LINQ (materializa
cedo e o resto roda no cliente).

## 9. Parametrização

Mantenha a consulta parametrizada para o cache de plano/consulta ficar quente: variável
capturada vira parâmetro SQL reutilizável; **constante inline** (ex.: input do usuário
embutido na expressão) compila à parte e polui o cache. Observe a métrica *Query Cache
Hit Rate* — abaixo de 100% indica consulta dinâmica derrubando o cache. SQL Server tem
cache de plano LRU implícito; PostgreSQL não (use prepared statements).

## 10. Avançado (reference-tier)

- **`AddDbContextPool`** para alta vazão (~2× na aquisição de contexto) — injete estado
  por requisição (tenant) via factory scoped, não em `OnConfiguring`.
- **Compiled queries** (`EF.CompileQuery`/`CompileAsyncQuery`) e **compiled models**
  (`dotnet ef dbcontext optimize`) só para caminhos quentes / modelos grandes.
- Evite **client evaluation** em `Where`/`OrderBy`: chamar método .NET não traduzível
  (ou `AsEnumerable()` no meio) arrasta filtro/ordenação para o cliente sobre o
  resultado inteiro. Propriedade value-converted não é consultável.

## 11. Fontes

- Efficient querying: https://learn.microsoft.com/en-us/ef/core/performance/efficient-querying
- Tracking: https://learn.microsoft.com/en-us/ef/core/querying/tracking
- Single vs split: https://learn.microsoft.com/en-us/ef/core/querying/single-split-queries
- Pagination: https://learn.microsoft.com/en-us/ef/core/querying/pagination
- ExecuteUpdate/Delete: https://learn.microsoft.com/en-us/ef/core/saving/execute-insert-update-delete
- Advanced (pooling, compiled, cache): https://learn.microsoft.com/en-us/ef/core/performance/advanced-performance-topics
- Indexes: https://learn.microsoft.com/en-us/ef/core/modeling/indexes
- Keyset: https://use-the-index-luke.com/no-offset

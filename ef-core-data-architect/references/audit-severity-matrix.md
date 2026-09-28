# Matriz de Auditoria (severidade + antes→depois)

O diferencial da skill: dado um esquema/DbContext/migrations, **varra, classifique e
corrija**. Use no modo Auditar e como insumo do passo PROPOR-MAIS. Cada achado tem
severidade, um *porquê* e a correção concreta.

## Índice
1. [Definição das severidades](#1-severidades)
2. [O que enumerar](#2-enumerar)
3. [Matriz cheiro → severidade → correção](#3-matriz)
4. [Antes→depois dos achados mais comuns](#4-antesdepois)
5. [Template de saída](#5-template)

## 1. Severidades

- **Crítico** — corrompe ou perde dados, ou erro de dinheiro/precisão. Resolva já.
- **Alto** — bug latente ou risco real de performance/integridade sob uso normal.
- **Médio** — ineficiência ou dívida clara, sem dano imediato.
- **Baixo** — estilo/consistência/manutenção.

## 2. Enumerar

1. Entidades e suas propriedades (tipos, nullability).
2. `DbContext` + configurações Fluent API (`IEntityTypeConfiguration`, `OnModelCreating`).
3. Migrations (`Up`/`Down`, `ModelSnapshot`) — procurando operações destrutivas.
4. Consultas/`IQueryable` quentes (repos, handlers) — N+1, tracking, OFFSET, projeção.
5. Provider configurado (SQLite? PostgreSQL?) — muda o veredito de agregação decimal.

## 3. Matriz

| # | Cheiro (como detectar) | Severidade | Correção |
|---|---|---|---|
| 1 | `float`/`double`/`real` (ou `decimal` sem `HasPrecision`) para dinheiro | **Crítico** | `decimal` + `HasPrecision(18,2)`/`(18,6)` |
| 2 | Migration com `DropColumn`/`DropTable`/`AlterColumn` estreitando — possível perda | **Crítico** | Expand-contract; revisar SQL; backup |
| 3 | Escrita concorrente sem token de concorrência/rowversion | **Crítico** | `IsRowVersion()`/`IsConcurrencyToken()` (na app se SQLite) |
| 4 | `Database.Migrate()`/`EnsureCreated()` no startup em produção | **Crítico** | Script idempotente/bundle revisado no deploy |
| 5 | Agregação monetária (`SUM/AVG`) em SQL sobre `decimal` no **SQLite** | **Crítico** | Agregar no domínio (em memória) enquanto for SQLite |
| 6 | N+1 (acesso a navegação em loop sem `Include`/projeção) | **Alto** | `Include` ou projeção `Select` |
| 7 | FK usada em join/filtro **sem índice** | **Alto** | `HasIndex` na FK |
| 8 | Invariante de unicidade/domínio só no código | **Alto** | `UNIQUE`/`CHECK`/FK no banco |
| 9 | Herança forçando joins desnecessários (TPT onde TPH serviria) | **Alto** | Migrar para TPH (default) |
| 10 | Violação de 3NF: não-chave derivável de outra não-chave, duplicada | **Alto** | Extrair + FK |
| 11 | Lista CSV/grupo repetido em coluna (viola 1NF) | **Alto** | Tabela filha atômica |
| 12 | `Include` de 2+ coleções irmãs sem `AsSplitQuery` (explosão cartesiana) | **Médio** | `AsSplitQuery()` |
| 13 | Leitura sem `AsNoTracking` | **Médio** | `AsNoTracking()` / default no-tracking |
| 14 | Paginação OFFSET profunda | **Médio** | Keyset/seek com ordenação única |
| 15 | Índice composto na ordem errada (não casa o `WHERE`/leftmost-prefix) | **Médio** | Reordenar colunas (igualdade primeiro) |
| 16 | Super-indexação (índices que nenhuma consulta usa) | **Médio** | Remover índices não usados |
| 17 | Entidade inteira trazida para tela/relatório (sem projeção) | **Médio** | Projetar para DTO |
| 18 | Relatório recomputando agregação ao vivo contra OLTP | **Médio** | Summary table / materialized view indexada |
| 19 | Sem caminho de histórico/auditoria onde o negócio precisa | **Médio** | Temporal table ou versionamento Type-2 |
| 20 | CQRS completo + event sourcing para necessidade CRUD de relatório | **Médio** | Read model/view (CQRS-light) |
| 21 | `OnModelCreating` inchado; sem `IEntityTypeConfiguration` por entidade | **Baixo** | Extrair configs + `ApplyConfigurationsFromAssembly` |
| 22 | Nomes inconsistentes (tabela/coluna), enum como int sem necessidade | **Baixo** | Padronizar; `HasConversion<string>()` quando legível ajuda |
| 23 | Lazy loading habilitado | **Médio** | Desabilitar; eager/projeção explícitos |
| 24 | `OnDelete` no default sem intenção (cascade indesejado) | **Alto** | Definir `DeleteBehavior` de propósito |

## 4. Antes→depois

**[Crítico] Dinheiro em float**
```csharp
// antes
public double Price { get; set; }                  // perde precisão
// depois
public decimal Price { get; set; }
builder.Property(t => t.Price).HasPrecision(18, 6); // valor monetário: (18,2)
```

**[Alto] N+1**
```csharp
// antes — uma query por trade para buscar a conta
var trades = await db.Trades.Where(t => t.AccountId == id).ToListAsync();
foreach (var t in trades) Console.WriteLine(t.Account.Name);   // N+1
// depois — projeção num roundtrip
var rows = await db.Trades.AsNoTracking()
    .Where(t => t.AccountId == id)
    .Select(t => new { t.Id, AccountName = t.Account.Name })
    .ToListAsync();
```

**[Alto] FK sem índice**
```csharp
// depois
builder.HasIndex(t => t.AccountId);   // toda FK usada em join/filtro indexada
```

**[Crítico] Agregação decimal no SQLite**
```csharp
// antes — não traduz corretamente no SQLite (client-eval / perda de precisão)
var total = await db.Trades.SumAsync(t => t.Amount);
// depois — traga o necessário e agregue no domínio
var amounts = await db.Trades.AsNoTracking()
    .Where(t => t.AccountId == id).Select(t => t.Amount).ToListAsync();
var total = amounts.Aggregate(0m, (acc, x) => acc + x);
```

**[Crítico] Rename que vira drop+add**
```csharp
// na migration gerada, antes de aplicar:
// migrationBuilder.DropColumn("OldName");  ← PERDE dados
// migrationBuilder.AddColumn("NewName");
// depois — use rename explícito (ou expand-contract):
migrationBuilder.RenameColumn(name: "OldName", table: "trades", newName: "NewName");
```

## 5. Template de saída

```
## Auditoria do esquema — <alvo>

### Crítico
- [C1] <achado> · <arquivo:linha>
  Por quê: <impacto / dado em risco>
  Correção: <antes→depois ou comando/migration>

### Alto
- [A1] ...

### Médio
- [M1] ...

### Baixo
- [B1] ...

### Resumo
N críticos · N altos · N médios · N baixos
Prioridade sugerida: <C1, A2, ...>
```

Depois da auditoria, **execute também o passo PROPOR-MAIS** do SKILL.md: além de
corrigir o que está errado, proponha o que falta (integridade, índices, evolução),
porque "sempre sugere mais".

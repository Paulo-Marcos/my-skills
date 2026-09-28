# Mapeamento EF Core (Fluent API)

Como virar o modelo relacional em configuração EF que **não faz o EF sofrer**.
Código em inglês; explicações em português. EF Core 8/9 (.NET 8/9).

## Índice
1. [Organização: uma configuração por entidade](#1-organização)
2. [Propriedades: precision, required, enums, datas, concorrência](#2-propriedades)
3. [Value Objects: owned types vs HasConversion](#3-value-objects)
4. [Relacionamentos e delete behavior](#4-relacionamentos)
5. [Índices](#5-índices)
6. [Provider: SQLite vs PostgreSQL](#6-provider)
7. [Fontes](#7-fontes)

## 1. Organização

Extraia a configuração de cada entidade para sua própria classe
`IEntityTypeConfiguration<T>` e aplique em massa — mantém `OnModelCreating` enxuto e
coeso (recomendação oficial).

```csharp
public sealed class TradeConfiguration : IEntityTypeConfiguration<Trade>
{
    public void Configure(EntityTypeBuilder<Trade> builder)
    {
        builder.ToTable("trades");
        builder.HasKey(t => t.Id);
        builder.Property(t => t.Quantity).HasPrecision(18, 6);
        builder.HasIndex(t => new { t.AccountId, t.TradedOn });
    }
}

// OnModelCreating:
modelBuilder.ApplyConfigurationsFromAssembly(typeof(TradeConfiguration).Assembly);
```

## 2. Propriedades

- **Precision em decimais — sempre.** EF não valida precisão/escala; o banco
  enforce. Dinheiro `(18,2)`, preço/quantidade `(18,6)`.
  ```csharp
  builder.Property(t => t.Price).HasPrecision(18, 6);
  ```
- **Required/optional via Nullable Reference Types** em vez de `IsRequired()` à mão:
  com NRT ligado, `string` → coluna NOT NULL, `string?` → anulável. Tipos de valor
  (`int`, `decimal`) são required por convenção; anuláveis (`decimal?`) opcionais.
- **Enums como string** quando quiser legível e refatorável (default é numérico):
  ```csharp
  builder.Property(t => t.Side).HasConversion<string>().HasMaxLength(8).IsUnicode(false);
  ```
- **`DateOnly`/`TimeOnly`** são mapeados nativamente desde o EF 8 (para `date`/`time`).
  Use para datas puras; timestamps de auditoria em UTC.
- **Concorrência:** `IsConcurrencyToken()` ou `IsRowVersion()` (rowversion gerido).
  **SQLite não suporta token de concorrência gerado pelo banco** — trate na aplicação
  se o destino for SQLite.

## 3. Value Objects

Escolha pela **forma** do VO (tabela de decisão no SKILL.md):

**Múltiplas colunas → owned type.** Table splitting mapeia para a tabela do dono;
colunas nomeadas `Nav_Property` por default.
```csharp
builder.OwnsOne(a => a.Money, m =>
{
    m.Property(x => x.Amount).HasColumnName("amount").HasPrecision(18, 2);
    m.Property(x => x.Currency).HasColumnName("currency").HasMaxLength(3);
});
```

**Uma coluna → `HasConversion`.** Um converter só lida com **uma** coluna. Implemente
o VO como `readonly struct` para o EF fazer snapshot/comparação sem `ValueComparer`
extra.
```csharp
builder.Property(t => t.Ticker)
       .HasConversion(v => v.Value, v => new Ticker(v))
       .HasMaxLength(12);
```
- VO multi-propriedade via converter exige serializar tudo numa coluna (ex.: JSON) +
  `ValueComparer` se for mutável/coleção, senão o change tracking quebra.
- **Não dá para consultar dentro de propriedade convertida** (`Where`/`OrderBy` sobre
  o valor interno não traduz) — saiba disso ao escolher converter para algo filtrável.
- Conversão em massa do mesmo VO: `ConfigureConventions` com
  `configurationBuilder.Properties<Ticker>().HaveConversion<TickerConverter>()`.

## 4. Relacionamentos

- **Defina `OnDelete` de propósito.** Default: **Cascade** para relação obrigatória,
  **ClientSetNull** para opcional. `SetNull` exige FK anulável.
  ```csharp
  builder.HasOne(t => t.Account).WithMany(a => a.Trades)
         .HasForeignKey(t => t.AccountId).OnDelete(DeleteBehavior.Restrict);
  ```
- **N:N com skip navigations**; customize a entidade de junção com `UsingEntity(...)`
  quando precisar de payload (ex.: data, quantidade).
- **Toda FK usada em filtro/join deve ter índice** ([§5](#5-índices)). O EF **não**
  cria índice de FK automaticamente em todos os cenários — verifique.

## 5. Índices

- Configure com `HasIndex`; `.IsUnique()` para unicidade; composto por
  `HasIndex(e => new { e.A, e.B })`.
- **Ordem do índice composto importa (leftmost-prefix):** índice em `(A, B, C)` serve
  filtros em `A`, `A,B`, `A,B,C` — **não** em `B` sozinho. Ponha a coluna mais usada em
  igualdade primeiro; case a ordem do índice com o `ORDER BY`.
- **Filtered index** para subconjunto quente: `HasIndex(...).HasFilter("...")`.
- **Covering/included columns:** `IncludeProperties(...)` para a consulta ser
  respondida só pelo índice (index-only scan).
- **Não super-indexe** — cada índice é mantido em todo write.

```csharp
builder.HasIndex(t => new { t.AccountId, t.TradedOn })
       .IncludeProperties(t => new { t.Quantity, t.Price });
builder.HasIndex(t => t.ExternalId).IsUnique();
```

## 6. Provider

- **SQLite não tem `decimal`, `DateTimeOffset`, `TimeSpan`, `ulong` nativos.** Faz
  leitura/escrita e **igualdade**, mas **comparação, ordenação e `SUM/AVG/MAX` sobre
  decimal não traduzem corretamente** (caem em client-eval). → **Agregação monetária no
  domínio** enquanto o destino for SQLite. Não use `HasConversion<double>()` para
  dinheiro (perde precisão).
- SQLite **não tem schemas nem sequences**, e `ALTER TABLE` é fraco (muitas operações
  exigem rebuild de tabela) — afeta migrations ([migrations-playbook.md](migrations-playbook.md)).
- **PostgreSQL/Npgsql** tem `decimal`, `timestamptz`, schemas e sequences nativos — as
  ressalvas do SQLite somem na evolução; aí a agregação decimal pode voltar para o SQL.

## 7. Fontes

- Entity properties (precision, required): https://learn.microsoft.com/en-us/ef/core/modeling/entity-properties
- Value conversions: https://learn.microsoft.com/en-us/ef/core/modeling/value-conversions
- Owned entities: https://learn.microsoft.com/en-us/ef/core/modeling/owned-entities
- Indexes: https://learn.microsoft.com/en-us/ef/core/modeling/indexes
- Cascade delete: https://learn.microsoft.com/en-us/ef/core/saving/cascade-delete
- `IEntityTypeConfiguration<T>`: https://learn.microsoft.com/en-us/dotnet/api/microsoft.entityframeworkcore.ientitytypeconfiguration-1?view=efcore-9.0
- SQLite limitations: https://learn.microsoft.com/en-us/ef/core/providers/sqlite/limitations
- DDD + EF Core (persistência): https://learn.microsoft.com/en-us/dotnet/architecture/microservices/microservice-ddd-cqrs-patterns/infrastructure-persistence-layer-implementation-entity-framework-core

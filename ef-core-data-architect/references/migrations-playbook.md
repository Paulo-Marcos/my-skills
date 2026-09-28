# Migrations — Playbook (dev → produção)

Migrations sempre. O risco real não é gerar — é **aplicar sem revisar**. Este é o
fluxo seguro. EF Core 8/9.

## Índice
1. [Loop padrão](#1-loop-padrão)
2. [Revisar antes de aplicar (regra dura)](#2-revisar)
3. [Produção: script idempotente / bundle](#3-produção)
4. [Expand-contract (mudança destrutiva sem perda)](#4-expand-contract)
5. [Seeding](#5-seeding)
6. [Reverter](#6-reverter)
7. [Múltiplos DbContext e SQLite](#7-múltiplos-dbcontext-e-sqlite)
8. [Fontes](#8-fontes)

## 1. Loop padrão

```bash
dotnet ef migrations add AddTradesTable        # nome descritivo
# → REVISE os arquivos gerados + o ModelSnapshot (versionado; o EF diffa contra ele)
dotnet ef database update                       # só em dev/local
```
O **model snapshot** entra no controle de versão: o EF calcula a próxima migration
diffando o modelo contra ele. Conflito de snapshot = resolva com cuidado, não force.

## 2. Revisar

**Regra dura: sempre inspecione a migration gerada e teste antes de produção.** Uma
migration pode **dropar uma coluna** quando a intenção era renomear (o EF vê
drop+add, não rename). Procure no `Up()`: `DropColumn`, `DropTable`, `AlterColumn` que
estreita tipo/precisão, mudança de nullability sobre dado existente.

## 3. Produção

**Não** use `dotnet ef database update` nem `context.Database.Migrate()` no startup em
produção — eles aplicam SQL sem chance de inspeção e, com múltiplas instâncias,
podem aplicar concorrentemente e corromper (o EF 9 adiciona um lock de migration, mas
ainda assim prefira script). Nunca chame `EnsureCreated()` antes de `Migrate()`
(bypassa migrations).

Prefira **um** destes:
```bash
# Script idempotente: checa a tabela de histórico e aplica só o que falta
dotnet ef migrations script --idempotent --output migrate.sql
# (SQLite NÃO suporta idempotente — gere de uma migration conhecida 'from')
dotnet ef migrations script LastApplied --output migrate.sql

# Bundle: executável único, roda sem SDK/EF Tool e sem o código-fonte
dotnet ef migrations bundle --output efbundle
```
Revise/teste o `.sql`, passe ao DBA ou rode no CI/CD. Com bundle, leve o
`appsettings.json` junto.

## 4. Expand-contract

Para mudança destrutiva sem downtime/perda, **quebre em fases** (cada uma uma
migration revisada, compatível com a versão anterior do app):

1. **Expand** — adicione o novo (coluna/tabela nova, nullable), sem remover o antigo.
2. **Migrate data** — copie/transforme (SQL na migration ou job).
3. **Switch** — app passa a ler/escrever no novo.
4. **Contract** — só depois que ninguém usa o antigo, remova-o (migration separada).

Renomear coluna = expand (add nova) → copiar → switch → contract (drop antiga). Nunca
um `RenameColumn` direto sobre tabela quente sem entender o SQL.

## 5. Seeding

| Caso | Ferramenta | Por quê |
|---|---|---|
| Dado estático, pequeno, determinístico, sem dependência (lista de referência) | **`HasData`** | Vai no snapshot; exige PK explícita; muda fora da migration pode quebrar |
| Dado que depende do estado do banco, chave gerada, chamada externa, hash | **`UseSeeding`/`UseAsyncSeeding`** (EF 9) | Forma recomendada; implemente as duas versões |
| Inserção pontual versionada | `InsertData` numa migration | Controle explícito |

`HasData` em massa incha os arquivos de migration — não use para volume.

## 6. Reverter

```bash
dotnet ef database update <MigrationAnterior>   # reverte até ela (dev)
dotnet ef migrations script <De> <Para>         # script de rollback (prod)
dotnet ef migrations remove                      # remove a última NÃO aplicada
```
Garanta que o `Down()` realmente reverte (especialmente após editar o `Up()` à mão).

## 7. Múltiplos DbContext e SQLite

- Tipo compartilhado entre contextos: exclua de um deles para não duplicar ownership:
  ```csharp
  builder.ToTable("shared", t => t.ExcludeFromMigrations());
  ```
- **SQLite:** `ALTER TABLE` fraco — `DropColumn`, `AlterColumn`, `AddForeignKey` etc.
  exigem **rebuild** da tabela, que só funciona para artefatos do modelo EF. O lock de
  migration do EF 9 usa a tabela `__EFMigrationsLock`, que pode ficar **abandonada** se
  o processo morre no meio — destrave com `DROP TABLE "__EFMigrationsLock"`.

## 8. Fontes

- Overview/snapshot: https://learn.microsoft.com/en-us/ef/core/managing-schemas/migrations/
- Applying (script, idempotente, bundle, runtime, lock EF9):
  https://learn.microsoft.com/en-us/ef/core/managing-schemas/migrations/applying
- Data seeding: https://learn.microsoft.com/en-us/ef/core/modeling/data-seeding
- SQLite limitations: https://learn.microsoft.com/en-us/ef/core/providers/sqlite/limitations

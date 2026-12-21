# Segurança da aplicação (núcleo)

> Ênfase forte. Diferente de performance, **segurança não espera
> benchmark**: o *baseline* abaixo entra em todo código, sempre. Só o que está
> marcado **situacional** depende de gatilho (multiusuário, cloud, SQL cru).

**Escopo:** segurança do **código de aplicação/domínio**. *Constraints de banco*
(CHECK/UNIQUE/FK), *precision* e *desenho de consulta* são da **ef-core-data-
architect**; *posicionar* a verificação na camada certa é da **ddd-implementation**.

## Baseline (faça já) × situacional (sob gatilho)

| Área | Baseline | Situacional (gatilho) |
|---|---|---|
| 1. Input | DTO de request (nunca bindar entidade); validar no boundary | FluentValidation (regra complexa/cross-field) |
| 2. Injeção | só LINQ | `FromSqlInterpolated`/parametrizado (se SQL cru) |
| 3. Secrets | user-secrets + env + Options + `.gitignore`/`.env.example` vazio | vault + managed identity (na cloud) |
| 4. Dono/IDOR | `OwnerId` no predicado de toda query; 404 > 403 | policies/roles/global filter (multiusuário) |
| 5. Dado sensível | sem logar valor/PII; HTTPS+HSTS em prod | redaction lib; encryption-at-rest; LGPD (PII real) |
| 6. Armadilhas | `System.Text.Json`; URL externa fixa; ProblemDetails; regex c/ timeout | allow-list de host; hardening de deserialização |

---

## 1. Validação de input & model binding

**Valide no boundary com allow-list, e nunca binde HTTP direto na entidade de
domínio.** Use um DTO de request que exponha *só* os campos editáveis pelo usuário —
isso mata over-posting/mass-assignment (o cliente setando um `OwnerId`/`Status`/
`IsAdmin` que jamais deveria).

```csharp
// O DTO É a allow-list. A entidade nunca é o alvo do binding.
public sealed record CreateTradeRequest(
    [Required, RegularExpression("^[A-Z]{4}[0-9]{1,2}$")] string Ticker,
    [Range(0.000001, double.MaxValue)] decimal Quantity,
    [Range(0.01,     double.MaxValue)] decimal UnitPrice,
    DateOnly TradeDate);
// Sem OwnerId/AccountId aqui — o servidor seta o dono pela identidade autenticada (§4).
```

- **Data annotations** para regra de forma simples (required/range/regex) no DTO.
  **FluentValidation** quando a regra é condicional, cross-field ou precisa de DI
  (ex.: "quantidade de venda ≤ posição atual"). Não duplique a mesma regra nos dois.
- A **entidade revalida** suas próprias invariantes no factory (→ [typing.md](typing.md)
  §3) — defesa em profundidade: o DTO valida a forma, o domínio valida a regra.

Fonte: [Mass Assignment (OWASP)](https://cheatsheetseries.owasp.org/cheatsheets/Mass_Assignment_Cheat_Sheet.html) ·
[Input Validation (OWASP)](https://cheatsheetseries.owasp.org/cheatsheets/Input_Validation_Cheat_Sheet.html).

---

## 2. Injeção (SQL injection com EF Core)

**Fique no LINQ** (sempre parametrizado). Se precisar de SQL cru, use a API
**interpolada/parametrizada** — **nunca** `FromSqlRaw`/`ExecuteSqlRaw` com input
concatenado.

```csharp
// SEGURO — a interpolação vira SqlParameter, não concatenação de string:
var t = db.Trades.FromSqlInterpolated($"SELECT * FROM Trades WHERE Ticker = {ticker}");

// PERIGOSO — string montada = injeção. Não faça:
// db.Trades.FromSqlRaw("SELECT * FROM Trades WHERE Ticker = '" + ticker + "'");
```

- É o **nome da API**, não a sintaxe `$"..."`, que protege: passar uma string
  interpolada para `FromSqlRaw` constrói a string *antes* e é 100% injetável.
- Uma regra de projeto como "acesso só via LINQ, sem SQL de provider" dá a postura
  mais forte. Trate qualquer SQL cru como exceção revisada. O *desenho* da consulta
  em si é **ef-core-data-architect**.

Fonte: [EF Core SQL Queries (MS)](https://learn.microsoft.com/en-us/ef/core/querying/sql-queries).

---

## 3. Secrets & config

**Secret nunca toca o código nem `appsettings.json`.** User-secrets em dev, env vars
/ vault em prod, consumidos pelo **Options pattern** (classe tipada), nunca lidos
ad-hoc.

```csharp
public sealed class QuotesApiOptions { public string Token { get; init; } = ""; public Uri BaseUrl { get; init; } = null!; }

builder.Services.AddOptions<QuotesApiOptions>()
    .Bind(builder.Configuration.GetSection("QuotesApi"))
    .Validate(o => !string.IsNullOrWhiteSpace(o.Token), "QuotesApi token missing"); // falha no startup se faltar
```

```bash
# dev — guardado no perfil do usuário, FORA do repo, então `git add .` não vaza:
dotnet user-secrets init
dotnet user-secrets set "QuotesApi:Token" "xxx"
dotnet user-secrets set "ConnectionStrings:Default" "Data Source=app.db"
```

- Versione `appsettings.json`/`.env.example` **só com placeholders vazios**; mantenha
  valores reais fora via `.gitignore` (`.env`, tokens, planilhas e dados reais de
  usuários fora do git).
- Env var sobrescreve arquivo, então prod não precisa de mudança de código.
  **Situacional:** na cloud, vault (Key Vault/Secrets Manager) via managed identity.

Fonte: [App secrets em dev (MS)](https://learn.microsoft.com/en-us/aspnet/core/security/app-secrets) ·
[.NET Security Cheat Sheet (OWASP)](https://cheatsheetseries.owasp.org/cheatsheets/DotNet_Security_Cheat_Sheet.html).

---

## 4. Fronteira de dono/conta (IDOR / BOLA)

**Toda consulta a entidade transacional filtra pelo dono tirado da identidade
autenticada — nunca confie só num id da rota/query.** Isto é Broken Object-Level
Authorization (BOLA/IDOR), o risco #1 da OWASP API, e o controle mais importante do
app indo de single → multiusuário. Uma regra de projeto como "fronteira de conta/dono
em toda entidade transacional" *é* esta regra.

```csharp
var ownerId = User.FindFirstValue(ClaimTypes.NameIdentifier);
var trade = await db.Trades
    .FirstOrDefaultAsync(t => t.Id == id && t.OwnerId == ownerId, ct); // os dois predicados, sempre
if (trade is null) return Results.NotFound(); // 404, não 403 — não revele que a linha existe
```

- **Modele `OwnerId` agora**, mesmo single-user, para a fronteira ser estrutural e
  não remendo depois. **Situacional (multiusuário):** um *global query filter* do EF
  (`HasQueryFilter`) torna o predicado automático — esse mapeamento é da
  **ef-core-data-architect**; *onde* a checagem mora é da **ddd-implementation**.
- **404 em vez de 403** para acesso cross-account, para não vazar a existência.

Fonte: [BOLA — API1:2023 (OWASP)](https://owasp.org/API-Security/editions/2023/en/0xa1-broken-object-level-authorization/) ·
[IDOR Prevention (OWASP)](https://cheatsheetseries.owasp.org/cheatsheets/Insecure_Direct_Object_Reference_Prevention_Cheat_Sheet.html).

---

## 5. Dado financeiro sensível

- **`decimal` com integridade** — nunca `float`/`double` para dinheiro (binário não
  representa fração decimal exata; `0.1 + 0.2 ≠ 0.3`). O *tipo* é aqui; o
  `HasPrecision`/agregação no domínio (SQLite) é da **ef-core-data-architect**.
- **Não logue valor sensível.** Saldo, posição, token, PII em texto plano no log,
  nunca. Logue um identificador estável, não o valor:

```csharp
log.LogInformation("Trade {TradeId} recorded for owner {OwnerId}", trade.Id, trade.OwnerId);
// NÃO: log.LogInformation("Bought {Qty} {Ticker} @ {Price}", qty, ticker, price);
```

- **Transporte:** `UseHttpsRedirection()` + `UseHsts()` fora de dev.

```csharp
app.UseHttpsRedirection();
if (!app.Environment.IsDevelopment()) app.UseHsts(); // HSTS é muito cacheado; fora de dev
```

- **Situacional (PII real / LGPD):** minimize PII; redaction estruturada
  (`Microsoft.Extensions.Compliance.Redaction`); encryption-at-rest; use a cripto da
  plataforma — nunca role a sua.

Fonte: [Enforce HTTPS (MS)](https://learn.microsoft.com/en-us/aspnet/core/security/enforcing-ssl) ·
[Data redaction (MS)](https://learn.microsoft.com/en-us/dotnet/core/extensions/data-redaction).

---

## 6. Armadilhas comuns de .NET

- **Deserialização:** use **`System.Text.Json`** para todo input não confiável, sempre
  para um DTO conhecido; **nunca `BinaryFormatter`** (inseguro por design, *lança* no
  .NET 9). Não desserialize informação de tipo controlada pelo atacante.
- **SSRF ao chamar uma API externa:** a URL/host externo vem **fixo de config**, nunca montado
  com input do usuário; se algo for influenciado pelo usuário, allow-list de host e
  **não siga redirect automático**.
  ```csharp
  var http = new HttpClient(new HttpClientHandler { AllowAutoRedirect = false });
  http.BaseAddress = options.BaseUrl; // de QuotesApiOptions — fixo, não do usuário
  ```
- **Erro sem vazar stack trace:** `UseExceptionHandler` + **ProblemDetails**; detalhe
  só em dev.
  ```csharp
  builder.Services.AddProblemDetails();
  if (!app.Environment.IsDevelopment()) app.UseExceptionHandler(); // RFC-7807, sem stack ao cliente
  ```
- **ReDoS:** input não confiável + regex com backtracking catastrófico = DoS. Ponha
  **`matchTimeout`** e prefira padrão ancorado/linear (ou `GeneratedRegex`).
  ```csharp
  var ticker = new Regex("^[A-Z]{4}[0-9]{1,2}$", RegexOptions.None, TimeSpan.FromMilliseconds(100));
  ```

Fonte: [BinaryFormatter security (MS)](https://learn.microsoft.com/en-us/dotnet/standard/serialization/binaryformatter-security-guide) ·
[Handle errors (MS)](https://learn.microsoft.com/en-us/aspnet/core/fundamentals/error-handling) ·
[.NET Security Cheat Sheet (OWASP)](https://cheatsheetseries.owasp.org/cheatsheets/DotNet_Security_Cheat_Sheet.html).

---

## As duas que mais escapam em review

Foco quando o tempo é curto: **(a)** o predicado `OwnerId` fundido em *toda* query
EF (§4), e **(b)** DTO de request como superfície de binding, para over-posting ser
estruturalmente impossível (§1). Quando as instruções do projeto também as exigem,
segurança e arquitetura apontam para o mesmo lado.

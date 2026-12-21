# Exemplos completos: sujo → achados → refatorado

Modelos de como a skill entrega. Cada caso: o trecho sujo, a tabela de achados com
**Fonte**, e a versão refatorada com o **refactoring nomeado**. Identificadores em
inglês; explicação em português.

## Sumário
- [Exemplo 1 — C#: cálculo de posição (Long Method + nomes + magic numbers)](#exemplo-1)
- [Exemplo 2 — React/TS: componente faz demais + ternário aninhado](#exemplo-2)
- [Exemplo 3 — tratamento de erro retornando null](#exemplo-3)

## Exemplo 1
### C#: cálculo de posição — Long Method, nomes ruins, primitive obsession

**Sujo:**
```csharp
public decimal Calc(List<(string, int, decimal)> t)
{
    decimal r = 0; int q = 0;
    for (int i = 0; i < t.Count; i++)
    {
        if (t[i].Item2 > 0) { r += t[i].Item2 * t[i].Item3; q += t[i].Item2; }
        else { r -= Math.Abs(t[i].Item2) * t[i].Item3; q += t[i].Item2; }
    }
    if (q == 0) return 0;
    return r / q; // preço médio
}
```

**Achados:**

| Sev | Local | Smell/Regra | Fonte | Correção |
|-----|-------|-------------|-------|----------|
| 🔴 | `Position.cs:1` | Nome `Calc` mente/não revela intenção; params `t` opacos | Clean Code Cap. 2 | Rename → `CalculateAveragePrice`; nomear params |
| 🟠 | `Position.cs:1` | Primitive Obsession: `(string,int,decimal)` carrega domínio | Fowler: Primitive Obsession → Replace Primitive with Object | Tipo `Trade` (ou VO `Money`/`Quantity`) |
| 🟠 | `Position.cs:3-8` | Long Method + dois níveis de abstração no loop | Clean Code Cap. 3; Fowler: Long Method → Extract Function | Extrair `ApplyTrade` |
| 🟡 | `Position.cs:9` | Comentário desodorante (`// preço médio`) | Clean Code Cap. 4 | Nome da função dispensa o comentário |

**Refatorado** (refactorings: *Rename*, *Replace Primitive with Object*, *Extract Function*):
```csharp
public Money CalculateAveragePrice(IReadOnlyList<Trade> trades)
{
    var totalCost = Money.Zero;
    var netQuantity = Quantity.Zero;
    foreach (var trade in trades)
        (totalCost, netQuantity) = ApplyTrade(totalCost, netQuantity, trade);

    return netQuantity.IsZero ? Money.Zero : totalCost / netQuantity;
}
```
> **Risco:** toca cálculo monetário/Value Object → **arriscado**: confirme contra
> casos de referência conhecidos (tolerância de centavos) e exija teste antes de aplicar. Delegue a forma
> idiomática de `Money`/`Result` a `csharp-craft` e o teste a `tdd-dotnet`.

## Exemplo 2
### React/TS: componente faz demais + ternário aninhado + nome de prop ruim

**Sujo:**
```tsx
function Row({ d, b }: { d: any; b: boolean }) {
  return (
    <tr>
      <td>{d.t}</td>
      <td style={{ color: d.p > 0 ? 'green' : d.p < 0 ? 'red' : 'gray' }}>
        {b ? d.p.toFixed(2) + '%' : d.p}
      </td>
    </tr>
  );
}
```

**Achados:**

| Sev | Local | Smell/Regra | Fonte | Correção |
|-----|-------|-------------|-------|----------|
| 🟠 | `Row.tsx:1` | Nomes opacos (`d`, `b`, `t`, `p`) + `any` esconde intenção | Clean Code Cap. 2 | Rename → `position`, `showAsPercent`; tipar |
| 🟡 | `Row.tsx:6` | Flag de fluxo `b` (boolean prop) | Fowler: Remove Flag Argument | Componentes/format distintos |
| 💡 | `Row.tsx:5` | Ternário aninhado de cor dificulta leitura | Fowler: Decompose Conditional | Extrair `gainLossColor(value)` |

**Refatorado** (*Rename*, *Extract Function*, *Remove Flag Argument*):
```tsx
function gainLossColor(value: number): string {
  if (value > 0) return 'green';
  if (value < 0) return 'red';
  return 'gray';
}

function PositionRow({ position }: { position: Position }) {
  return (
    <tr>
      <td>{position.ticker}</td>
      <td style={{ color: gainLossColor(position.changePercent) }}>
        {formatPercent(position.changePercent)}
      </td>
    </tr>
  );
}
```
> **Risco:** rename de prop em componente exportado e usado por outros = **arriscado**
> (contrato público) → consulte. Re-render/estado/perf → `react-frontend-engineer`.

## Exemplo 3
### Tratamento de erro retornando null

**Sujo:**
```csharp
public Quote GetQuote(string ticker)
{
    var q = _http.Get(ticker);
    if (q == null) return null;           // chamadores vão estourar
    return q;
}
```

**Achados:**

| Sev | Local | Smell/Regra | Fonte | Correção |
|-----|-------|-------------|-------|----------|
| 🔴 | `QuoteService.cs:4` | Retorna `null` sem contrato; propaga NRE | Clean Code Cap. 7 ("não retorne null") | Introduce Special Case / `Result<Quote>` |
| 🟡 | `QuoteService.cs:1` | `q`, `GetQuote` ok, mas `q` poderia ser `quote` | Clean Code Cap. 2 | Rename local |

**Refatorado** (*Introduce Special Case*; forma idiomática a confirmar com `csharp-craft`):
```csharp
public Result<Quote> GetQuote(Ticker ticker)
{
    var quote = _http.Get(ticker);
    return quote is null
        ? Result.Failure<Quote>(QuoteErrors.NotFound(ticker))
        : Result.Success(quote);
}
```
> **Risco:** muda a assinatura pública (de `Quote` para `Result<Quote>`) → **arriscado**:
> atualiza todos os chamadores; consulte. `Result` idiomático → `csharp-craft`.

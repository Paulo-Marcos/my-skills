# Typing — correção pelo tipo (núcleo)

> O princípio organizador: **torne estados ilegais irrepresentáveis**. Cada tipo
> abaixo é uma ferramenta para que um valor inválido *não compile*. Bug que não
> pode existir não precisa de teste para ser caçado.

Código em **inglês**; explicação em **português**. Todo snippet compila em C# 12/13
(.NET 9). O *mapeamento EF* de qualquer tipo aqui (colunas, precision, owned types)
é da **ef-core-data-architect** — aqui desenhamos o tipo C#; lá ele vira tabela.

## Índice
1. [Nullable reference types — diga a opcionalidade no tipo](#1-nrt)
2. [Seleção de tipo, por semântica (não por bytes)](#2-selecao)
3. [Estados ilegais irrepresentáveis — a disciplina central](#3-illegal)
4. [Value objects — mate a obsessão por primitivo](#4-vo)
5. [Hierarquia fechada + `Result<T>` (union pobre)](#5-union)
6. [Recursos modernos que os outros pulam](#6-modern)
7. [Quando é over-engineering (cerimônia de tipo)](#7-over)

---

## 1. NRT — diga a opcionalidade no tipo {#1-nrt}

**Ligue NRT no projeto inteiro** e deixe o *tipo* dizer o que pode ser nulo. Sem
NRT, todo `string` é uma promessa quebrada em potencial.

```xml
<!-- Directory.Build.props ou cada .csproj -->
<Nullable>enable</Nullable>
<WarningsAsErrors>nullable</WarningsAsErrors> <!-- opcional, mas vira o aviso em erro -->
```

- `string` = garantido não-nulo. `string?` = pode faltar. O leitor não precisa
  adivinhar nem abrir a implementação.
- **Não abuse do `!` (null-forgiving).** Cada `!` é um ponto onde você desligou a
  proteção do compilador. Em vez de silenciar, corrija o design ou cheque:

```csharp
// ❌ engole o aviso e mantém o risco
var name = user!.Name;
// ✅ transforma o "talvez nulo" em garantia explícita, com falha clara
var name = user?.Name ?? throw new InvalidOperationException("user is required");
```

- Quando a relação de nulidade é **condicional**, expresse com atributos em vez de
  `!` — o compilador passa a entender o contrato:

```csharp
public bool TryParse(string raw, [NotNullWhen(true)] out Ticker? ticker) { … }
// dentro de  if (TryParse(s, out var t))  o 't' já é não-nulo, sem precisar de '!'
```

Fonte: [Nullable reference types](https://learn.microsoft.com/en-us/dotnet/csharp/nullable-references) ·
[null-forgiving `!`](https://learn.microsoft.com/en-us/dotnet/csharp/language-reference/operators/null-forgiving) ·
[resolver avisos nullable](https://learn.microsoft.com/en-us/dotnet/csharp/fundamentals/null-safety/common-tasks/resolve-warnings).

---

## 2. Seleção de tipo, por semântica {#2-selecao}

Escolha pela **intenção e identidade**, não pelo custo de alocação. (A skill de
performance só entra se um benchmark mostrar que a alocação importa.)

| Você quer modelar… | Use | Por quê |
|---|---|---|
| retorno múltiplo efêmero, local | `(decimal avg, int qty)` tuple | não vale nomear um tipo |
| dado **imutável** definido pelos valores | `record class` | igualdade por valor, `with`, `ToString` grátis |
| value object **pequeno** e imutável | `readonly record struct` | sem heap, igualdade por valor |
| **estado mutável / comportamento / identidade** | `class` | identidade ≠ valores; ciclo de vida |
| "um de N" finito | `abstract record` + casos `sealed` | `switch` exaustivo (§5) |
| capacidade entre tipos não relacionados | `interface` | contrato sem herança |

```csharp
public sealed record TradeDto(string Ticker, decimal Quantity, decimal UnitPrice); // dados → record
public readonly record struct Percentage(decimal Value);                            // valor pequeno → record struct
public sealed class Position { … decimal AveragePrice { get; private set; } … }      // estado + comportamento → class
```

Regra de bolso da MS Learn: *tuple* → multi-retorno descartável; *record class* →
dados imutáveis com igualdade por valor; *record struct* → valor pequeno copiável;
*class* → estado/comportamento/identidade. **`sealed` por default** em classes — só
abra para herança quando houver um *is-a* real (e ainda ajuda o JIT a devirtualizar).

Fonte: [escolhendo tipos](https://learn.microsoft.com/en-us/dotnet/csharp/fundamentals/tutorials/choosing-types) ·
[records](https://learn.microsoft.com/en-us/dotnet/csharp/fundamentals/types/records).

---

## 3. Estados ilegais irrepresentáveis — a disciplina central {#3-illegal}

Três ferramentas, em ordem de força:

**(a) `required` — para presença obrigatória, mas sem regra de validade.** O
compilador recusa construir sem o membro; não há ctor cerimonial.

```csharp
public sealed class CreateAccountCommand
{
    public required string Owner { get; init; }   // não compila se faltar no initializer
    public required string Name  { get; init; }
}
```

**(b) Ctor privado + factory estática que retorna `Result<T>` — para invariável de
validade.** É o *smart constructor*: se a validação falha, **não nasce uma instância
inválida**. Esta é a alavanca que elimina "será que validei isso?" espalhado pelo
código.

```csharp
public sealed class Email
{
    public string Value { get; }
    private Email(string value) => Value = value;   // ninguém de fora constrói direto

    public static Result<Email> Create(string? raw)
    {
        if (string.IsNullOrWhiteSpace(raw))      return Result.Fail<Email>("email is required");
        if (!raw.Contains('@'))                  return Result.Fail<Email>("email is invalid");
        return Result.Ok(new Email(raw.Trim())); // a partir daqui, todo Email é válido por construção
    }
}
```

**(c) `init`-only — para permitir o object-initializer e congelar depois.** Estado
de construção, imutabilidade após.

```csharp
public sealed record Snapshot { public DateOnly Date { get; init; } public decimal Total { get; init; } }
```

Quando preferir cada um: **`required`** responde "este campo *precisa* estar
presente?"; o **factory + `Result`** responde "este valor *é válido*?". São
perguntas diferentes — `required` não valida conteúdo, o factory sim. Use os dois
juntos quando ambos importam.

Fonte: [`required`](https://learn.microsoft.com/en-us/dotnet/csharp/language-reference/keywords/required) ·
[`init`](https://learn.microsoft.com/en-us/dotnet/csharp/language-reference/keywords/init) ·
[illegal states unrepresentable (DevIQ)](https://deviq.com/principles/make-illegal-states-unrepresentable/).

---

## 4. Value objects — mate a obsessão por primitivo {#4-vo}

Um `string ticker` ou um `Guid customerId` validado em N lugares é primitive
obsession: o compilador não impede passar um para o outro, e a regra mora longe do
dado. **Embrulhe o primitivo num tipo distinto** e a regra passa a viajar com ele.

**Forma pequena e imutável → `readonly record struct`:**

```csharp
public readonly record struct Quantity
{
    public decimal Value { get; }
    private Quantity(decimal value) => Value = value;

    public static Result<Quantity> Create(decimal value) =>
        value > 0 ? Result.Ok(new Quantity(value))
                  : Result.Fail<Quantity>("quantity must be positive");
}
```

**Comportamento + múltiplos campos → `class` (ou `record` se imutável por valor):**

```csharp
public sealed record Money(decimal Amount, string Currency)
{
    public Money Add(Money other) =>
        other.Currency == Currency ? this with { Amount = Amount + other.Amount }
                                    : throw new InvalidOperationException("currency mismatch");
}
```

**Strongly-typed IDs — contra trocar `OrderId` por `CustomerId` sem perceber:**

```csharp
public readonly record struct CustomerId(Guid Value);
public readonly record struct OrderId(Guid Value);
// GetOrder(CustomerId id) agora NÃO aceita um OrderId — o erro vira de compilação
```

> Para muitos VOs/IDs, o gerador **[Vogen](https://github.com/SteveDunn/Vogen)** cria
> o boilerplate (validação, igualdade, conversões) — *Assess* para este projeto:
> adote se a quantidade de VOs justificar; à mão é perfeitamente OK no começo.

**Hand-off:** o *desenho* do VO (`Money`, `Ticker`, `Quantity`, `Percentage`) é
aqui; **como ele vira coluna** — `OwnsOne` (multi-coluna) vs `HasConversion`
(uma coluna), `HasPrecision(18,6)` — é **ef-core-data-architect**.

Fonte: [Cleary — value records](https://blog.stephencleary.com/2022/10/modern-csharp-techniques-2-value-records.html) ·
[Andrew Lock — strongly-typed IDs](https://andrewlock.net/using-strongly-typed-entity-ids-to-avoid-primitive-obsession-part-1/).

---

## 5. Hierarquia fechada + `Result<T>` (union pobre) {#5-union}

C# ainda não tem discriminated unions nativas, mas **`abstract` + casos `sealed`**
dá uma união fechada com `switch` exaustivo:

```csharp
public abstract record QuoteResult;
public sealed record Live(decimal Price)        : QuoteResult;
public sealed record Stale(decimal LastPrice)   : QuoteResult;
public sealed record Unavailable(string Reason) : QuoteResult;

decimal? price = quote switch
{
    Live l        => l.Price,
    Stale s       => s.LastPrice,
    Unavailable   => null,
    _             => throw new ArgumentOutOfRangeException(nameof(quote)) // pega caso novo não tratado
};
```

O `Result<T>` que os snippets acima usam — falha esperada vira **valor de retorno**,
não exceção, então o chamador não consegue ignorá-la:

```csharp
public readonly record struct Result<T>(bool IsSuccess, T? Value, string? Error)
{
    public static Result<T> Ok(T value)      => new(true,  value, null);
    public static Result<T> Fail(string err) => new(false, default, err);
}
public static class Result
{
    public static Result<T> Ok<T>(T value)       => Result<T>.Ok(value);
    public static Result<T> Fail<T>(string err)  => Result<T>.Fail(err);
}
```

> Exceção é para o **genuinamente inesperado** (bug, falha de infra). Falha de
> **regra de negócio** (quantidade inválida, saldo insuficiente) é esperada → vai na
> assinatura como `Result`. Se o domínio adota um `Result`/`Error` mais rico, siga o
> dele — não introduza um segundo padrão.

Fonte: [patterns](https://learn.microsoft.com/en-us/dotnet/csharp/language-reference/operators/patterns) ·
[switch expression](https://learn.microsoft.com/en-us/dotnet/csharp/language-reference/operators/switch-expression).

---

## 6. Recursos modernos que os outros pulam {#6-modern}

- **Collection expressions + spread `..`** no lugar de `new List<>{…}`/concat manual:
  ```csharp
  int[] all = [.. firstPage, .. secondPage, sentinel];
  List<Trade> empty = [];
  ```
- **Generic math (`INumber<T>`)** — um algoritmo para qualquer número, sem overload
  por tipo:
  ```csharp
  static T Sum<T>(IEnumerable<T> xs) where T : INumber<T>
  { var acc = T.Zero; foreach (var x in xs) acc += x; return acc; }
  ```
- **Pattern matching de propriedade/lista/relacional** — case sobre a *forma*, não só
  o tipo:
  ```csharp
  if (trade is { Quantity.Value: > 0, Price.Amount: >= 0 }) { … }
  var summary = prices is [var only] ? $"single {only}" : "multiple";
  ```
- **`init` + `with`** para evoluir imutáveis sem setter.

Fonte: [collection expressions](https://learn.microsoft.com/en-us/dotnet/csharp/language-reference/operators/collection-expressions) ·
[generic math](https://learn.microsoft.com/en-us/dotnet/standard/generics/math).

---

## 7. Quando é over-engineering (cerimônia de tipo) {#7-over}

Right-sizing também vale para tipo. **Não** torne tudo um value object com factory:

- **`Result` em todo método.** Um getter ou um cálculo puro que *não pode* falhar
  não precisa de `Result` — retorne o valor. `Result` é para falha esperada real.
- **VO para primitivo sem regra.** Se `string Note` é só texto livre sem invariante,
  embrulhar não paga o custo. VO existe para *carregar uma regra*.
- **`readonly ref struct`, `Span`, structs mega-tunados** por estética — isso é
  performance, e performance só com benchmark (→ [performance.md](performance.md)).
- **Hierarquia fechada para dois casos triviais** que um `bool`/`enum` resolve.

A pergunta que decide: *"este tipo elimina uma classe de erro ou carrega uma regra?"*
Se sim, vale. Se é cerimônia que só engrossa o código, é over — e aí a lente é a
**clean-code-review** (legibilidade) ou a **clean-architecture-guardian** (estrutura).

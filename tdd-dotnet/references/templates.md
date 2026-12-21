# Templates de teste — backend (.NET / xUnit / AwesomeAssertions / NSubstitute)

Copie e adapte. Todos seguem AAA, valor esperado literal, e citam a regra de
negócio de origem (`RN-xx` é o formato de exemplo). Nomes em inglês na convenção
`Metodo_Cenario_ResultadoEsperado`. O domínio de exemplo é uma carteira de ativos;
substitua tipos/membros pelos reais do seu domínio.

## Índice
- [1. Teste de cálculo de domínio (output-based)](#1-teste-de-cálculo-de-domínio-output-based)
- [2. `[Theory]` + `[InlineData]` — tabela de arredondamento](#2-theory--inlinedata--tabela-de-arredondamento)
- [3. Teste de Value Object (invariante / guard clause)](#3-teste-de-value-object-invariante--guard-clause)
- [4. Builder de massa de teste](#4-builder-de-massa-de-teste)
- [5. Mock da porta `IQuoteProvider` (communication-based)](#5-mock-da-porta-iquoteprovider-communication-based)
- [6. Cenário de regressão vs referência](#6-cenário-de-regressão-vs-referência)

## 1. Teste de cálculo de domínio (output-based)

```csharp
using AwesomeAssertions;
using Xunit;

namespace App.Domain.Tests.Pricing;

public class RealizedProfitCalculatorTests
{
    // RN-xx — lucro realizado = (preço de venda − preço médio) × qtd − custos.
    [Fact]
    public void Realized_PartialSaleAboveAverage_ReturnsProfitNetOfCosts()
    {
        // Arrange — posição com preço médio 11,00; venda de 50 @ 15,00 com custos 4,90
        var averagePrice = new Money(11.00m);
        var sale = Operation.Sell(quantity: 50m, grossAmount: 750.00m, costs: 4.90m);
        var sut = new RealizedProfitCalculator();

        // Act
        Money profit = sut.Realized(sale, averagePrice);

        // Assert — (15,00 − 11,00) × 50 − 4,90 = 195,10
        profit.Amount.Should().Be(195.10m);
    }

    // RN-xx — venda abaixo do preço médio gera prejuízo (sinal negativo).
    [Fact]
    public void Realized_SaleBelowAverage_ReturnsLoss()
    {
        var averagePrice = new Money(11.00m);
        var sale = Operation.Sell(quantity: 50m, grossAmount: 450.00m, costs: 0m);
        var sut = new RealizedProfitCalculator();

        Money profit = sut.Realized(sale, averagePrice);

        // (9,00 − 11,00) × 50 = −100,00
        profit.Amount.Should().Be(-100.00m);
        profit.Amount.Should().BeNegative();
    }
}
```

## 2. `[Theory]` + `[InlineData]` — tabela de arredondamento

Uma linha por cenário deixa as bordas explícitas e o modo de arredondamento pinado.

```csharp
using AwesomeAssertions;
using Xunit;

public class MoneyRoundingTests
{
    // RN-xx — arredondamento monetário usa AwayFromZero (meio para cima), não banker's.
    [Theory]
    [InlineData(2.345, 2.35)]   // meio para cima (≠ banker's 2.34)
    [InlineData(2.344, 2.34)]   // arredonda para baixo
    [InlineData(2.355, 2.36)]
    [InlineData(-2.345, -2.35)] // simetria no negativo
    public void Round_TwoDecimals_UsesAwayFromZero(decimal input, decimal expected)
    {
        var money = new Money(input);

        var rounded = money.RoundToCents();   // deve usar MidpointRounding.AwayFromZero

        rounded.Amount.Should().Be(expected);
    }
}
```

> Para dados que não cabem em constantes (`Money`, `Ticker`), use `[MemberData]` /
> `ClassData` retornando `IEnumerable<object[]>` em vez de `[InlineData]`.

## 3. Teste de Value Object (invariante / guard clause)

```csharp
using AwesomeAssertions;
using Xunit;

public class TickerTests
{
    // RN-xx — ticker é normalizado em MAIÚSCULO.
    [Fact]
    public void Create_LowercaseInput_NormalizesToUppercase()
    {
        var ticker = Ticker.Create("petr4");

        ticker.Value.Should().Be("PETR4");
    }

    [Theory]
    [InlineData("")]
    [InlineData("   ")]
    [InlineData("TICKERLONGODEMAIS")]
    public void Create_InvalidFormat_ThrowsDomainException(string input)
    {
        Action act = () => Ticker.Create(input);

        act.Should().Throw<DomainException>();
    }

    // Value Object compara por valor, não por referência.
    [Fact]
    public void Equality_SameValue_AreEqual()
    {
        Ticker.Create("PETR4").Should().Be(Ticker.Create("PETR4"));
    }
}
```

## 4. Builder de massa de teste

Centraliza a criação de objetos com defaults sensatos e overrides fluentes. Mora
num projeto/pasta compartilhado (ex.: `App.TestCommon`). Reduz ruído nos
testes e evita repetição.

```csharp
namespace App.TestCommon.Builders;

public sealed class OperationBuilder
{
    private OperationType _type = OperationType.Buy;
    private decimal _quantity = 100m;
    private decimal _grossAmount = 1_000.00m;
    private decimal _costs = 0m;
    private DateOnly _date = new(2026, 1, 2);

    public OperationBuilder Buy()  { _type = OperationType.Buy;  return this; }
    public OperationBuilder Sell() { _type = OperationType.Sell; return this; }
    public OperationBuilder WithQuantity(decimal q)   { _quantity = q; return this; }
    public OperationBuilder WithGross(decimal g)      { _grossAmount = g; return this; }
    public OperationBuilder WithCosts(decimal c)      { _costs = c; return this; }
    public OperationBuilder On(DateOnly d)            { _date = d; return this; }

    public Operation Build() => _type == OperationType.Buy
        ? Operation.Buy(_quantity, _grossAmount, _costs, _date)
        : Operation.Sell(_quantity, _grossAmount, _costs, _date);
}

// Uso no teste:
// var buy = new OperationBuilder().Buy().WithQuantity(50).WithGross(650m).Build();
```

## 5. Mock da porta `IQuoteProvider` (communication-based)

Único lugar onde mock é correto — dependência out-of-process. Cobre sucesso e o
**fallback** ao último preço.

```csharp
using AwesomeAssertions;
using NSubstitute;
using Xunit;

public class MarketValueServiceTests
{
    // RN-xx — valor de mercado = preço atual × quantidade.
    [Fact]
    public async Task MarketValue_WithFreshQuote_UsesQuotePrice()
    {
        // Arrange
        var quotes = Substitute.For<IQuoteProvider>();
        quotes.GetLatestAsync(Arg.Any<Ticker>(), Arg.Any<CancellationToken>())
              .Returns(new Quote(price: new Money(20.00m)));
        var sut = new MarketValueService(quotes);

        // Act
        Money value = await sut.MarketValueAsync(ticker: Ticker.Create("PETR4"), quantity: 100m);

        // Assert
        value.Amount.Should().Be(2_000.00m);
        await quotes.Received(1).GetLatestAsync(Arg.Any<Ticker>(), Arg.Any<CancellationToken>());
    }

    // Fonte indisponível (timeout/429) → fallback ao último preço conhecido.
    [Fact]
    public async Task MarketValue_WhenProviderFails_FallsBackToLastKnownPrice()
    {
        var quotes = Substitute.For<IQuoteProvider>();
        quotes.GetLatestAsync(Arg.Any<Ticker>(), Arg.Any<CancellationToken>())
              .Returns<Quote>(_ => throw new QuoteUnavailableException());
        var lastKnown = new Money(18.50m);
        var sut = new MarketValueService(quotes, lastKnownPrice: lastKnown);

        Money value = await sut.MarketValueAsync(Ticker.Create("PETR4"), quantity: 100m);

        value.Amount.Should().Be(1_850.00m);   // não quebra; usa o último preço
    }
}
```

> Matchers (`Arg.Any<>`, `Arg.Is<>`) só valem dentro de `Returns`/`Received`/`When`.
> Usados soltos, corrompem asserções seguintes.

## 6. Cenário de regressão vs referência

O teste "fonte da verdade": um ativo com 2 compras + 1 venda parcial + bonificação,
com resultado conferido **contra a referência** — a planilha ou o sistema legado que
o domínio substitui (tolerância de centavos).

```csharp
using AwesomeAssertions;
using Xunit;

public class PortfolioRegressionTests
{
    // Cenário de referência derivado da planilha de origem (cite as RN-xx envolvidas).
    // Esperados conferidos manualmente na planilha — tolerância de 1 centavo.
    [Fact]
    public void Consolidate_ReferenceScenario_MatchesSpreadsheetWithinOneCent()
    {
        // Arrange — 2 compras, 1 venda parcial, 1 bonificação (ver massa de teste)
        var portfolio = ReferenceScenario.Build();
        var sut = new PortfolioConsolidationService();

        // Act
        var result = sut.Consolidate(portfolio);

        // Assert — números vindos da planilha
        result.AveragePrice.Amount.Should().BeApproximately(11.00m, 0.01m);
        result.Position.Should().Be(120m);              // qtd após venda + bonificação
        result.RealizedProfit.Amount.Should().BeApproximately(195.10m, 0.01m);
    }
}
```

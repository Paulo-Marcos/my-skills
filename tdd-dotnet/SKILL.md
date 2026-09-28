---
name: tdd-dotnet
paths:
  - "backend/**/*.cs"
  - "backend/tests/**"
description: >-
  Dirige implementação test-first (TDD red-green-refactor) no backend .NET 9 / C#
  do projeto Controle de Investimentos — domínio, aplicação e API em Clean
  Architecture + DDD tático leve. Escreve o teste que FALHA antes do código,
  garante que cálculos financeiros (preço médio, lucro realizado, posição,
  consolidado) estejam corretos ao centavo contra a planilha, organiza os testes
  na pirâmide (xUnit + AwesomeAssertions + NSubstitute) e cobre os casos de borda
  certos. Use SEMPRE que for implementar ou alterar um cálculo de domínio, serviço
  de domínio, Value Object, caso de uso, validação ou endpoint no backend .NET
  deste projeto — mesmo que o usuário não diga "TDD" ou "teste" — e quando pedirem
  "escreva o teste antes", "cubra isso", "garanta que está testado e seguro",
  "test-first", "preço médio/lucro corretos" ou "teste de integração da API".
  NÃO use para testes de frontend React/TS (use tdd-react).
---

# tdd-dotnet — TDD no backend .NET/C# (Controle de Investimentos)

Esta skill **conduz** a implementação test-first no backend. Ela não descreve TDD:
ela decide o que testar primeiro, onde o teste mora, como nomeá-lo, e produz o
teste que falha **antes** do código de produção. O coração do MVP são os
**cálculos financeiros do domínio** — eles substituem as fórmulas da planilha e
precisam bater **ao centavo** (doc do projeto: `docs/01-especificacao/plano-de-testes.md`).

> Regra mestra do projeto: o domínio **não depende de infra**. Por isso o teste de
> domínio roda em milissegundos, sem banco e sem API — é onde mora o maior valor.

## Quando usar
Implementar/alterar: serviço de domínio (`AverageCostCalculator`,
`RealizedProfitCalculator`, `PositionService`, `PortfolioConsolidationService`),
Value Object (`Money`, `Quantity`, `Ticker`, `Percentage`), invariante de
agregado, caso de uso da aplicação, validação de DTO, ou endpoint. Também quando
pedirem cobertura, "teste antes", ou conferência contra a planilha.

## Quando NÃO usar
Frontend React/TS → **tdd-react**. Modelagem de schema/EF Core → **ef-core-data-architect**.
Desenho de blocos DDD do zero → **ddd-implementation**. Auditoria de camadas/SOLID
→ **clean-architecture-guardian**.

---

## 1. O ciclo: RED → GREEN → REFACTOR (a disciplina inegociável)

Trabalhe **um teste de cada vez**. Nunca escreva uma bateria de testes e só depois
o código ("horizontal slicing") — isso acopla os testes a um comportamento
imaginado e produz suíte frágil. O ritmo:

1. **RED — tracer bullet.** Escreva **um** teste que descreve o próximo
   comportamento observável e veja-o **falhar** (`dotnet test`). Falhar prova que o
   teste exercita o que você acha que exercita. Se ele passa de primeira, ele é
   inútil ou o comportamento já existe.
2. **GREEN — o mínimo.** Escreva só o código de produção suficiente para passar.
   Resista a generalizar antes da hora.
3. **REFACTOR — só no verde.** Com a suíte verde, melhore nomes/estrutura sem mudar
   comportamento. Rode os testes de novo.
4. Repita, somando **um** caso por vez (feliz → bordas → erros).

As três leis (Uncle Bob), como guarda-corpo: não escreva código de produção a não
ser para passar um teste que falha; escreva só teste suficiente para falhar;
escreva só código suficiente para passar.

Comandos:
```bash
dotnet test                                   # toda a suíte
dotnet test backend/tests/Investimentos.Domain.Tests   # só o domínio (rápido)
dotnet test --filter "FullyQualifiedName~AverageCost"  # um alvo
```

## 2. Onde o teste vive (pirâmide → projetos de teste)

A base larga é de testes de domínio rápidos; o topo, poucos testes de integração.

| Camada do teste | Projeto | O que cobre | Estilo |
|---|---|---|---|
| **Domínio (a MAIORIA)** | `Investimentos.Domain.Tests` | cálculos puros e invariantes de agregado/VO | **output-based** / state-based |
| Aplicação | `Investimentos.Application.Tests` | casos de uso, orquestração, portas mockadas | state/communication |
| **API (poucos)** | `Investimentos.Api.Tests` | endpoints ponta-a-ponta com `WebApplicationFactory` + SQLite in-memory | integração |

Decida pela natureza do que você implementa: é cálculo/invariante? Domínio. É
orquestração de caso de uso com uma porta externa? Aplicação (mocke a porta). É o
contrato HTTP/serialização/status? Api (integração). **Na dúvida, empurre para
baixo** — o teste mais barato e estável que ainda prova o comportamento.

## 3. Regras de ouro (aplicam quase sempre)

- **AAA com linha em branco** separando Arrange/Act/Assert. **Sem lógica no teste**
  (`if`/`for`/aritmética): o valor esperado é um **literal pré-calculado**, para o
  teste nunca compartilhar um bug com a produção.
- **Um comportamento por teste** (não literalmente um `Should()`, mas uma ideia).
- **Estilo output-based para os cálculos**: função pura sobre Value Objects,
  chama e assere o retorno. É o estilo de maior qualidade — prefira-o para
  preço médio / lucro / posição.
- **Mocke só dependências out-of-process.** Só `IQuoteProvider` (adaptador brapi)
  é mockado. **Nunca** mocke domínio, Value Objects ou colaboradores in-process —
  use os objetos reais. Over-mocking destrói a resistência a refatoração.
- **Nome do teste**: convenção do projeto `Metodo_Cenario_ResultadoEsperado`, em
  **inglês** (é código). Cada teste de cálculo **cita a `RN-xx`** num comentário
  (origem da regra). Veja a alternativa comportamental do Khorikov em
  [references/principles.md](references/principles.md).
- **Asserções com AwesomeAssertions** (`using AwesomeAssertions;`) — fork gratuito
  Apache-2.0 do FluentAssertions v7/8, API idêntica. **Não** use FluentAssertions v8
  (licença comercial). Detalhe em [references/principles.md](references/principles.md).

## 4. Dinheiro: as regras que mais quebram

Cálculo financeiro errado é o pior bug deste sistema. Trate dinheiro com rigor:

- **`decimal` sempre, nunca `float`/`double`.** Persistência via `HasPrecision`
  (valores 18,2; preços/qtd 18,6).
- **Arredondamento é explícito.** `Math.Round`/`decimal.Round` usam *banker's
  rounding* (meio-para-par) por padrão: `2.345 → 2.34`. Se a regra de negócio for
  "meio para cima", passe `MidpointRounding.AwayFromZero` **explicitamente** e
  pinne isso num teste citando a `RN-xx`.
- **Regressão vs planilha = tolerância de centavos.** Para o cenário de referência
  conferido contra o Excel, asseri com `Should().BeApproximately(expected, 0.01m)`
  (absorve arredondamento acumulado), não igualdade exata.
- **Agregações no domínio, não em SQL.** SQLite grava decimal como TEXT; somar/
  ordenar dinheiro acontece **em memória no domínio**. Nunca dependa de agregação
  decimal do provider.
- **Divisão por zero (qtd 0)** vira erro de domínio tratado, **nunca** exceção crua.

## 5. Exemplo mínimo (1 teste de cálculo — o padrão a imitar)

```csharp
using AwesomeAssertions;
using Xunit;

namespace Investimentos.Domain.Tests.Pricing;

public class AverageCostCalculatorTests
{
    // RN-02 / RN-08 — preço médio = média ponderada do volume pela quantidade.
    [Fact]
    public void Average_TwoBuysAtDifferentPrices_ReturnsWeightedAverage()
    {
        // Arrange — duas compras: 100 @ 10,00 e 50 @ 13,00 (esperado como literal)
        var buys = new[]
        {
            Operation.Buy(quantity: 100m, grossAmount: 1_000.00m),
            Operation.Buy(quantity:  50m, grossAmount:   650.00m),
        };
        var sut = new AverageCostCalculator();

        // Act
        Money averagePrice = sut.Average(buys);

        // Assert — (1000 + 650) / (100 + 50) = 11,00 exato
        averagePrice.Amount.Should().Be(11.00m);
    }
}
```

Note: RED primeiro (a classe `AverageCostCalculator` ainda não existe ou retorna
algo diferente → o teste falha), depois o mínimo para o verde, depois refatore.
Templates completos (`[Theory]` de arredondamento, Value Object, builder de massa,
mock de `IQuoteProvider`, integração de API) em
[references/templates.md](references/templates.md).

## 6. Checklist de casos de borda (obrigatórios — do plano-de-testes)

Antes de dar um cálculo por pronto, garanta um teste para cada borda aplicável:

- [ ] Divisão por zero (qtd 0) → erro tratado, nunca exceção crua.
- [ ] Venda sem posição; venda **maior** que a posição.
- [ ] Venda parcial vs venda total (lucro e posição corretos).
- [ ] Provento antes da primeira compra; bonificação com `Amount = 0` (soma qtd, não R$).
- [ ] Cotação ausente/desatualizada → **fallback** ao último preço (não quebra).
- [ ] Arredondamento monetário (modo explícito) e tolerância de centavos vs planilha.
- [ ] Datas iguais / múltiplas operações no mesmo dia → ordenação **determinística**.
- [ ] Status do ativo: posição zerada → `Vendido` (RN-10).

## Onde aprofundar (references — leia sob demanda)

- [references/principles.md](references/principles.md) — 4 pilares e os 3 estilos de
  teste (Khorikov), política de mock, convenção de nomes (e a alternativa
  comportamental), e a nota de licenciamento AwesomeAssertions/FluentAssertions.
- [references/templates.md](references/templates.md) — templates prontos: cálculo,
  `[Theory]`+`[InlineData]` de arredondamento, teste de Value Object, builder de
  massa de teste, mock de porta `IQuoteProvider`.
- [references/integration-and-fixtures.md](references/integration-and-fixtures.md) —
  esqueleto `WebApplicationFactory<Program>` + SQLite `:memory:`, `IClassFixture`,
  `IAsyncLifetime`, e override de DI trocando o `IQuoteProvider` real por um stub.

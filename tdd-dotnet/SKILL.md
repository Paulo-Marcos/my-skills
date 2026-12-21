---
name: tdd-dotnet
description: >-
  Dirige implementação test-first (TDD red-green-refactor) em backends .NET / C#
  — domínio, aplicação e API em Clean Architecture + DDD tático leve. Escreve o
  teste que FALHA antes do código, garante que cálculos de domínio (inclusive
  financeiros, ao centavo, contra um oráculo de referência) estejam corretos,
  organiza os testes na pirâmide (xUnit + AwesomeAssertions + NSubstitute) e cobre
  os casos de borda certos. Use SEMPRE que for implementar ou alterar um cálculo de
  domínio, serviço de domínio, Value Object, caso de uso, validação ou endpoint num
  backend .NET — mesmo que o usuário não diga "TDD" ou "teste" — e quando pedirem
  "escreva o teste antes", "cubra isso", "garanta que está testado e seguro",
  "test-first", "o cálculo tem que bater" ou "teste de integração da API".
  NÃO use para testes de frontend React/TS (use tdd-react).
---

# tdd-dotnet — TDD no backend .NET/C#

Esta skill **conduz** a implementação test-first no backend. Ela não descreve TDD:
ela decide o que testar primeiro, onde o teste mora, como nomeá-lo, e produz o
teste que falha **antes** do código de produção. Em sistemas com regras de cálculo
(dinheiro, estoque, prazos), o coração do valor são os **cálculos do domínio** —
muitas vezes eles substituem uma planilha ou um sistema legado e precisam bater
**ao centavo** com essa referência. Se o projeto tem um plano de testes ou
especificação, leia-o antes e siga-o.

> Regra mestra: o domínio **não depende de infra**. Por isso o teste de domínio
> roda em milissegundos, sem banco e sem API — é onde mora o maior valor.

Os exemplos abaixo usam um domínio de carteira de ativos (preço médio, lucro
realizado, cotação) porque ele concentra as armadilhas de dinheiro. Troque os
tipos pelos do seu domínio; o método é o mesmo.

## Quando usar
Implementar/alterar: serviço de domínio (ex.: `AverageCostCalculator`,
`RealizedProfitCalculator`, `PositionService`), Value Object (`Money`, `Quantity`,
`Ticker`, `Percentage`), invariante de agregado, caso de uso da aplicação,
validação de DTO, ou endpoint. Também quando pedirem cobertura, "teste antes", ou
conferência contra a referência (planilha, sistema legado).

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
dotnet test                                        # toda a suíte
dotnet test tests/<App>.Domain.Tests               # só o domínio (rápido)
dotnet test --filter "FullyQualifiedName~AverageCost"  # um alvo
```

## 2. Onde o teste vive (pirâmide → projetos de teste)

A base larga é de testes de domínio rápidos; o topo, poucos testes de integração.

| Camada do teste | Projeto | O que cobre | Estilo |
|---|---|---|---|
| **Domínio (a MAIORIA)** | `<App>.Domain.Tests` | cálculos puros e invariantes de agregado/VO | **output-based** / state-based |
| Aplicação | `<App>.Application.Tests` | casos de uso, orquestração, portas mockadas | state/communication |
| **API (poucos)** | `<App>.Api.Tests` | endpoints ponta-a-ponta com `WebApplicationFactory` + SQLite in-memory | integração |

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
  chama e assere o retorno. É o estilo de maior qualidade — prefira-o para todo
  cálculo de domínio.
- **Mocke só dependências out-of-process** (ex.: a porta de cotações
  `IQuoteProvider`, um cliente HTTP externo, um gateway de e-mail). **Nunca** mocke
  domínio, Value Objects ou colaboradores in-process — use os objetos reais.
  Over-mocking destrói a resistência a refatoração.
- **Nome do teste**: se o projeto já tem convenção, siga-a. O padrão sugerido é
  `Metodo_Cenario_ResultadoEsperado`, em **inglês** (é código). Se o projeto cataloga
  regras de negócio (ex.: `RN-xx`), cada teste de cálculo **cita a regra** num
  comentário (origem da regra). Veja a alternativa comportamental do Khorikov em
  [references/principles.md](references/principles.md).
- **Asserções com AwesomeAssertions** (`using AwesomeAssertions;`) — fork gratuito
  Apache-2.0 do FluentAssertions v7/8, API idêntica. **Não** use FluentAssertions v8
  (licença comercial). Detalhe em [references/principles.md](references/principles.md).

## 4. Dinheiro: as regras que mais quebram

Cálculo financeiro errado é o pior tipo de bug. Trate dinheiro com rigor:

- **`decimal` sempre, nunca `float`/`double`.** Persistência via `HasPrecision`
  (ex.: valores 18,2; preços/qtd 18,6).
- **Arredondamento é explícito.** `Math.Round`/`decimal.Round` usam *banker's
  rounding* (meio-para-par) por padrão: `2.345 → 2.34`. Se a regra de negócio for
  "meio para cima", passe `MidpointRounding.AwayFromZero` **explicitamente** e
  pinne isso num teste citando a regra de origem.
- **Regressão vs referência = tolerância de centavos.** Para o cenário de
  referência conferido contra a planilha ou o sistema legado, asseri com
  `Should().BeApproximately(expected, 0.01m)` (absorve arredondamento acumulado),
  não igualdade exata.
- **Agregações no domínio, não em SQL**, quando o provider não tem decimal nativo.
  O SQLite grava decimal como TEXT; somar/ordenar dinheiro acontece **em memória no
  domínio**. Nunca dependa de agregação decimal de um provider que não a garante.
- **Divisão por zero (qtd 0)** vira erro de domínio tratado, **nunca** exceção crua.

## 5. Exemplo mínimo (1 teste de cálculo — o padrão a imitar)

```csharp
using AwesomeAssertions;
using Xunit;

namespace App.Domain.Tests.Pricing;

public class AverageCostCalculatorTests
{
    // RN-xx — preço médio = média ponderada do volume pela quantidade.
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
mock de porta externa, integração de API) em
[references/templates.md](references/templates.md).

## 6. Checklist de casos de borda

Antes de dar um cálculo por pronto, garanta um teste para cada borda aplicável.

Gerais:

- [ ] Divisão por zero (qtd 0) → erro tratado, nunca exceção crua.
- [ ] Coleção vazia, valor zero, valor negativo onde não faz sentido.
- [ ] Arredondamento monetário (modo explícito) e tolerância de centavos vs referência.
- [ ] Datas iguais / múltiplas operações no mesmo dia → ordenação **determinística**.
- [ ] Dependência externa ausente/desatualizada → **fallback** definido (não quebra).
- [ ] Transição de estado no limite (ex.: saldo chega a zero → status muda).

No exemplo de carteira de ativos, isso vira:

- [ ] Venda sem posição; venda **maior** que a posição.
- [ ] Venda parcial vs venda total (lucro e posição corretos).
- [ ] Provento antes da primeira compra; bonificação com `Amount = 0` (soma qtd, não valor).
- [ ] Cotação ausente/desatualizada → fallback ao último preço.
- [ ] Posição zerada → status do ativo muda para "vendido".

## Onde aprofundar (references — leia sob demanda)

- [references/principles.md](references/principles.md) — 4 pilares e os 3 estilos de
  teste (Khorikov), política de mock, convenção de nomes (e a alternativa
  comportamental), e a nota de licenciamento AwesomeAssertions/FluentAssertions.
- [references/templates.md](references/templates.md) — templates prontos: cálculo,
  `[Theory]`+`[InlineData]` de arredondamento, teste de Value Object, builder de
  massa de teste, mock de porta out-of-process (`IQuoteProvider`).
- [references/integration-and-fixtures.md](references/integration-and-fixtures.md) —
  esqueleto `WebApplicationFactory<Program>` + SQLite `:memory:`, `IClassFixture`,
  `IAsyncLifetime`, e override de DI trocando a porta externa real por um stub.

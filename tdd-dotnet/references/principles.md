# Princípios — por que os testes do backend são assim

Aprofundamento do que o SKILL.md aplica. Baseado em Khorikov (*Unit Testing:
Principles, Practices, and Patterns*) e adaptado a domínios com cálculo financeiro.

## Índice
- [Os 4 pilares de um bom teste](#os-4-pilares-de-um-bom-teste)
- [Os 3 estilos de teste (e qual usar)](#os-3-estilos-de-teste-e-qual-usar)
- [Política de mock: só out-of-process](#política-de-mock-só-out-of-process)
- [Convenção de nomes (e a alternativa comportamental)](#convenção-de-nomes-e-a-alternativa-comportamental)
- [Licenciamento: AwesomeAssertions vs FluentAssertions](#licenciamento-awesomeassertions-vs-fluentassertions)

## Os 4 pilares de um bom teste

Todo teste é uma negociação entre quatro propriedades. Um bom teste maximiza as
duas primeiras:

1. **Proteção contra regressão** — o teste pega bug real. É a razão de existir do
   teste. Cresce com a quantidade de código de produção *significativo* exercitado.
2. **Resistência a refatoração** — o teste **não** quebra quando você muda o
   *como* sem mudar o *quê* (comportamento). Falsos positivos (teste vermelho com
   comportamento certo) corroem a confiança na suíte tanto quanto bugs não pegos.
   Consegue-se testando **comportamento observável pela interface pública**, não
   detalhes internos.
3. **Feedback rápido** — roda em milissegundos. Por isso o domínio é testado sem
   banco/API.
4. **Manutenibilidade** — legível e barato de mudar.

Trade-off central: proteção e resistência puxam em direções opostas, e a alavanca
que melhora as duas ao mesmo tempo é **testar comportamento, não implementação**.
Não dá para maximizar feedback e proteção juntos (testes de integração protegem
mais mas são lentos) — daí a **pirâmide**: muitos testes de domínio rápidos, poucos
de integração.

## Os 3 estilos de teste (e qual usar)

Ranqueados por qualidade (resistência a refatoração):

- **Output-based** *(o melhor — use para os cálculos)*. Chama uma função pura e
  assere o **retorno**. Só é possível com código sem efeito colateral. Cálculos de
  domínio (no exemplo: preço médio, lucro realizado, posição) **devem** ser funções
  puras sobre Value Objects — daí este estilo se aplica diretamente. Zero acoplamento a internals.
- **State-based** *(segundo melhor)*. Executa uma operação e assere o **estado
  resultante** do objeto. Use para agregados que mudam de estado (ex.: uma
  `Position` depois de aplicar uma operação).
- **Communication-based** *(use com parcimônia)*. Assere **interações** via mocks.
  Só na fronteira out-of-process (ex.: confirmar que o `IQuoteProvider` foi
  chamado e o fallback acionou). Comunicação demais = teste acoplado à
  implementação = frágil.

Regra prática: empurre a lógica para funções puras de domínio para poder usar
output-based. Se um cálculo "exige" mock para ser testado, quase sempre é sinal de
que ele deveria ser uma função pura recebendo dados, não buscando dados.

## Política de mock: só out-of-process

**Mocke apenas dependências que saem do processo.** No exemplo, isso é
essencialmente o `IQuoteProvider` (adaptador de um provedor de cotações — rede). Tudo o mais —
Value Objects, serviços de domínio, agregados, colaboradores in-process — entra
no teste como **objeto real**.

Por quê: cada mock substitui comportamento real por uma suposição. Mockar
colaboradores in-process acopla o teste à estrutura interna e mata a resistência a
refatoração (pilar 2). O próprio NSubstitute recomenda preferir um colaborador
real a um substituto quando o comportamento não é trivial.

```csharp
// OK — porta out-of-process
var quotes = Substitute.For<IQuoteProvider>();
quotes.GetLatestAsync(ticker).Returns(new Quote(/* ... */));

// NÃO faça — mockar domínio destrói a resistência a refatoração
var calc = Substitute.For<AverageCostCalculator>();   // ❌ use o real
```

## Convenção de nomes (e a alternativa comportamental)

**Padrão sugerido** (salvo se o projeto já definir outro, no plano de testes ou nas
instruções do agente): `Metodo_Cenario_ResultadoEsperado`, em **inglês** (é código),
com a regra de negócio de origem (ex.: `RN-xx`) citada no comentário do teste. Ex.:
`Average_TwoBuysAtDifferentPrices_ReturnsWeightedAverage`. **Honre a convenção do
projeto** — o projeto manda.

**Alternativa documentada (Khorikov).** Khorikov argumenta que `Metodo_Cenario_
ResultadoEsperado` acopla o nome ao código e foca no *como*. A alternativa é nomear
em frase comum descrevendo o **comportamento** ao especialista de domínio, sem o
nome do método: `Weighted_average_cost_after_two_buys_at_different_prices`. É uma
escolha de estilo válida; se um dia o projeto quiser revisar a convenção, registre
a decisão (ADR ou registro de decisões do projeto) e atualize as instruções do
agente (`CLAUDE.md`/`AGENTS.md`). Até lá, siga o padrão do projeto. (Fonte: <https://enterprisecraftsmanship.com/posts/you-naming-tests-wrong/>)

Em ambos os casos vale: **sem lógica no nome nem no corpo**, AAA, e valor esperado
como literal.

## Licenciamento: AwesomeAssertions vs FluentAssertions

O **FluentAssertions v8 (jan/2025) passou a exigir licença comercial paga**
(~US$130/dev/ano) para uso comercial. Recomendação: usar **AwesomeAssertions**
— fork comunitário **Apache-2.0**, gratuito, API praticamente idêntica.

- Pacote NuGet: `AwesomeAssertions` (v9.x).
- Namespace: `using AwesomeAssertions;` (note: **não** é `FluentAssertions`).
- Migração a partir de FluentAssertions: trocar o pacote + find-replace
  `using FluentAssertions` → `using AwesomeAssertions`. A sintaxe (`Should()`,
  `BeApproximately`, `Throw<T>`, `BeEquivalentTo`) é a mesma.

Alternativas livres, se algum dia quiser trocar: fixar **FluentAssertions 7.x**
(última Apache-2.0) ou **Shouldly** (sintaxe diferente). Registre a escolha como
decisão se mudar. (Fontes: <https://www.infoq.com/news/2025/01/fluent-assertions-v8-license/>,
<https://github.com/AwesomeAssertions/AwesomeAssertions>)

### Idiomas úteis de AwesomeAssertions para dinheiro
```csharp
result.Amount.Should().Be(11.00m);                       // igualdade exata
total.Amount.Should().BeApproximately(1_650.00m, 0.01m); // tolerância de centavos
profit.Amount.Should().BePositive();                     // sinal
position.Should().BeNegative();                          // prejuízo
act.Should().Throw<DomainException>().WithMessage("*posição*"); // exceção
result.Should().BeEquivalentTo(expected, o => o
    .Using<decimal>(c => c.Subject.Should().BeApproximately(c.Expectation, 0.01m))
    .WhenTypeIs<decimal>());                              // objeto-resultado com tolerância por campo
```

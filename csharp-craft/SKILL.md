---
name: csharp-craft
description: >-
  Especialista de craft em C#/.NET (C# 12/13, .NET 9): escreve, tipa, otimiza e
  blinda código C# idiomático e testável, adaptando-se à arquitetura já escolhida.
  Use SEMPRE que for implementar, refatorar, tipar ou revisar código C#/.NET —
  escolher tipos e assinaturas (record vs struct vs class, nullable reference
  types, value objects, tornar estados ilegais irrepresentáveis pelo compilador,
  Result em vez de exceção), corrigir performance de código (async/await,
  alocação, Span, LINQ em memória, ValueTask), ou endurecer a segurança da
  aplicação (validação e DTOs, secrets/Options, fronteira de dono no código,
  injeção, deserialização, ProblemDetails). Dispara mesmo sem as palavras "C#" ou
  ".NET" — basta o contexto ser código C#: "como tipo isso", "essa classe está
  anêmica", "isso aloca demais", "como valido esse input com segurança". NÃO use
  para decidir stack/arquitetura (use proposal-architect), posicionar building
  blocks de DDD nas camadas (use ddd-implementation), revisar camadas/SOLID/design
  pattern (use clean-architecture-guardian), modelar banco / Fluent API /
  migrations / índices / performance de consulta EF Core (use
  ef-core-data-architect), nem escrever os testes em si (use tdd-dotnet) — esta
  skill preenche a profundidade idiomática de C#/.NET de aplicação e domínio que
  as outras não cobrem, e entrega código pronto e testável para o tdd-dotnet.
---

# C# Craft

Transforme intenção em **código C#/.NET idiomático, corretamente tipado,
performático e seguro — e seus testes** — adaptando o idioma da linguagem à
arquitetura que já foi escolhida (em camadas, Clean/Hexagonal, DDD tático). Esta
skill é opinativa: ela **decide** o tipo, a assinatura e a abordagem, **dirige**
os passos com código real e **produz saída verificável** (compila, é testada).
Quando o projeto já tem convenções, siga-as e deixe a skill preencher as lacunas.

> **O princípio que organiza tudo: correção pelo tipo.** Antes de qualquer teste
> rodar, o **compilador** é sua primeira linha de defesa. Modele os tipos de modo
> que um estado inválido **não compile** — assim a classe de bugs deixa de existir
> em vez de ser caçada depois. Cada decisão abaixo é uma instância disso.

A profundidade (código, catálogos, snippets) está nos reference files — o SKILL.md
é o **mapa de decisão + roteador**. Leia o arquivo certo ao agir:

- **Tipar / desenhar tipos (NRT, record vs struct vs class, estados ilegais, value
  objects, recursos modernos)** → [references/typing.md](references/typing.md) — *núcleo*
- **Performance de código (async, alocação/Span, LINQ em memória, coleções, medir)**
  → [references/performance.md](references/performance.md) — *núcleo*
- **Segurança da aplicação (validação/DTOs, secrets, fronteira de dono, injeção,
  deserialização)** → [references/security.md](references/security.md) — *núcleo*

Os **testes em si** não são desta skill — quem escreve o teste (red-green-refactor,
xUnit, regressão contra a planilha) é **tdd-dotnet**. Aqui o trabalho é entregar
**código testável**: lógica determinística, dependências atrás de interface, sem
estado global escondido — para o tdd-dotnet conseguir testar sem ginástica.

## Onde esta skill começa e termina (hand-off)

Esta skill é o **craft da linguagem/plataforma**. Ela **não** decide arquitetura
nem desenha o banco — para isso, passe a bola. Saber o limite é o que evita
sobreposição e mantém cada skill afiada.

| Pergunta do usuário | Skill certa |
|---|---|
| "Que stack / banco / arquitetura uso? Monólito ou microsserviços?" | **proposal-architect** |
| "Onde fica o aggregate / VO / repository? Que building block DDD usar?" | **ddd-implementation** |
| "Esse código respeita as camadas / SOLID? Qual design pattern? Isso é over?" | **clean-architecture-guardian** |
| "Esse nome está bom? Essa função faz demais? Que refactoring aplico nesse smell?" | **clean-code-review** |
| "Como modelo a tabela, mapeio no Fluent API, faço a migration, indexo, otimizo a *consulta* EF?" | **ef-core-data-architect** |
| "Escreve / garante o teste disso (red-green, ao centavo contra a planilha)?" | **tdd-dotnet** |
| **"Como escrevo esse C# bem-tipado, rápido e seguro — e testável?"** | **csharp-craft** (aqui) |

Pontos de costura recorrentes, resolvidos sempre para o mesmo lado:
- **Value Object** — *o tipo C#* (forma, invariantes, igualdade) é aqui
  ([typing.md](references/typing.md)); *como ele mapeia para colunas* (`OwnsOne`
  vs `HasConversion`, `HasPrecision`) é **ef-core-data-architect**.
- **Performance de consulta** (N+1, `AsNoTracking`, projeção, split query) é
  **ef-core-data-architect**. Performance de **código em memória** (async, Span,
  LINQ-to-objects, alocação) é aqui ([performance.md](references/performance.md)).
- **Injeção / SQL cru** — a regra de segurança ("parametrize, nunca concatene") é
  aqui ([security.md](references/security.md)); o *desenho da consulta* é
  ef-core-data-architect.
- **"Isso é over-engineering?"** tem dois eixos. *Pattern, SRP, camada, acoplamento*
  (um Factory desnecessário, um service que faz coisa demais) é
  **clean-architecture-guardian**. *Micro-otimização de linguagem* (`Span`/
  `ValueTask`/`stackalloc` sem benchmark) e *cerimônia de tipo* (over-aplicar
  `Result`) é aqui.
- **"Esse código está limpo?"** — *legibilidade, nome, tamanho de função, smell,
  refactoring nomeado* (agnóstico de linguagem, citando Martin/Fowler) é
  **clean-code-review**. *Qual recurso idiomático de C# usar* (record vs struct,
  pattern matching, `required`, NRT) é aqui. Regra prática: se o conselho vale
  igual em Java/TS, é clean-code-review; se é específico do compilador/runtime
  C#/.NET, é csharp-craft.

## A régua transversal: right-sizing (over vs. necessário)

O usuário pediu uma skill que saiba **quando algo é over-engineering e quando exige
atenção**. Esse julgamento é transversal — vale para tipo, performance e segurança.
A ordem é sempre:

> **Correção → Clareza → Medir → Otimizar o gargalo nomeado.**

- **Comece pelo código claro, correto e que aloca.** É o default honesto, inclusive
  num MVP (single-user, SQLite, dados modestos).
- **Suba de complexidade só com gatilho.** `Span`/`ValueTask`/`stackalloc`/compiled
  queries/`Frozen*` são a **exceção que um benchmark ou profiler justifica**, não o
  ponto de partida. Pular direto para eles sem um número é, ele próprio, o
  anti-padrão.
- **Mas não confunda right-sizing com descuido.** Correção pelo tipo, validação no
  boundary e a fronteira de dono **não são "otimização"** — são baseline. Nunca os
  adie "para depois". O barato de adiar é a performance especulativa; o caro de
  adiar é a segurança e a corretude.

Em cada reference, a seção *"quando é over-engineering"* nomeia explicitamente o
exagero — use-a para defender a decisão em uma linha.

## Decisão de tipo (decida — não descreva)

Escolha pela **intenção de domínio e identidade**, não pelo tamanho em bytes. O
"como" de cada linha está em [typing.md](references/typing.md).

| Você precisa de… | Use | Por quê |
|---|---|---|
| Retorno múltiplo descartável, local | `tuple` `(x, y)` | Sem nomear um tipo para algo efêmero |
| Dado imutável definido pelos **valores** (DTO, evento, read model) | `record class` | Igualdade por valor, `with`, `ToString` de graça |
| Value object **pequeno** (poucos campos primitivos, cópia barata) | `readonly record struct` | Sem alocação no heap, igualdade por valor, imutável |
| Estado **mutável**, comportamento ou **identidade** (entidade, serviço) | `class` | Identidade ≠ valores; ciclo de vida |
| "Um de N" finito (union pobre) | `abstract record` + casos `sealed` | Hierarquia fechada + `switch` exaustivo |
| Capacidade compartilhada entre tipos não relacionados | `interface` | Contrato sem herança |

E a regra-mãe, acima da tabela: **torne estados ilegais irrepresentáveis** — ctor
privado + factory estática que retorna `Result<T>`, `required` para presença,
`init` para congelar após construção, tipos-fortes para IDs. Se um valor inválido
*não pode existir*, você não precisa checá-lo em todo lugar.

## Gatilhos: cheiros que mandam você agir

- **Nullable desligado** ou `!` espalhado → ligue NRT no projeto; troque cada `!`
  por checagem, `??`, ou um atributo (`NotNullWhen`). Cada `!` é um ponto que o
  compilador parou de proteger. → [typing.md](references/typing.md)
- **Primitivo carregando significado** (`string ticker`, `Guid` de cliente
  validado em N lugares) → vire value object / strongly-typed ID. → typing.md
- **Entidade só com get/set, regra fora dela** (anêmica) → o comportamento e a
  invariante vão para o tipo; mas *posicionar* isso nas camadas é
  **ddd-implementation**.
- **`float`/`double` para dinheiro** → `decimal`. (E o `HasPrecision` no mapa é
  **ef-core-data-architect**.) → security.md / typing.md
- **`async void`, `.Result`/`.Wait()`, método sem `CancellationToken`** → assinatura
  assíncrona honesta, async-all-the-way. → [performance.md](references/performance.md)
- **HTTP/DTO bindado direto na entidade** (over-posting) → DTO de request como
  allow-list; servidor seta os campos que ele controla. → [security.md](references/security.md)
- **SQL montado por concatenação** → parametrize (`FromSqlInterpolated`); ou, melhor,
  fique no LINQ. → security.md
- **Query buscando registro só por id, sem o dono** → funda o `OwnerId` no predicado.
  → security.md
- **Otimização sem medição** (`Span`, `ValueTask`, loop no lugar de LINQ "por
  performance") em caminho frio → reverta para o código claro até um profiler pedir.
  → performance.md

## Fluxo: escrever ou refatorar uma unidade de código

1. **Tipe o domínio primeiro.** Modele os tipos para que o estado ilegal não
   compile (value objects, `required`, hierarquia fechada, factory + `Result`).
   Esta é a maior alavanca. → typing.md
2. **Escreva assinaturas honestas.** O retorno diz como pode falhar (`Result<T>`
   para falha esperada; exceção só para o genuinamente inesperado); o nullable diz
   o que é opcional; todo método I/O recebe `CancellationToken`. → typing.md / performance.md
3. **Valide no boundary.** Input externo entra por um DTO validado, nunca direto na
   entidade; a entidade revalida suas próprias invariantes. → security.md
4. **Aplique a segurança baseline.** Secrets fora do código, fronteira de dono na
   query, sem logar dado sensível, sem SQL concatenado. → security.md
5. **Só então pense em performance — e só se medido.** Código claro por default;
   `Span`/`ValueTask`/etc. atrás de um benchmark. → performance.md
6. **Deixe testável e passe para o teste.** Lógica determinística, dependências
   atrás de interface, sem estado global — então o **tdd-dotnet** escreve o teste
   que falha primeiro (TDD), cita o `RN-xx` e confere contra a planilha ao centavo.

Não gere cerimônia que a tarefa não pede: nem todo método precisa de `Result`, nem
todo `struct` precisa ser `readonly ref`. Ajuste a cerimônia ao problema — over-
aplicar a maquinaria é, também, um anti-padrão.

## Checklist final (done verificável)

- [ ] NRT ligado; nenhum `!` sem justificativa; opcionalidade expressa no tipo.
- [ ] Estados ilegais irrepresentáveis: ctor privado + factory `Result` onde há
      invariante; `required`/`init` onde cabe.
- [ ] Nenhum primitivo carregando significado de domínio onde um value object cabe.
- [ ] Dinheiro é `decimal`, nunca `float`/`double`.
- [ ] Assinaturas honestas: `Result<T>` para falha esperada; `CancellationToken` em
      todo I/O assíncrono; sem `async void`/`.Result`.
- [ ] Input externo entra por DTO validado; entidade revalida invariante.
- [ ] Segurança baseline: secrets fora do git, fronteira de dono na query, sem
      logar valor sensível, sem SQL concatenado.
- [ ] Performance avançada (Span/ValueTask/compiled) só com benchmark que aponta o
      gargalo — caso contrário, código claro.
- [ ] Código **testável** (lógica determinística, deps atrás de interface) entregue
      ao **tdd-dotnet** — esta skill não escreve o teste, mas não o impede.
- [ ] Hand-off respeitado: arquitetura→proposal-architect, camadas DDD→
      ddd-implementation, estrutura/SOLID→clean-architecture-guardian, legibilidade→
      clean-code-review, banco/consulta→ef-core-data-architect, testes→tdd-dotnet.

## Como trabalhar (processo)

- **Decida e justifique em uma linha.** "`readonly record struct` porque é um valor
  pequeno e imutável" vale mais que um parágrafo neutro. Evite "considere usar X" —
  escolha X e diga por quê.
- **Mostre código real** (em **inglês**, como manda o projeto) e prosa/explicação em
  **português**. Snippet que compila, não pseudocódigo.
- **Respeite a fronteira das skills irmãs.** Quando o pedido cruzar para
  arquitetura, camadas DDD ou banco, faça o hand-off explícito em vez de improvisar
  o território de outra skill.
- **Na dúvida sobre regra de negócio, registre como "ponto a confirmar"**, não
  assuma — especialmente arredondamento, moeda e fronteira de dono.

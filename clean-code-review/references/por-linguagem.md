# Limiares e nomenclatura por linguagem (com a fonte certa)

A regra de craft é agnóstica; o **número** é do linter/guia. Esta tabela existe
para você **atribuir cada gate à fonte correta** — o erro mais comum é citar o
Clean Code para um limite de complexidade ciclomática (não é dele).

## Sumário
- [Heurísticas e a quem atribuir](#heurísticas-e-a-quem-atribuir)
- [C# / .NET](#c--net)
- [TypeScript / React](#typescript--react)
- [Python](#python)

## Heurísticas e a quem atribuir

| Heurística | Valor | Fonte / status |
|-----------|-------|----------------|
| Tamanho de função | "raramente 20 linhas"; pequena, depois menor | **Regra do livro** — Clean Code, Cap. 3 |
| Argumentos | ideal 0, depois 1, depois 2; evite 3; >3 justifique | **Regra do livro** — Clean Code, Cap. 3 |
| Flag booleana | evite; divida a função | **Regra** — Clean Code Cap. 3 / Fowler: Remove Flag Argument |
| Função faz uma coisa / um nível de abstração | obrigatório | **Regra** — Clean Code, Cap. 3 (Stepdown) |
| Tamanho de classe | por responsabilidades (SRP), não linhas | **Regra** — Clean Code, Cap. 10 |
| Long Parameter List | "mais de três ou quatro" | **Catálogo Fowler** (definição do smell) |
| Comprimento de linha | ~120 colunas (teto prático) | **Orientação** do livro, Cap. 5 — não é regra dura |
| Profundidade de aninhamento | rasa; use guard clauses | **Orientação** (Cap. 5) + Fowler; **cap numérico (ex.: ≤ 3) é [comunidade]** |
| Complexidade ciclomática ≤ 10 | default de linter | **[comunidade]** — McCabe (1976), NIST 235; **NÃO** é Clean Code/Fowler. Cite o linter/McCabe |
| Nomes que revelam intenção, pronunciáveis, buscáveis; classe=substantivo, método=verbo | — | **Regra** — Clean Code, Cap. 2 |
| Convenção de caixa (camel/Pascal/snake), por linguagem | — | **Guia de estilo**, não o livro — cite o guia da linguagem |

> **Diretriz:** ao cravar um gate numérico (complexidade ≤ N, aninhamento, linha,
> tamanho de arquivo), atribua ao **linter/guia** que o impõe — Martin dá direção
> ("pequena", "20 linhas", "poucos args"), não limites enforçados. Só contagem de
> argumentos e "faça uma coisa" são regras firmes do livro.

## C# / .NET

- **Nomenclatura:** *.NET Runtime / Framework Design Guidelines* — `PascalCase`
  para tipos/métodos/propriedades/constantes; `camelCase` para locais e parâmetros;
  `_camelCase` para campos privados; interface com `I` (`IQuoteProvider`); sem
  Hungarian. Async: sufixo `Async`.
  https://learn.microsoft.com/dotnet/standard/design-guidelines/naming-guidelines
- **Formatação pura → defira ao tool:** `dotnet format` + `.editorconfig`
  (analyzers da Roslyn). Não vire nitpick de espaço/ordem de `using`.
- **Smell idiomático que é de outra skill:** "tipar melhor" (record/struct/nullable,
  `Result` vs exceção), alocação/`async`, validação segura → `csharp-craft`.
  Aqui você só nomeia o smell de legibilidade (nome, tamanho, duplicação).
- **Convenção do projeto:** se o projeto fixa `decimal` para dinheiro/quantidade
  ou Value Objects para conceitos de domínio (ex.: `Money`/`Quantity`), cite a
  regra do `CLAUDE.md`/ADR como fonte.

## TypeScript / React

- **Nomenclatura:** `camelCase` para variáveis/funções/hooks (`useXxx`),
  `PascalCase` para componentes e tipos/interfaces, `UPPER_SNAKE` para constantes
  de módulo. Booleanos com prefixo `is/has/should`. Evite abreviação e `data`/`info`
  genéricos. Guias: Airbnb JS/TS Style Guide; Google TS Style Guide.
  https://google.github.io/styleguide/tsguide.html
- **Formatação pura → defira ao tool:** ESLint + Prettier. Não revise vírgula/aspas.
- **Smells de legibilidade comuns no JSX:** componente que faz demais (extrair
  componente/hook = **Extract Function**), ternário aninhado no JSX (**Decompose
  Conditional** / early return), props booleanas de controle (**Remove Flag
  Argument**), nomes de handler vagos (`onClick2`).
- **Estrutura/performance de React** (re-render, `useEffect` indevido, estado,
  data-fetching) → **delegue** a `react-frontend-engineer`. Aqui é só craft de leitura.

## Python

- **Nomenclatura:** PEP 8 — `snake_case` para funções/variáveis, `PascalCase` para
  classes, `UPPER_SNAKE` para constantes. https://peps.python.org/pep-0008/
- **Formatação pura → defira ao tool:** `black` + `ruff`/`flake8`. Comprimento de
  linha PEP 8 = 79 (ou config do projeto) — é **guia**, não Clean Code.
- Craft idêntico: nomes que revelam intenção, função pequena, sem flag args.

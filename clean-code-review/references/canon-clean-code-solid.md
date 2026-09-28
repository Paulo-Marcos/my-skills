# Cânone: Clean Code (R. C. Martin) + SOLID

Âncoras de citação. Use a forma **`Clean Code, Cap. N (Título)`** e a frase
canônica de SOLID exatamente como abaixo. Não atribua limiares numéricos ao livro
(ver [por-linguagem.md](por-linguagem.md)).

## Sumário
- [Mapa de capítulos do Clean Code](#mapa-de-capítulos-do-clean-code)
- [Capítulos de alta alavancagem (regras concretas)](#capítulos-de-alta-alavancagem)
- [SOLID — frases canônicas e autoria](#solid)
- [Fontes](#fontes)

## Mapa de capítulos do Clean Code

| Cap. | Título | Cap. | Título |
|-----|--------|-----|--------|
| 1 | Clean Code | 10 | Classes |
| 2 | Meaningful Names (Nomes) | 11 | Systems |
| 3 | Functions (Funções) | 12 | Emergence |
| 4 | Comments (Comentários) | 13 | Concurrency |
| 5 | Formatting (Formatação) | 14 | Successive Refinement |
| 6 | Objects and Data Structures | 15 | JUnit Internals |
| 7 | Error Handling (Tratamento de erro) | 16 | Refactoring SerialDate |
| 8 | Boundaries (Fronteiras) | 17 | Smells and Heuristics |
| 9 | Unit Tests | Apêndices | A: Concurrency II · C: Cross-Refs |

## Capítulos de alta alavancagem

### Cap. 2 — Meaningful Names
- **Nomes que revelam intenção** — o nome diz por que existe, o que faz, como é usado.
- **Evite desinformação e ruído** — sem Hungarian, sem `m_`, sem `accountList` se não for List.
- **Distinções significativas** — nada de `a1`/`a2`, nem ruído `Info`/`Data`/`theMessage`.
- **Pronunciáveis e buscáveis** — uma letra só em escopo minúsculo.
- **Classe = substantivo; método = verbo.**
- **Uma palavra por conceito** — escolha `get` *ou* `fetch` *ou* `retrieve`; sem trocadilhos.

### Cap. 3 — Functions
- **Pequenas.** "A primeira regra é que sejam pequenas; a segunda, menores que isso."
  (Raramente deveriam passar de ~20 linhas.)
- **Faça uma coisa.** "Funções devem fazer uma coisa. Fazê-la bem. Fazer só isso."
- **Um nível de abstração por função** (Stepdown Rule — lê-se de cima para baixo).
- **Poucos argumentos** — ideal 0, depois 1, depois 2; evite 3; >3 exige justificativa.
- **Sem flag (booleano) de argumento** — anuncia que a função faz mais de uma coisa.
- **Sem efeitos colaterais; Command-Query Separation** — ou faz, ou responde, não os dois.
- **Prefira exceções a códigos de erro; DRY.**

### Cap. 4 — Comments
- "Não comente código ruim — reescreva-o." Comentário é, no melhor caso, um mal necessário.
- **Explique-se no código**, não no comentário (extraia função/variável com bom nome).
- *Bons:* legais, informativos, explicação de intenção, aviso de consequência, TODO, doc de API pública.
- *Ruins:* redundante, enganoso, mandatado, jornal/changelog, ruído, marcador de posição,
  comentário de chave de fechamento, **código comentado** (apague), info não-local.

### Cap. 5 — Formatting
- **Abertura vertical** entre conceitos; linhas relacionadas ficam densas.
- **Distância vertical** — declare a variável perto do uso; funções dependentes próximas.
- **Metáfora do jornal** — alto nível no topo, detalhes descem.
- **Linhas curtas** (cita ~120 colunas como teto prático, não regra dura).
- **Regras do time** vencem a preferência pessoal — um estilo só.

### Cap. 7 — Error Handling
- **Exceções em vez de códigos de retorno**; escreva o `try-catch-finally` primeiro.
- **Dê contexto à exceção** (mensagem informativa; operação/intenção que falhou).
- **Não retorne `null`; não passe `null`** — prefira Special Case Object / Optional.
- **Defina exceções pela necessidade do chamador**; envolva APIs de terceiros.
- **Não misture tratamento de erro com a lógica normal** — tratar erro "é uma coisa".

### Cap. 8 — Boundaries
- **Envolva APIs de terceiros** atrás da sua interface; não espalhe o tipo de fronteira.
- **Learning tests** para fixar o comportamento da biblioteca externa.
- Dependa de algo que **você** controla na costura.

### Cap. 10 — Classes
- **Classes pequenas** — medidas por **responsabilidades**, não linhas.
- **SRP** — uma classe tem um motivo para mudar.
- **Alta coesão** — métodos e campos se sustentam como um todo; perder coesão = sinal de dividir.
- **Organize para a mudança** — dependa de abstrações (prepara DIP).

## SOLID

Cite com a frase canônica:

| Princípio | Frase canônica | Autoria |
|----------|----------------|---------|
| **SRP** | "Uma classe deve ter um, e apenas um, motivo para mudar." | R. C. Martin (2002) |
| **OCP** | "Entidades devem ser abertas para extensão, fechadas para modificação." | Bertrand Meyer (1988); forma polimórfica por Martin |
| **LSP** | "Objetos de uma superclasse devem poder ser substituídos por objetos de seus subtipos sem alterar a correção do programa." | Barbara Liskov (1987/1994) |
| **ISP** | "Clientes não devem ser forçados a depender de interfaces que não usam." | R. C. Martin |
| **DIP** | "Módulos de alto nível não devem depender de baixo nível; ambos dependem de abstrações. Abstrações não dependem de detalhes; detalhes dependem de abstrações." | R. C. Martin |

Mnemônico **SOLID** cunhado por Michael Feathers (~2004). Referência moderna:
R. C. Martin, *Clean Architecture* (2017) e *Agile Software Development* (2002).

> **Fronteira:** o **veredito estrutural** de SOLID (OCP via polimorfismo, DIP via
> portas, ISP, direção de camada) é da skill `clean-architecture-guardian`. Aqui
> cite SOLID só quando o achado for de craft (ex.: SRP numa função que faz duas
> coisas, e o conserto é um **Extract Function**).

## Fontes
- Clean Code — ToC do editor: https://www.pearson.com/en-us/subject-catalog/p/clean-code-a-handbook-of-agile-software-craftsmanship/P200000009044/9780132350884
- SOLID: https://en.wikipedia.org/wiki/SOLID

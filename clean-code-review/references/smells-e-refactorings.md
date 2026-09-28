# Catálogo: Code Smells + Refactorings (Martin Fowler) e o mapa smell → refactoring

Nomes canônicos verbatim do catálogo do Fowler (*Refactoring*, 2ª ed.). Use o nome
do **smell** para diagnosticar e o nome do **refactoring** para prescrever. Sempre
cite assim: *Fowler: <Smell> → <Refactoring>*.

## Sumário
- [Code smells (por grupo)](#code-smells-por-grupo)
- [Refactorings (os movimentos nomeados)](#refactorings-os-movimentos-nomeados)
- [Mapa smell → refactoring](#mapa-smell--refactoring)
- [Notas de precisão](#notas-de-precisão)
- [Fontes](#fontes)

## Code smells (por grupo)

### Bloaters (incham)
| Smell | Definição |
|------|-----------|
| **Long Method** | Método com linhas demais. |
| **Large Class** | Classe com campos/métodos/linhas demais. |
| **Primitive Obsession** | Primitivos no lugar de pequenos objetos; dados em strings/constantes. |
| **Long Parameter List** | Mais de três ou quatro parâmetros. |
| **Data Clumps** | Os mesmos grupos de variáveis se repetem e deveriam virar uma classe. |

### Object-Orientation Abusers
| Smell | Definição |
|------|-----------|
| **Switch Statements** | `switch` complexo ou cadeia longa de `if`. |
| **Temporary Field** | Campo que só tem valor em certas circunstâncias. |
| **Refused Bequest** | Subclasse usa só parte do que herda; hierarquia torta. |
| **Alternative Classes with Different Interfaces** | Duas classes fazem o mesmo com nomes de método diferentes. |

### Change Preventers (travam mudança)
| Smell | Definição |
|------|-----------|
| **Divergent Change** | Uma classe muda por vários motivos diferentes. |
| **Shotgun Surgery** | Uma mudança exige muitas alterações pequenas espalhadas. |
| **Parallel Inheritance Hierarchies** | Criar subclasse de uma obriga criar de outra. |

### Dispensables (dispensáveis)
| Smell | Definição |
|------|-----------|
| **Comments** | Método cheio de comentários explicativos (desodorante de código ruim). |
| **Duplicate Code** | Mesma estrutura de código em mais de um lugar. |
| **Data Class** | Só campos e getters/setters, sem comportamento. |
| **Dead Code** | Variável/parâmetro/campo/método/classe sem uso. |
| **Lazy Class** | Classe que faz pouco demais para justificar o custo. |
| **Speculative Generality** | Abstração/hook "só por precaução" para um futuro que não veio. |

### Couplers (acoplam)
| Smell | Definição |
|------|-----------|
| **Feature Envy** | Método acessa mais os dados de outro objeto que os próprios. |
| **Inappropriate Intimacy** | Uma classe usa campos/métodos internos de outra. |
| **Message Chains** | Sequência `a.b().c().d()`. |
| **Middle Man** | Classe delega quase tudo a outra — por que existe? |
| **Incomplete Library Class** | Falta recurso na lib e você não pode editá-la. |

## Refactorings (os movimentos nomeados)

### Composing Methods / functions
**Extract Function** (Extract Method) · **Inline Function** · **Extract Variable** ·
**Inline Variable** · **Change Function Declaration** (renomear/mudar params) ·
**Combine Functions into Class** · **Combine Functions into Transform** · **Split Phase**.

### Moving Features
**Move Function** · **Move Field** · **Move Statements into Function** ·
**Move Statements to Callers** · **Replace Inline Code with Function Call** ·
**Slide Statements** · **Split Loop** · **Replace Loop with Pipeline** · **Remove Dead Code**.

### Organizing Data
**Split Variable** · **Rename Field** · **Replace Derived Variable with Query** ·
**Change Reference to Value** / **Value to Reference** · **Replace Primitive with Object** ·
**Encapsulate Variable** · **Encapsulate Collection** · **Encapsulate Record**.

### Simplifying Conditional Logic
**Decompose Conditional** · **Consolidate Conditional Expression** ·
**Replace Nested Conditional with Guard Clauses** · **Replace Conditional with Polymorphism** ·
**Introduce Special Case** (Null Object) · **Introduce Assertion** · **Replace Control Flag with Break**.

### Refactoring APIs / chamadas mais simples
**Separate Query from Modifier** · **Parameterize Function** · **Remove Flag Argument** ·
**Preserve Whole Object** · **Introduce Parameter Object** · **Replace Parameter with Query** /
**Query with Parameter** · **Remove Setting Method** · **Replace Constructor with Factory Function** ·
**Replace Error Code with Exception** · **Replace Exception with Precheck**.

### Dealing with Generalization (herança)
**Pull Up Method/Field/Constructor Body** · **Push Down Method/Field** · **Extract Superclass** ·
**Extract Class** / **Inline Class** · **Replace Type Code with Subclasses** ·
**Replace Subclass with Delegate** / **Superclass with Delegate** · **Collapse Hierarchy** ·
**Hide Delegate** / **Remove Middle Man** · **Substitute Algorithm** · **Replace Magic Literal**.

## Mapa smell → refactoring

| Code Smell | Refactoring(s) típico(s) |
|-----------|--------------------------|
| **Long Method** | Extract Function; Replace Temp with Query; Introduce Parameter Object / Preserve Whole Object; Decompose Conditional; Replace Nested Conditional with Guard Clauses |
| **Large Class** | Extract Class; Extract Superclass; Replace Type Code with Subclasses |
| **Long Parameter List** | Introduce Parameter Object; Preserve Whole Object; Replace Parameter with Query; Remove Flag Argument |
| **Duplicated Code** | Extract Function; Pull Up Method/Field; Substitute Algorithm; Slide Statements (juntar antes) |
| **Feature Envy** | Move Function; Extract Function (depois Move); Move Field |
| **Primitive Obsession** | Replace Primitive with Object; Introduce Parameter Object; Replace Type Code with Subclasses; Encapsulate Record |
| **Data Clumps** | Extract Class; Introduce Parameter Object; Preserve Whole Object |
| **Switch Statements** | Replace Conditional with Polymorphism; Replace Type Code with Subclasses; Introduce Special Case |
| **Shotgun Surgery** | Move Function; Move Field; Combine Functions into Class; Inline Class |
| **Divergent Change** | Split Phase; Extract Class; Move Function |
| **Comments (desodorante)** | Extract Function (nome revela intenção); Change Function Declaration (rename); Introduce Assertion; ou apague |
| **Dead Code / Lazy Class / Speculative Generality** | Remove Dead Code; Inline Class; Collapse Hierarchy |
| **Message Chains** | Hide Delegate; Extract Function + Move Function |
| **Nested Conditionals** | Replace Nested Conditional with Guard Clauses; Decompose Conditional |

## Notas de precisão
1. O catálogo **online** do Fowler é **alfabético**; os grupos acima são a estrutura de
   capítulos da 2ª ed. (estrutura didática) — cite como Fowler, sem afirmar que o site agrupa.
2. "Extract Function"/"Inline Function" são nomes da **2ª ed.**; a 1ª usava "Extract/Inline
   Method" — ambos válidos; prefira a forma *Function* ao citar a 2ª ed.
3. `Switch Statements` → `Replace Conditional with Polymorphism` é frequentemente um achado
   **estrutural (OCP)**: detecte aqui, mas o veredito/condução é da `clean-architecture-guardian`.

## Fontes
- Catálogo de refactorings (nomes canônicos): https://refactoring.com/catalog/
- Code smells: https://refactoring.guru/refactoring/smells
- Técnicas ilustradas: https://refactoring.guru/refactoring/techniques

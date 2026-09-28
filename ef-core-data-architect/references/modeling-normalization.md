# Modelagem & Normalização

Como projetar o modelo relacional **antes** de pensar em EF: dependências
funcionais → formas normais → especialização → relacionamentos. Foco em
reconhecer o problema e aplicar a correção.

## Índice
1. [Método: das dependências funcionais ao esquema](#1-método)
2. [Formas normais — reconhecer e corrigir](#2-formas-normais)
3. [Catálogo cheiro → correção](#3-catálogo-cheiro--correção)
4. [Desnormalização deliberada](#4-desnormalização-deliberada)
5. [Especialização (supertipo/subtipo) → TPH/TPT/TPC](#5-especialização)
6. [Dinheiro e tempo](#6-dinheiro-e-tempo)
7. [Fontes](#7-fontes)

## 1. Método

1. **Liste as dependências funcionais (FDs):** "X determina Y" (`OrderId → OrderDate`,
   `Cep → Cidade`). As FDs são exatamente o que cada forma normal testa — escreva-as
   antes de decidir em que tabela uma coluna mora.
2. **Normalize até 3NF** (ocasionalmente BCNF) para o modelo de escrita/OLTP.
3. **Decida especialização** (há subtipos? disjuntos ou sobrepostos?).
4. **Defina relacionamentos e cardinalidade** (1:1, 1:N, N:N) e as constraints.
5. **Só então** mapeie no EF ([ef-mapping.md](ef-mapping.md)).

Default: **3NF para corretude; desnormalize só com medição** ([§4](#4-desnormalização-deliberada)).

## 2. Formas normais

Mnemônico do 3NF: *"the key, the whole key, and nothing but the key."*

- **1NF — atomicidade.** Cada coluna atômica, cada linha única. **Cheiro:** lista
  separada por vírgula numa célula (`tags = "a,b,c"`), grupos repetidos
  (`phone1/phone2/phone3`). **Correção:** linhas atômicas numa tabela filha. Sem 1NF
  não dá para consultar, indexar nem constranger relacionalmente.
- **2NF — sem dependência parcial de chave composta.** Uma coluna não-chave depende de
  *parte* da chave composta. **Cheiro:** em `OrderItem(OrderId, ProductId, ProductName)`,
  `ProductName` depende só de `ProductId`. **Correção:** mova para a tabela da parte
  (`Product`).
- **3NF — sem dependência transitiva.** Não-chave depende de outra não-chave.
  **Cheiro:** `Order(..., Cep, Cidade)` com `Cep → Cidade`. **Correção:** extraia
  determinante+dependente para tabela própria e referencie por FK.
- **BCNF — todo determinante é chave candidata.** Aperta o 3NF no caso de chaves
  candidatas sobrepostas. Aplique **só** quando existir determinante não-chave; é
  edge case.
- **4NF/5NF** — raros, especialistas. Tratar como reference-tier.

## 3. Catálogo cheiro → correção

Matéria-prima da auditoria (severidade na
[audit-severity-matrix.md](audit-severity-matrix.md)).

| Cheiro | Correção | FN/tema |
|---|---|---|
| Lista CSV ou grupo repetido numa coluna | Linhas atômicas em tabela filha | 1NF |
| Não-chave depende de parte da chave composta | Mover para tabela da parte | 2NF |
| Não-chave derivável de outra não-chave, duplicada | Extrair + FK | 3NF |
| Redundância residual com chaves candidatas sobrepostas | Decompor até cada determinante ser chave | BCNF |
| Dinheiro em `float`/`double`/`real` | `decimal(p,s)` com precisão fixa | dinheiro |
| Valor multimoeda sem coluna de moeda | Guardar código da moeda ao lado do valor | dinheiro |
| Regra/unicidade só na aplicação | FK/`UNIQUE`/`CHECK` no banco | integridade |
| Cópia desnormalizada tratada como 2ª fonte da verdade | Tornar derivada (view/summary) + caminho de reconstrução | desnorm. |
| Histórico capturado sobrescrevendo a linha | Temporal table ou versionamento Type-2 | temporal |

## 4. Desnormalização deliberada

Troca **medida** de complexidade de escrita por velocidade de leitura — não é default.

- **Comece normalizado; desnormalize um acesso específico só depois de medir.**
- **Orce a amplificação de escrita:** cada cópia redundante é reescrita a cada
  mudança — custo contínuo de latência.
- **Prefira materialized view / summary table a colunas copiadas à mão:** forma
  *controlada* de desnormalizar; a base segue normalizada e você controla o refresh.
- **Trate todo valor desnormalizado como derivado, nunca 2ª fonte da verdade:** quando
  cópia e origem divergem, a origem vence; documente a derivação e ofereça reconstrução.
- No PostgreSQL, `REFRESH MATERIALIZED VIEW CONCURRENTLY` deixa leitores consultarem o
  snapshot antigo enquanto o novo constrói.

Detalhe de relatórios/dashboards em
[reporting-read-models.md](reporting-read-models.md).

## 5. Especialização

Supertipo/subtipo (generalização-especialização) tem três formas relacionais que o EF
nomeia TPH/TPT/TPC.

| Relacional | EF Core | Forma | Normalização |
|---|---|---|---|
| Single-table | **TPH** | uma tabela + coluna discriminadora; colunas de subtipo anuláveis | semi-desnormalizado |
| Class-table | **TPT** | tabela base + tabela por subtipo, join por PK/FK | normalizado |
| Concrete-table | **TPC** | uma tabela por folha concreta, repetindo colunas herdadas | desnormalizado |

Decisão (resumo; tabela completa no SKILL.md):
- **TPH é o default** — sem joins, "usually fine for most applications".
- **TPC** só quando quase toda consulta é de um único tipo-folha **e** o benchmark
  vence. Cuidado com geração de chave (sequência/identidade semeada; SQLite não faz
  chave inteira em TPC — use GUID).
- **TPT** só se um fator externo obrigar — joins tornam-no inferior em performance.
- **Subtipos disjuntos** (instância é exatamente um subtipo): discriminador (TPH) ou
  uma-folha-por-linha (TPC). **Sobrepostos** (pode ser vários): tabelas 1:1 opcionais,
  não force numa hierarquia.

## 6. Dinheiro e tempo

- **Dinheiro = `DECIMAL`/`NUMERIC` com precisão e escala fixas, nunca `FLOAT`.** Ponto
  flutuante binário não representa frações base-10 exatas. Alternativa: inteiro de
  unidades menores (centavos).
- **Guarde a moeda ao lado de qualquer valor multimoeda.** Um valor "pelado" é ambíguo.
- **Histórico:** distinga *system time* (quando a linha foi gravada) de *valid time*
  (quando o fato vale no negócio). Use temporal tables system-versioned quando
  disponível; ou versionamento Type-2 (`StartDate`/`EndDate` + `IsCurrent` + chave
  surrogate) para valid-time. Tratar bitemporal como reference-tier.

## 7. Fontes

- Normalização: https://www.mygreatlearning.com/blog/normalization-in-sql/ ·
  https://www.digitalocean.com/community/tutorials/database-normalization ·
  https://www.dataquest.io/blog/sql-normalization/ ·
  https://www.geeksforgeeks.org/dbms/difference-between-3nf-and-bcnf-in-dbms/
- Desnormalização: https://www.datacamp.com/tutorial/denormalization ·
  https://cloudrps.com/blog/database-normalization-denormalization/
- Materialized views: https://www.postgresql.org/docs/current/rules-materializedviews.html
- Especialização/EF: https://learn.microsoft.com/en-us/ef/core/modeling/inheritance ·
  https://abp.io/community/articles/inheritance-strategies-in-entity-framework-core-7-hg82tp4h
- Dinheiro: https://sqlpey.com/sql/decimal-versus-float-sql-precision/ ·
  https://cardinalby.github.io/blog/post/best-practices/storing-currency-values-data-types/
- Temporal: https://en.wikipedia.org/wiki/Temporal_database ·
  https://learn.microsoft.com/en-us/sql/relational-databases/tables/temporal-tables

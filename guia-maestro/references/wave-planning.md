# Wave planning — decompose, detect conflicts, order, present

This is Phase 1 of the Guia. Output is a **wave map** the developer approves.
No code is edited here.

## Step 1 — Decompose into demands

Break the request into the smallest single-purpose units that each deserve their
own `D-NNN`. For every demand capture:

- **Title** — short, imperative, in the developer's language (e.g. "Criar pasta `core` na camada Domain").
- **Kind** — `feature` (new capability) / `bug` (defect) / `chore` (maintenance,
  refactor, config). Most refactors are `chore`.
- **Predicted files** — the concrete paths it will touch. This is the key input to
  conflict detection; be as specific as you can.
- **Locks** — which predicted files appear in `.guia/locks/registry.yaml`.
- **Dependencies** — which other demands must finish first.
- **Isolation** — `worktree` (default whenever the demand runs alongside other Chips
  in the same wave, or could touch shared files) or `current-tree` (**only** when it
  runs alone on the tree — a single-demand wave or serialized dispatch). Decide per
  demand; when in doubt, isolate.
- **Done-criterion** — how the Chip knows it is finished (tests pass, structure in
  place, lint clean...).

## Step 2 — Detect conflicts

Two demands **conflict** if either is true:

- **File overlap** — their predicted-files sets intersect. Editing the same file
  from two parallel Chips will collide on merge.
- **Dependency** — one needs the other's output (e.g. "move files into `core`"
  depends on "create `core`").

Conflicting demands must land in **different waves**, in the right order. When two
demands overlap only slightly, prefer to **merge them into one demand** rather than
split a file across waves.

### Overlap also happens between EPICS — check it before dispatching in parallel

The same test applies one level up. Two epics/stories that touch the **same module
or file** (the classic case: two epics both editing the same rendering module)
are **not** independent, even if their titles sound unrelated. Do **not** dispatch
them as parallel Chips. Resolve it one of two ways:

- **Serialize via an explicit dependency** — make the later demand depend on the
  earlier one so the wave gate holds it back. Capture the assigned ID from the
  create output and register the edge (e.g. `guia depends add <D-later> --on
  <D-earlier>`); never assume `D-NNN` are sequential — read them back, don't guess.
- **Isolate in separate worktrees** — if they truly must run at once, give each its
  own worktree/branch, then rebase → `merge --ff-only` back one at a time. Two Chips
  editing the same file in the **shared** tree cross-contaminate commits via
  `git add -A` (SKILL Rule 6) — never do that.

## Step 3 — Group into waves

- A **wave** = all demands that are mutually independent (no overlap, no
  dependency). There is **no cap** on wave size — independence is the only filter.
- Order waves so that each wave's dependencies are satisfied by earlier waves.
- Foundational/structural demands (create folders, scaffolding, shared
  abstractions) usually form **Wave 1**; demands that build on them follow.

## Step 3.5 — Concurrency & the shared-tree trap

A wave with two or more demands means two or more Chips running **at the same time**.
If they share one working tree they will contaminate each other's commits:
`guia:finish` runs `git add -A`, so any file a sibling Chip left uncommitted is swept
into the finishing Chip's commit — under the **wrong** `D-NNN` and **without** the
`[unlock:]` marks the locked files required. This happens in practice: several
concurrent Chips on one tree end up with one demand's file inside another demand's
commit, and edits attributed to the wrong epic.

Rule: **each concurrently-dispatched Chip gets its own isolated worktree/branch**
(then rebase → ff-merge back), **or** the wave is dispatched **serialized** (one Chip
fully finished + tree clean before the next starts). Never run two Chips on the
shared tree. A single-demand wave may use the current tree.

> **No modo Épicos**, a unidade agrupada em onda é o **épico** (`E-NNN`), não a
> demanda: duas ondas de épicos seguem a mesma regra de overlap/dependência acima,
> mas comparando o conjunto agregado de arquivos previstos de CADA épico (todas as
> suas demandas filhas somadas) contra o dos outros épicos da mesma onda. Ver
> `epic-mode.md`.

## Step 4 — Present the wave map and wait

Show the developer this exact shape (in their language), then **wait for approval**:

```
# Plano de ondas — <objetivo em uma linha>

## Onda 1 — <tema> (demandas independentes)
- [chore] D-? Criar pasta `core` em cada camada
  - arquivos: <paths previstos>
  - isolamento: worktree | árvore atual
  - locks: <nenhum | arquivo (unlock:<id>)>
  - pronto quando: <critério>
- [chore] D-? <demanda 2 independente da 1>
  ...

## Onda 2 — <tema> (depende da Onda 1)
- [chore] D-? Mover código para `core`
  - depende de: Onda 1
  ...

Conflitos evitados: <par de demandas> separadas por sobreposição em <arquivo>.
Confirma este plano? (aceitar / ajustar / cancelar)
```

## Worked example — architecture refactor

Request: "adicionar pasta `core` em cada camada, criar value-objects/entities por
aggregate (Orders, Customers), mover comuns para `common`, adicionar
exceções/lint/erros padronizados, separar front e back".

A sensible wave map:

- **Onda 1 (fundação, paralela):**
  - `chore` Criar pasta `core` em API/Application/Domain/Infra (sem mover nada
    ainda) — arquivos: novas pastas + `.gitkeep`; isolamento: worktree.
  - `chore` Configurar lint + formatação determinística (tooling) — arquivos:
    config do linter/formatter, CI; isolamento: worktree; sem overlap com a de cima.
- **Onda 2 (depende da Onda 1):**
  - `chore` Mover código de cada camada para `core` (exceto `Program.cs`/arquivos
    de projeto) — depende de "criar `core`".
  - `feat` Estrutura padronizada de exceções + erros de API — depende do tooling.
- **Onda 3 (depende da Onda 2):**
  - `refactor` Criar `valueObjects`/`entities` por aggregate (Orders) — toca
    Domain/core; isolamento: worktree.
  - `refactor` Idem para Customers — independente de Orders (arquivos
    distintos) → mesma onda.
  - `refactor` Mover comuns para `common/{valueObjects,...}` — pode conflitar com
    as duas acima se mexer nos mesmos arquivos → se houver overlap, vai para Onda 4.
- **Onda 4 (estrutural, sozinha):**
  - `chore` Separar front e backend em pastas/repos distintos — toca muita coisa;
    isolamento: worktree; sozinha na onda para conflito mínimo.

Note how foundational, non-overlapping demands share a wave, and anything that
touches the same files as a sibling is pushed to a later wave.

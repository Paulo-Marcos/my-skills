# The demand synthesis gate + the Chip prompt

Phase 2 has two moving parts per demand: the **synthesis gate** (developer accepts
or cancels) and, on accept, the **Chip** (`spawn_task`) that actually does the work.

## The synthesis gate (per demand)

Before creating any Chip, present this compact synthesis in the developer's language
and **wait** for "aceitar" or "cancelar" (accept / cancel):

```
### Demanda <n> da Onda <w> — <título imperativo>
- Explicação simples: <1–3 frases, sem termos técnicos, contando o que muda do
  ponto de vista de quem usa o produto/funcionalidade, por que estamos mudando e o
  que isso melhora na prática. Nada de nome de arquivo, classe ou função aqui.>
- Tipo: feature | bug | chore
- Objetivo técnico: <uma frase: o que muda e por quê, em termos de código>
- Escopo: <o que está dentro / explicitamente fora>
- Arquivos previstos: <paths>
- Modelo sugerido: <sonnet (padrão) | opus (mudança ambígua, arquitetural ou de
  alto risco) | haiku (mecânico, repetitivo, baixo risco)> — <motivo curto>
- Riscos / locks: <nenhum | arquivo travado → [unlock:<id>]>
- Isolamento: worktree | árvore atual
- Pronto quando: <critério verificável>

Aceitar e criar o Chip, ou cancelar?
```

> Nota sobre modelo: `spawn_task` não tem parâmetro de modelo — a sugestão acima é
> informativa, para o desenvolvedor decidir se troca o modelo da sessão antes de
> aceitar o Chip. Regra prática: Sonnet é o padrão e serve para a maioria das
> features/bugs bem escopados; Opus quando a mudança é arquitetural, ambígua ou de
> alto risco de regressão (inclui, por padrão, todo Chip de Épico — ver
> `epic-mode.md`); Haiku para tarefas mecânicas e repetitivas de baixo risco
> (renomear, mover, texto).

Cancel → skip the demand, record why, move to the next. Accept → create the Chip.

## Creating the Chip — `mcp__ccd_session__spawn_task`

Fields:
- `title` — under 60 chars, imperative, starts with a verb (becomes the chip label
  and the child session title). E.g. "Criar pasta core nas camadas".
- `tldr` — 1–2 plain-language sentences of what the child will do and why (shown in
  the chip tooltip; no file paths).
- `prompt` — the **self-contained** brief below. The child has **no memory of this
  conversation** — everything it needs is in here.
- `cwd` — set **only** when the demand lives in a different repo than the current
  project; otherwise omit.

## The Chip prompt template (copy, fill, send)

```
You are implementing ONE Guia Fluxo demand end to end. You have no context from any
other conversation — everything you need is here.

## Demand
<imperative title>. <objetivo: o que muda e por quê>.

## Open the demand
Run `guia:<feature|bug|chore>` to open it, e.g.:
  guia:<kind> --context "<the synthesis objetivo+escopo, condensed>"
Note the assigned D-NNN; use it explicitly in every later guia command.

## Scope
In scope: <what to change>.
Out of scope: <what NOT to touch>. Stay strictly within the predicted files:
  <list of predicted file paths>

## Isolation
<Fill with ONE of the two blocks below, per the Phase-1 isolation decision. The
atomic-pathspec-commit rule in "Commit standard" below applies in BOTH cases as
defense-in-depth — it is NOT a substitute for worktree isolation: it stops you
from sweeping a sibling's file into YOUR commit, but it cannot stop a sibling's
own `git add -A` from sweeping YOUR uncommitted file into THEIRS. Only a
separate working directory (worktree) closes that direction.>

<If isolamento = worktree (default whenever this Chip runs concurrently with
siblings in the same wave):>
This demand runs in its OWN git worktree — do not implement on the shared main
working tree. Steps:
  1. From the main tree: `git worktree add ../wt-<D-NNN> -b guia/<D-NNN>`.
  2. Run `guia:<kind>` and all implementation INSIDE that worktree directory.
     Note: `.guia/tasks.json` is gitignored — it is local to each working tree,
     not shared via git. The task you open here will NOT appear in the main
     tree's `tasks.json`. Keep track of your `D-NNN` yourself and report it
     plainly; the Guia reconciles state after merge.
  3. If your code imports an UNTRACKED file that only exists in the main tree
     (check `git status --porcelain` there for `??` entries in your scope),
     copy it into the worktree before running tests.
  4. Commit on the worktree branch using the atomic-pathspec rule below (still
     applies — other Chips may also be mid-flight in their own worktrees).
  5. When done: `git rebase <main>` on the worktree branch (usually replays
     cleanly since the worktree's base is an ancestor of main), then from the
     main tree `git merge --ff-only guia/<D-NNN>`, then `git worktree remove`
     and `git branch -d`.
  6. Report the final commit SHAs on **main** after the merge, not the worktree
     branch — the Guia validates against main.

<If isolamento = árvore atual (this Chip runs ALONE — single-demand wave or a
serialized dispatch with no other Chip active right now):>
You are implementing directly on the shared tree. No other Chip should be
active while you run. Still follow the atomic-pathspec-commit rule below as a
safety net — if a stray uncommitted file from a previous Chip is present and
does NOT belong to your scope, do not touch or commit it; flag it in your
final result instead of silently sweeping it in.

## Lock protocol
Before editing any file, check `.guia/locks/registry.yaml`. These predicted files
are LOCKED: <files or "none">. For each locked file you edit, your commit MUST carry
`[unlock:<feature-id>] motivo: <short reason>` or the commit-msg hook and CI will
reject it. Never bypass a lock by renaming/recreating the file elsewhere.
If getting past the PreToolUse lock hook requires temporarily listing a file in
`.guia/locks/lock-ignore.txt`, keep that window as SHORT as possible: add the entry,
make the edit, **restore `lock-ignore.txt` immediately**, and commit your file (with
the `[unlock:]` mark, by pathspec) right away. Never leave the bypass active while
other Chips may run `git add -A` — your unlocked file could be swept into a sibling's
commit.

Before that final commit (or any `guia:ready`/`finish` handoff), if this project
ships a lock-check tool (e.g. `bin/check-lock.py`), RUN it against your staged
files — do not rely only on the commit-msg hook, which may be inactive:
  python bin/check-lock.py check $(git diff --cached --name-only)
If it reports a file blocked without your `[unlock:]` authorization, STOP — do not
commit. Report the blocked file back instead of forcing the commit. If the project
has no such tool, skip this check.

## Commit standard
Follow the `conventional-commit-gitmoji` skill for the full message rules
(Conventional Commits + gitmoji before the type, imperative mood in the project's
commit language, one commit per functionality, selective staging when the stage
mixes subjects, `Co-Authored-By:` footer). In short:
`<emoji> <type>(<D-NNN>): <imperative description>`.

**Commit atomically by pathspec — this is defense-in-depth, not a substitute for
the Isolation section above.** Even inside your own worktree, or on a shared
tree in the single-Chip case, stage and commit ONLY your own files, explicitly:
  git add -- <your file> [<your file> ...]
  git commit -- <your file> [<your file> ...]
NEVER run `git add -A`, `git add .`, or a bare `git commit -a`: they would sweep
another Chip's uncommitted edits into your commit — under your `D-NNN` and without
their `[unlock:]` marks. Note that `guia:finish` itself does `git add -A`; that is
one more reason you run `guia:ready` and leave `finish` to the developer.

## Done-criterion
<verifiable: tests pass / structure in place / lint clean / etc.> Run the relevant
tests for the area you touched and confirm they pass before handing off.

## Handoff
When implementation is complete and validated, run:
  guia:ready <D-NNN> --file <each changed path> --summary "<what you did>" \
    --validation "<command that passed>" --pending "<manual check left, if any>"
Do NOT run guia:finish — that is the developer's call.

## Hard limits (do not break)
- Do NOT spawn any other Chip / background task. You are the leaf executor.
- If you discover that a NEW, out-of-scope demand is needed, do NOT create it.
  Describe it clearly in your final result (title, why, predicted files) and stop —
  the Guia will surface it to the developer for approval.
- Leave the git tree clean: commit your work (including the guia ready report).
  Do not leave uncommitted files.

## Final result
Report: the D-NNN, the commits made, validations run + outcome, anything left
pending, and any derived demand you noticed (per the rule above).
```

## Worked example — a filled Chip

`title`: "Criar pasta core nas camadas"
`tldr`: "Cria a pasta `core` em API, Application, Domain e Infra sem mover código
ainda, preparando a centralização da camada."
`prompt`: the template above with the demand = "Criar pasta `core` em cada camada
(API/Application/Domain/Infra), exceto `Program.cs` e arquivos de projeto",
kind = `chore`, predicted files = the four new `core/` folders + `.gitkeep`, locks =
none, done-criterion = "as quatro pastas existem, solução compila, nada movido".

## After dispatch

Track which Chip maps to which demand. When the wave's Chips report back, run the
wave-validation checklist in `validation.md` before releasing the next wave.

## Modo Épicos — template diferente

Tudo acima é o template do **modo Demandas**. Quando o Guia estiver rodando em modo
Épicos, o Chip não é "uma demanda" — é "um épico inteiro com suas demandas filhas".
Use o template, a síntese e o protocolo de merge de `references/epic-mode.md` em
vez do template acima.

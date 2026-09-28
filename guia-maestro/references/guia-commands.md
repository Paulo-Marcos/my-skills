# Guia Fluxo — commands, state model, lock protocol

The Guia orchestrates work that is tracked by **Guia Fluxo**. Each Chip's job is to
open and finish exactly one Guia Fluxo demand. This file is the reference the Guia
consults before writing a Chip prompt or validating a wave.

## The `guia:*` commands a Chip uses

Use the canonical commands — do not invent synonyms.

| Command | When the Chip uses it |
|---|---|
| `guia:feature` | open a `D-NNN` for a **new capability**. Starts in-development. |
| `guia:bug` | open a `D-NNN` for a **regression/defect**. |
| `guia:chore` | open a `D-NNN` for **maintenance** (refactor, deps, config, docs) with no behavior change. |
| `guia:ready` | **HANDOFF** — the agent runs this when implementation ends; moves the demand to developer validation. **Never `finish`.** |
| `guia:status` | inspect a task without mutating state. |
| `guia:start` | begin a `Planejada`/`Backlog` task (status → Em desenvolvimento). |
| `guia:promote` | evaluate-and-convert a parked `Backlog` item (used by the Guia, not usually inside a Chip). |
| `guia:backlog add` | park a derived idea without starting it (see "derived demand" below). |

Options that matter for a Chip:
- `guia:feature|bug|chore --context "<why>"` — pass the synthesis context.
- `guia:feature|bug|chore --status backlog|planned|in-development` (default `in-development`).
- `guia:ready --file <path>` (repeatable), `--summary "<note>"` (repeatable),
  `--validation "<cmd that passed>"` (repeatable), `--pending "<manual check left>"`.

### Who runs `ready` vs `finish`

- The **Chip (agent)** runs `guia:ready` at the end of implementation — it is the
  gate that hands off to human validation. The agent **never** runs `guia:finish`.
- `guia:finish` is a **human-confirmed close** (status → `Validada`) and runs the
  docs-check hook + commit. The developer decides when to finish, after validating
  in real use. The Guia may run `finish` during wave validation **only** if the
  developer explicitly confirms the demand is validated.

## The `.guia/` state model

- `.guia/tasks.json` — the source of truth. Each task:
  `{ id: "D-NNN", kind: "feature|bug|chore", title, status, origin, context,
  modifiedFiles[], summary[], validations[], pending[], parentId?: "E-NNN",
  assessment?, executionPlan? }`.
- **Statuses** (the contract): `Backlog` → `Planejada` → `Em desenvolvimento` →
  (`guia:ready`) handoff → `Validada` (after `guia:finish`). Terminal:
  `Cancelada`, `Bloqueada`.
- `D-NNN` = demand id; `E-NNN` = epic id (a demand can have `parentId: "E-NNN"`).
- `.guia/reports/D-NNN-ready-<ts>.md` and `D-NNN-finish-<ts>.md` — generated on
  ready/finish. **These count as files in the tree**: a wave is not clean until
  the ready/finish reports are committed (or the engine committed them).
- `.guia/DEMANDAS.md` — human-readable demand log; touched by ready/finish.
- `.guia/current-task.json` — the "current" task pointer. **Always pass the
  explicit id** to `guia:ready`/`finish` (e.g. `guia:ready D-093`) to avoid a race
  that finalizes the wrong task.

## Lock protocol (`.guia/locks/registry.yaml`)

Before a Chip edits a file, it must check the lock registry.

- If the file appears in `.guia/locks/registry.yaml`, it is **LOCKED**: readable
  but not editable/renamable/movable without authorization.
- To edit a locked file the commit message must carry the mark:
  `[unlock:<feature-id>] motivo: <short reason>`. The `.githooks/commit-msg` hook
  and the `lock-check` CI workflow reject commits that touch a locked file without
  it.
- The Guia plans the unlock at Phase 1 (flag which demand hits which lock) and the
  Chip prompt must instruct the agent to include the `[unlock:]` mark in its commit
  and explain the unlock to the developer. **Never** bypass a lock by renaming or
  re-creating the file elsewhere.
- **Active check before the final commit.** If the project ships a lock-check
  tool (e.g. `bin/check-lock.py` + `.guia/locks/registry.yaml`), the Chip must
  RUN it against the staged files before committing — not just trust the
  commit-msg hook, which may be inactive:
    python bin/check-lock.py check $(git diff --cached --name-only)
  If it reports a file blocked without an explicit, developer-approved
  `[unlock:<id>]`, STOP and do not commit. If the project has no such tool,
  skip this step — it is conditional on the mechanism existing.

## Commit standard (Conventional Commits + gitmoji)

Every Chip commit follows the project's standard (see the target project's
`CLAUDE.md`): `<emoji> <type>(<D-NNN>): <imperative pt-BR description>`. Canonical
types: `feat` (✨), `fix` (🐛), `refactor` (♻️), `chore` (🧹), `docs` (📝),
`style` (🎨), `test` (✅), `perf` (⚡), `ci` (👷), `merge` (🔀). One commit per
functionality (selective staging when the tree mixes subjects). AI-assisted
commits add a `Co-Authored-By:` footer. The Chip prompt must reproduce this rule so
the child's commit passes the hooks.

## Derived demand (the one exception to "no Chip spawns a Chip")

If a Chip discovers, mid-execution, that a *new* demand is needed (out of its
scope), it must **not** create it. It reports the derived demand in its final
result. The Guia surfaces it to the developer; on approval the Guia parks it with
`guia:backlog add` (or opens it directly with `guia:feature|bug|chore`) and slots
it into a future wave. This keeps the Chip tree one level deep.

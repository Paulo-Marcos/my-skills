# Wave validation — a wave is done only when it is GREEN

After a wave's Chips have been dispatched and reported back, the Guia must prove the
wave landed cleanly **before** releasing the next wave (Rule 3). A wave that is not
green is an unfinished wave — surface it, never advance past it.

> **No modo Épicos**, troque "demanda" por "épico" neste checklist: item 1 vira
> "todas as D-NNN filhas do épico em ready", item 3 vira "o worktree do épico foi
> mergeado na main e removido" (confira com `git worktree list` / `git branch`), e
> o item 6 (provenance) roda contra o conjunto agregado de arquivos do épico. O
> detalhe do protocolo de merge está em `references/epic-mode.md`.

## The checklist (run all)

1. **Every demand finished its handoff.** For each `D-NNN` in the wave, confirm it
   reached `ready` (status moved to developer validation) — check `guia:status
   D-NNN` or `.guia/tasks.json`. A demand still `Em desenvolvimento` means its Chip
   did not complete; the wave is not done.
2. **Git tree is clean.** Run `git status --porcelain`. It must be **empty**:
   - no modified/untracked source files left behind by a Chip,
   - no uncommitted `.guia/reports/D-NNN-ready-*.md` or `DEMANDAS.md` changes,
   - no stray temp/output files.
   A non-empty tree means a Chip left work uncommitted → the wave is **not** done.
   Identify which file belongs to which demand and have it committed (re-dispatch a
   tiny fix Chip if needed) before proceeding.
3. **Isolated work is integrated.** For demands that ran in a worktree/branch,
   confirm the branch was merged/rebased into the main line and the worktree
   removed, with no merge conflict left open. For current-tree demands, confirm the
   commits are on the expected branch.
4. **Locks honored.** If any demand touched a locked file, confirm its commit
   carried the `[unlock:<id>]` mark (otherwise the hook/CI would have rejected it —
   verify the commit actually landed).
5. **Tests/lint green where claimed.** Spot-check the validations the Chips
   reported (e.g. re-run the suite for the touched area) so "ready" is real, not
   assumed.
6. **Each demand's files landed under the RIGHT demand (provenance gate).** For each
   predicted file of each demand, run `git log -1 --oneline -- <file>` and confirm
   the last commit touching it is *this* demand's commit (correct `D-NNN`), not a
   sibling's. This catches the shared-tree contamination where `git add -A` swept a
   file into the wrong commit — the exact Vistoria 2 / D-194 failure. If a file
   landed in the wrong commit, the wave is **not** green: the commit must be
   split/redone before advancing.

## Report the wave verdict to the developer

State it plainly, in Portuguese, e.g.:

```
Onda <w> validada ✅
- D-093 (ready), D-094 (ready), D-095 (ready)
- git status: limpo
- worktrees integradas e removidas
- locks: D-094 commitou com [unlock:domain-core]
Liberar Onda <w+1>?
```

or, when not green:

```
Onda <w> NÃO está pronta ⛔
- D-094 ainda em desenvolvimento (Chip não concluiu)
- git status sujo: backend/app/x.py sem commit (pertence à D-095)
Resolvo isto antes de seguir. Não vou liberar a próxima onda.
```

## When a wave is not green

- **Uncommitted file** → find the owning demand; commit it under that demand's
  standard (or re-dispatch a minimal Chip to finish/commit). Never `git add -A` a
  pile of mixed work into one commit — keep one-commit-per-functionality.
- **Unfinished demand** → inspect the Chip's result for the blocker. If it surfaced
  a derived demand, take it through the approval gate; if it errored, re-dispatch
  with a sharper prompt.
- **Merge conflict** → resolve at the integration point; if two demands collided,
  that is a Phase-1 miss (file overlap) — record it so future planning separates
  them into different waves.
- **File committed under the wrong demand** (provenance gate failed) → the shared
  tree contaminated a commit. Split the offending commit so each file sits under its
  own `D-NNN` (with the right `[unlock:]` marks), and record that this wave should
  have isolated those Chips — future waves dispatch them in separate worktrees.

Only after the verdict is ✅ and the developer says go do you start Phase 2 for the
next wave.

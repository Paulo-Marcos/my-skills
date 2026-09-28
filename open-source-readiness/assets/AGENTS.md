# AGENTS.md

<!--
Machine-readable guidance for coding agents. Keep ONLY what an agent cannot infer from
the code, the dependency manifest, or existing docs. Redundant lines hurt more than help.
Delete the sections that don't apply. This is plain Markdown — headings are free-form.
-->

## Project overview
<!-- One line: what this project does / the problem it solves. -->

## Setup
- Install deps: `TODO`
- Run locally: `TODO`

## Build & Test
- Build: `TODO`
- Test (run before every commit): `TODO`
- Lint / format: `TODO`

## Conventions
- Code in English; <!-- adjust to the project -->
- <!-- non-obvious naming, layout, or design rules an agent would otherwise miss -->

## PR / Commit instructions
- Conventional Commits; footer: `Co-Authored-By: ...`
- All checks (lint + test) must pass before commit.

## Security gotchas
- Never commit secrets / `.env` / tokens. `config/deploy.env` is git-ignored.

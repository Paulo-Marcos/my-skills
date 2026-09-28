# Detecção de escopos

Um **escopo** é uma área de trabalho coerente do projeto que tende a acionar um conjunto
estável de skills. O objetivo deste passo é derivar a lista de escopos a partir de
**evidência no repositório**, não de suposição. Cada escopo detectado deve citar o sinal que
o revelou.

## Taxonomia de escopos comuns

Não é uma lista fechada — adapte ao projeto. São os recortes que mais costumam mapear 1:1
com skills:

| Escopo | O que cobre | Sinais típicos |
|---|---|---|
| Arquitetura / decisão de stack | escolher stack, ADR, monólito×serviços | `docs/adr/`, proposta inicial, projeto vazio/novo |
| Modelagem de domínio (DDD) | aggregates, VOs, domain services, camadas | `Domain/`, `Application/`, linguagem ubíqua nos docs |
| Qualidade estrutural / SOLID | revisão de camadas, acoplamento, padrões | código existente, PRs, pedido de "revisar/refatorar" |
| Dados / persistência | schema, EF Core, migrations, índices, query | `Infrastructure/`, `*DbContext.cs`, `migrations/` |
| Craft de linguagem | tipos, performance, segurança no código, testes | arquivos `.cs`/`.ts`, pedidos "como tipo/otimizo isso" |
| Frontend / UX | componentes, telas, acessibilidade, design | `components/`, `pages/`, `package.json` (React/Vite) |
| Testes | TDD, casos, regressão | `tests/`, `*.spec.*`, `*Tests.cs` |
| Infra / deploy / CI | build, pipelines, hosting | `.github/workflows/`, `Dockerfile`, IaC |
| Documentação / ADR | escrever specs, ADRs, regras | `docs/`, `CLAUDE.md`, `AGENTS.md` |
| Automação de fluxo de trabalho | tarefas, locks, worktree, handoff | `.guia/`, hooks, scripts de processo |
| Meta-skills | criar/rotear/auditar skills | `~/.claude/skills/`, `.claude/skills/` |

## Sinais e como lê-los

Ordene a leitura do mais barato e decisivo para o mais caro:

1. **Manifestos de stack** (decidem linguagem/framework):
   `*.csproj` / `*.sln` → .NET/C#; `package.json` (deps `react`, `vite`) → React/TS;
   `requirements.txt`/`pyproject.toml` → Python; `go.mod` → Go; `pom.xml`/`build.gradle` → Java.
2. **Estrutura de pastas** (decide os escopos de domínio): procure `Domain/ Application/
   Infrastructure/ Api/`, `components/ pages/ features/`, `migrations/`, `tests/`.
   Use `Glob` por diretórios-chave em vez de listar tudo.
3. **Docs canônicas** (decidem as regras a respeitar): `CLAUDE.md`, `AGENTS.md`,
   `docs/adr/*`, especificações. Estas têm prioridade — se o `CLAUDE.md` já manda usar tal
   skill em tal contexto, o mapa deve reforçar, não contradizer.
4. **Automação/fluxo**: `.guia/`, `.github/workflows/`, `.githooks/`, `settings.json` hooks.
5. **O próprio inventário de skills**: uma família forte e específica (ex.: várias skills de
   .NET) é sinal de que aquele escopo é central para o usuário e merece roteamento explícito.

## Heurísticas e casos difíceis

- **Monorepo / multi-stack**: detecte escopos por subárvore (ex.: `backend/` .NET e
  `frontend/` React são escopos distintos). O mapa pode usar `paths:` para amarrar skills a
  cada subárvore.
- **Escopos sobrepostos**: "modelagem de domínio" e "craft de linguagem" coexistem em
  `Domain/*.cs`. Não force exclusividade — registre os dois e deixe a desambiguação para a
  `description` mais específica + regra no CLAUDE.md (ver activation-mechanisms).
- **Projeto novo/vazio**: poucos sinais → o escopo dominante costuma ser "decisão de
  arquitetura". Não invente escopos sem evidência; pergunte ao usuário.
- **Granularidade**: prefira poucos escopos nítidos a muitos finos. Um escopo só vale a pena
  se muda quais skills devem ativar.

## Saída deste passo
Uma lista curta: `escopo — evidência (arquivo/pasta) — skills candidatas`. Confirme com o
usuário antes de produzir o Mapa ou a Auditoria; ela é o insumo dos dois modos.

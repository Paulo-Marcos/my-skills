# Agrupamento por camada — heurística e mapa achado→épico

Este arquivo detalha **como** particionar os achados de um diagnóstico em épics por camada.
Leia antes de montar o mapa da Fase 1.

## Princípio: uma camada = um épico

Cada épico cobre **uma camada ou preocupação** com motivo de mudança próprio. O objetivo é
**isolamento**: a implementação de um épico deve, idealmente, tocar arquivos de uma só camada,
para que cada entrega seja pequena, revisável e de baixo acoplamento.

Pergunte, para cada achado: *"que parte do sistema eu mudo para resolver isto?"* — a resposta
é a camada. Achados que se resolvem nos **mesmos arquivos** pertencem ao **mesmo épico**.

## Camadas típicas (ajuste à stack do projeto)

| Camada / preocupação | Sinais no diagnóstico | Skills-base usuais |
|---|---|---|
| Backend — arquitetura/fronteira | violação de camada, ciclo de dependência, router gordo, SRP, acoplamento | clean-architecture-guardian, uncle-bob-craft, domain-driven-design |
| Backend — legibilidade/higiene | `print`/log, função longa, dead code, duplicação, import redundante | clean-code-review, clean-code |
| Frontend — qualidade/UI↔serviço | tipo duplicado, fetch cru em componente, componente não-burro | react-best-practices, senior-frontend, ui-skills, clean-code-review |
| Documentação / ADR | doc-âncora desatualizada, decisões sem registro, sem `docs/adr/` | proposal-architect |
| Prontidão OSS / CI-CD | sem CI, sem release, CHANGELOG/deploy, tooling de lint/format | open-source-readiness |
| Processo | padrão de commit, fluxo de tarefas, convenções | conventional-commit-gitmoji |

> A lista é um ponto de partida. A `skill-router` (Passo 1.2) já devolve os **escopos
> detectados** do projeto e as skills de cada um — use-a como verdade para nomear camadas e
> preencher a coluna **Skills-base**.

## Como separar macro de micro na mesma camada

Backend costuma render **dois** épics que tocam arquivos parecidos: arquitetura (macro:
mover funções, quebrar ciclos, fatiar router) e legibilidade (micro: nomes, logs, dead code).
Mantê-los separados é válido **mesmo havendo sobreposição de arquivos** — são motivos de
mudança diferentes. Nesse caso, **declare o épico micro dependente do macro** (amarrado no 2º
passo por id capturado — `guia depends add <micro> --on <macro>`, nunca por id presumido): faça
o reposicionamento estrutural primeiro, depois a limpeza fina, evitando retrabalho e conflito.

Se o usuário preferir menos itens, ofereça **fundir** os dois num "Backend — qualidade".
Decisão de granularidade é do usuário (gate da Fase 1).

## Dependências — quando declarar

- **Intra-épico (entre stories):** encadeie linearmente as stories que **reescrevem o mesmo
  arquivo/região** (ex.: fatiar um router e depois mover helpers do mesmo arquivo). Evita
  conflito de merge e impõe ordem sã.
- **Inter-épico:** só quando uma camada **sobrepõe arquivos** da outra (ex.: backend-micro
  depende de backend-macro). **Não** crie dependência inter-épico por mera afinidade temática —
  camadas independentes devem poder andar em paralelo. Mas **independência se prova por
  arquivos**, não por nome de camada (ver seção seguinte).

## Detecção de overlap entre épics (antes de paralelizar)

"Uma camada = um épico" é a heurística de **agrupamento**, não uma garantia de **independência**.
Dois épics podem receber nomes de camadas diferentes e ainda assim serem **a mesma preocupação**
vista de ângulos distintos, mexendo nos **mesmos arquivos**. Antes de declarar qualquer par como
paralelo, faça a checagem de overlap:

1. Para cada épico, monte o **conjunto de arquivos/entidades** que suas stories tocam.
2. **Cruze os conjuntos** (mapa `arquivo → épics`). Todo arquivo que aparece em **mais de um
   épico** é um ponto de overlap.
3. Overlap real ⇒ resolva no **planejamento**: **fundir** os épics (se são a mesma
   preocupação), **declarar dependência inter-épico**, ou **serializar**. Só depois, se ainda
   assim rodarem em paralelo, aplique o **isolamento de execução** (worktree por chip) da seção
   abaixo. São coisas complementares: a dependência define a *ordem*; o worktree protege a
   *árvore compartilhada*.

> **Exemplo canônico (identidade visual).** Um épico "conteúdo" (tom/estilo) e um épico
> "naming" (nomes/identificadores) parecem camadas diferentes, mas ambos existem por causa da
> **mesma preocupação** — a identidade visual do produto — e editam os **mesmos arquivos**.
> Tratá-los como independentes e despachá-los em paralelo é um erro: deveriam **virar um só
> épico** (ou ter **dependência inter-épica declarada**). A regra prática: se dois épics só existem
> porque a *mesma coisa* precisa mudar, eles não são camadas independentes.

## Isolamento de execução (quando despachar como chips concorrentes)

O roteiro pode ser **executado** despachando épics como chips concorrentes na mesma árvore
git. Isso é **inseguro** quando os chips sobrepõem arquivos, por causa de dois fatores:

- `guia:finish` faz **`git add -A`** — ele commita a árvore inteira, não só os arquivos do
  chip. Edits **não-commitados** de um chip vizinho são varridos para o commit errado (e podem
  arrastar arquivos travados sem a marca `[unlock:]`).
- Rebase/merge de chips paralelos assume SHAs estáveis.

Diretriz por onda, ao apresentar o mapa (Passo 1.5):

- **Sem sobreposição de arquivos** → `paralelo-ok`: os chips podem correr juntos.
- **Com sobreposição** → exigir **worktree isolado por chip** (cada chip na sua branch/worktree,
  integra por rebase + ff-merge), **ou** **serializar** — um chip de cada vez, com verificação
  de **árvore limpa** (`git status` limpo) antes de liberar o próximo.
- Nunca despache dois chips que reescrevem o mesmo arquivo em árvore compartilhada.

## Reescrita de histórico — serializar sozinha (HISTORY-REWRITING)

Um achado do tipo **"remover segredo do histórico", "limpar o repo", "purgar arquivo grande do
histórico"** resolve-se com `git-filter-repo` / `bfg` — operações que **reescrevem todos os
commits e invalidam todos os SHAs**. Marque a story **HISTORY-REWRITING** e serialize-a
**sozinha**: nenhum outro chip pode estar ativo na mesma onda, porque qualquer rebase/merge em
voo quebra quando os SHAs mudam sob seus pés. Depois dela, os demais chips partem do novo
histórico. Sinais no diagnóstico: menção a segredo/credencial commitado, `filter-repo`, `bfg`,
`.git` inchado, arquivo grande no histórico.

## Ordem de execução sugerida

Ao apresentar o mapa, proponha uma ordem que **proteja** o trabalho:

1. **Guardas primeiro** — CI/testes (épico de prontidão) costuma vir antes, pois passa a
   blindar os refactors seguintes.
2. **Macro antes de micro** dentro de uma camada.
3. **Camadas independentes** em paralelo — **só após a checagem de overlap** confirmar zero
   arquivo compartilhado; sobreposição vira fusão/dependência/serialização.
4. **Documentação/ADR** pode correr em paralelo, mas registre decisões depois que um refactor
   estrutural muda o desenho.
5. **Reescrita de histórico sozinha** — se houver story `HISTORY-REWRITING`, ela ocupa uma onda
   isolada; nenhum outro chip corre em paralelo com ela.

## Tabela achado → camada → épico (exemplo preenchido)

Exemplo ilustrativo de como mapear (achados fictícios resumidos):

| Achado (resumo) | Arquivo:linha | Camada | Épico | Skills-base |
|---|---|---|---|---|
| Ciclo service→router | services/export.py:788 | backend-arquitetura | E? Backend: fronteira de camadas | clean-architecture-guardian |
| Router gordo (1500+ linhas) | routers/pedidos.py:490 | backend-arquitetura | E? Backend: fronteira de camadas | clean-architecture-guardian |
| `print` em vez de logger | services/x.py | backend-legibilidade | E? Backend: higiene (dep. do anterior) | clean-code-review |
| Tipo duplicado entre arquivos | hooks/useX.ts | frontend | E? Frontend: qualidade | react-best-practices, clean-code-review |
| Sem CI rodando testes | .github/workflows/ | prontidão OSS | E? Prontidão OSS e CI/CD | open-source-readiness |
| Doc-âncora desatualizada | CLAUDE.md | docs/ADR | E? Documentação e ADRs | proposal-architect |
| Sem padrão de commit | git log | processo | E? Padrão de commits | conventional-commit-gitmoji |

Stories de **baixa severidade/opcionais** entram marcadas como tal no `--context` (ex.:
`[Opcional]` no título), para o usuário priorizar sem perdê-las.

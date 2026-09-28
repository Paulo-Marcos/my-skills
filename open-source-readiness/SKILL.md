---
name: open-source-readiness
description: >-
  Audita um repositório contra "o mínimo" de um projeto open source na era das LLMs
  (os 3 pilares de Fabio Akita — superfície de instalação, CI com testes, e
  README/CHANGELOG/deploy padronizado) e ANDAIMA os artefatos faltantes com
  templates prontos (ci.yml, release.yml, bin/deploy, CHANGELOG, AGENTS.md, configs
  de empacotamento). Use SEMPRE que o usuário quiser publicar, profissionalizar ou
  preparar um projeto para o GitHub/release; perguntar "está pronto para o GitHub?",
  "o que falta no meu open source?", "como distribuir/instalar isso?", "configurar
  CI/release/empacotamento/deploy", ou "tornar o repo legível para agentes/LLM
  (AGENTS.md, llms.txt)"; ou citar o artigo de Akita "boas práticas open source com
  LLM — o mínimo". Dispara mesmo sem as palavras "open source" — basta o contexto ser
  prontidão de repositório para outras pessoas instalarem e contribuírem. Agnóstica de
  stack (Rust, .NET, Node, Ruby, Go, Python): detecta a stack e adapta os comandos.
  NÃO use para escrever a lógica de negócio do app, nem para revisão de código/arquitetura
  interna (isso é clean-architecture/clean-code).
---

# Open Source Readiness — "o mínimo"

> Tese (Fabio Akita): **gerar código é fácil; o difícil é tudo o que vem depois do
> `git init`.** Um repositório vira projeto open source quando outra pessoa consegue
> **instalar, confiar e contribuir** sem te perguntar nada. Esta skill mede essa
> distância e fecha as lacunas com artefatos concretos.

A skill faz duas coisas no mesmo fluxo:

1. **Audita** o repositório contra um checklist dos 3 pilares e devolve um **relatório
   priorizado** (severidade + caminho + correção).
2. **Andaima** os artefatos faltantes a partir de **templates prontos** (`assets/`),
   adaptados à stack detectada.

Seja **opinativo e operacional**: decida o caminho certo, gere os arquivos, mostre o
checklist com status item-a-item. Nunca responda "considere fazer X" — proponha o
arquivo e o comando.

## Os 3 pilares (o que é "o mínimo")

| Pilar | Pergunta que responde | Sinal de pronto |
|---|---|---|
| **1. Superfície de instalação** | "Como eu experimento isso?" | Instalável idealmente em **1 comando**, por múltiplos caminhos |
| **2. CI + testes** | "Posso confiar nisso?" | CI roda testes e gates de qualidade **a cada PR/push** |
| **3. README + CHANGELOG + deploy** | "Entendo o problema e como evolui?" | README abre pelo **problema**, CHANGELOG mantido, deploy **padronizado** |

E um princípio transversal que sustenta os três:

> **Padronização é o pré-requisito da automação confiável por LLM.** Quando todo
> projeto seu tem o mesmo `bin/deploy`, o mesmo formato de CI e um `AGENTS.md`, você
> pode dizer ao agente "faça o release do projeto X" e ele executa sem ambiguidade.
> O `bin/deploy` vira a **documentação executável** do processo.

## Fluxo de trabalho

Execute nesta ordem. Não pule a detecção de stack — todo comando depende dela.

### Passo 1 — Detectar a stack

Identifique a stack pelos arquivos-manifesto e mapeie os comandos. **Nunca** assuma
Rust (os exemplos de Akita são Rust/Rails, mas a skill é agnóstica).

| Manifesto presente | Stack | Format/Lint | Test | Audit de deps |
|---|---|---|---|---|
| `Cargo.toml` | Rust | `cargo fmt --check`, `cargo clippy -D warnings` | `cargo test` | `cargo audit` |
| `*.csproj`/`*.sln` | .NET | `dotnet format --verify-no-changes` | `dotnet test` | `dotnet list package --vulnerable` |
| `package.json` | Node/TS | `npm run lint`, `prettier --check` | `npm test`/`vitest run` | `npm audit` |
| `Gemfile` | Ruby/Rails | `rubocop`, `brakeman` | `rake test`/`rspec` | `bundler-audit` |
| `go.mod` | Go | `gofmt -l`, `go vet` | `go test ./...` | `govulncheck` |
| `pyproject.toml` | Python | `ruff check`, `ruff format --check` | `pytest` | `pip-audit` |

Confirme a stack detectada com o usuário se houver mais de um manifesto (monorepo).

### Passo 2 — Auditar (o checklist)

Verifique cada item abaixo no repositório. Para cada falha, registre **severidade**
(🔴 bloqueia publicação · 🟡 importante · 🔵 desejável), **caminho** e **correção**.

**Pilar 1 — Superfície de instalação**
- 🔴 Existe **pelo menos um** caminho de instalação documentado e testável?
- 🟡 O README mostra a instalação **logo no topo** (1 comando se possível)?
- 🟡 Há binários/artefatos publicados num **release** (não só "clone e compile")?
- 🔵 Múltiplos caminhos por plataforma (gerenciador de pacotes, container, download)?
  → receitas em [references/empacotamento.md](references/empacotamento.md).

**Pilar 2 — CI + testes**
- 🔴 Existe `.github/workflows/ci.yml` (ou equivalente) rodando a **cada PR/push**?
- 🔴 A CI roda **testes**? (Sem teste não há "chão comum" de qualidade.)
- 🟡 A CI roda **format + lint + audit de dependências** (gates de qualidade)?
- 🟡 Existe `release.yml` separado, disparado **só em tags `v*.*.*`**?
- 🔵 Há revisão de PR assistida por LLM antes do merge?

**Pilar 3 — README + CHANGELOG + deploy**
- 🔴 O README explica **o problema que resolve** (não a stack)? "Ninguém liga pra sua stack."
- 🟡 Existe `CHANGELOG.md` no formato **Keep a Changelog**, alimentando as release notes?
- 🟡 Existe `docs/` com decisões de arquitetura para contribuidores?
- 🟡 O deploy é **padronizado** (um `bin/deploy` previsível)? → [references/deploy-e-registry.md](references/deploy-e-registry.md).
- 🔵 Há `LICENSE`, `CONTRIBUTING.md` e descrição/topics no GitHub?

**Transversal — Legível por agentes (estado da arte, complementa o artigo)**
- 🟡 Existe `AGENTS.md` (instruções machine-readable que **complementam**, não duplicam, o README)?
  → template e racional em [references/agent-ready.md](references/agent-ready.md).
- 🔵 Faz sentido um `llms.txt` (mapa do projeto para LLMs)? Proponha ao usuário.

**Transversal — Segurança (sempre verificar)**
- 🔴 Nenhum segredo/token/`.env` versionado no **estado atual**? O `.gitignore` cobre `config/deploy.env`?
- 🔴 Nenhum segredo no **histórico** do git (commits antigos), mesmo que já removido do HEAD?
- 🟡 Existe `*.env.example` **sem valores** para cada `.env` necessário?

> **Se achar segredo em arquivo versionado ou no histórico:** NÃO decida sozinho como
> limpar. Trate o segredo como comprometido (rotacione/revogue a chave **primeiro**) e
> siga o **Protocolo de segredo exposto** abaixo — a escolha entre redigir só o estado
> atual e reescrever o histórico é do dono, nunca default.

### Passo 3 — Relatório de prontidão

Apresente SEMPRE neste formato (ordene por severidade, 🔴 primeiro):

```
## Prontidão open source — <nome do projeto> (<stack detectada>)

Pilar 1 · Instalação:  ✅ / ⚠️ / ❌
Pilar 2 · CI + testes: ✅ / ⚠️ / ❌
Pilar 3 · Docs+deploy: ✅ / ⚠️ / ❌

### Lacunas
🔴 [Pilar X] <o que falta> — `caminho/esperado` → <correção: arquivo/comando que vou gerar>
🟡 ...
🔵 ...

### Já está bom
- <itens que passaram>
```

Pergunte ao usuário **quais lacunas andaimar agora** antes de escrever arquivos.

### Passo 4 — Andaimar os faltantes

Gere os artefatos a partir dos templates em `assets/`, adaptando à stack. Os arquivos
gerados ficam **em inglês** (convenção de código); a conversa com o usuário, em português.

| Lacuna | Template base | Ação |
|---|---|---|
| CI ausente | [assets/ci.yml](assets/ci.yml) | Troque os passos pelos comandos da stack (Passo 1) |
| Release ausente | [assets/release.yml](assets/release.yml) | Trigger em tag `v*.*.*`; ative jobs de empacotamento que o usuário quer |
| Deploy não padronizado | [assets/bin-deploy.sh](assets/bin-deploy.sh) + [assets/deploy.env.example](assets/deploy.env.example) | Personalize host/imagem; **nunca** comite o `.env` real |
| CHANGELOG ausente | [assets/CHANGELOG.md](assets/CHANGELOG.md) | Formato Keep a Changelog; popular com o histórico recente |
| README focado na stack | — | Reescreva o topo: problema → instalação → uso. Ver regra abaixo |
| AGENTS.md ausente | [assets/AGENTS.md](assets/AGENTS.md) | Preencher só o que o agente **não** infere do código |

**Empacotamento por plataforma** (nfpm/RPM/DEB, AUR/PKGBUILD, Homebrew tap, AppImage,
notarização macOS, crates.io) e o **padrão build-once-reuse** (compila o binário uma vez
por arquitetura e reusa em Docker/pacotes) são profundos — leia
[references/empacotamento.md](references/empacotamento.md) só quando o usuário for
distribuir binários.

**Deploy + registry privado + home server**: [references/deploy-e-registry.md](references/deploy-e-registry.md).

Após gerar, **reapresente o checklist** com os itens marcados, e — se o usuário pedir
para commitar — use Conventional Commits com rodapé
`Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>`.

## Protocolo de segredo exposto (trade-off explícito)

Ao encontrar um segredo (chave/token/senha) num arquivo **versionado** ou no **histórico**
do git, **apresente o trade-off ANTES de agir** e deixe o dono escolher. Nunca parta
direto para reescrever o histórico.

**Passo 0 — Rotacione primeiro.** Todo segredo que tocou um repositório é comprometido:
revogue/rotacione a chave no provedor **antes** de qualquer limpeza. Limpar o git não
"descompromete" um segredo já exposto.

**As duas opções (apresente ambas, com o custo de cada uma):**

- **(a) Redigir só o estado atual** — remove o segredo do HEAD (deixa de ser versionado,
  entra no `.gitignore`, some do working tree). **Mantém o histórico intacto → `pull`/
  `clone` seguem seguros, SHAs preservados.** Custo: o segredo **persiste nos commits
  antigos** (mitigado pela rotação do Passo 0). É o default seguro.

- **(b) Reescrever o histórico** (`git filter-repo`/BFG) — apaga o segredo de **todos**
  os commits. Custo alto e irreversível para colaboradores: **invalida todos os SHAs →
  exige `push --force` e re-clone OBRIGATÓRIO de todos os clones/worktrees**; qualquer
  branch/PR aberto precisa rebasear. É uma **escolha consciente do dono**, nunca default.

**Guard-rails da opção (b), se o dono escolher:**
- **Pause qualquer motor que auto-commite** (Guia Fluxo, backend, watcher, CI de
  auto-commit) **antes** de reescrever. Um auto-commit concorrente recria SHAs por baixo
  do filter-repo e corrompe o resultado.
- O `filter-repo` deixa um **backup pré-scrub** (refs originais / `.git/filter-repo/`)
  que **ainda contém o segredo**. Trate-o como material sensível: guarde cifrado ou
  elimine com cuidado — não o deixe esquecido no disco ou em artefato.
- Só depois do force-push: avise todos os clones a re-clonar; SHAs antigos citados em
  issues/PRs/tags viram órfãos.

Registre no relatório **qual opção o dono escolheu e por quê**.

## Regra de ouro do README

O README abre pelo **problema e pelo caso de uso**, não pela stack. Ordem recomendada:
1. **O que é / que dor resolve** (1–2 frases).
2. **Instalação** (o comando mais curto possível, logo no topo).
3. **Uso** (exemplo mínimo que funciona).
4. Só depois: configuração, arquitetura, contribuição.

> "Ninguém liga pra sua stack." O que importa é o problema resolvido (UX),
> confiabilidade (testes) e acessibilidade (instalação fácil).

## Princípios para não exagerar (anti-overengineering)

O "mínimo" de Akita é deliberadamente **simples**. Não proponha Kubernetes,
microsserviços ou pipelines elaborados num projeto que pede shell + Docker Compose +
home server. Suba de complexidade só com gatilho real. A elegância está na
**padronização repetível**, não na sofisticação.

## Referências

Lista completa e anotada em [references/referencias.md](references/referencias.md).
Fonte norteadora — Fabio Akita, *Boas práticas de projetos open source com LLM — o mínimo*
([PT](https://akitaonrails.com/2026/05/30/boas-praticas-projetos-codigo-aberto-llm-o-minimo/)
· [EN](https://akitaonrails.com/en/2026/05/30/open-source-best-practices-llm-the-minimum/)).

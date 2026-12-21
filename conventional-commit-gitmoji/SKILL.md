---
name: conventional-commit-gitmoji
description: >-
  Padrão de mensagens de commit: Conventional Commits v1.0.0 + ícone gitmoji ANTES
  do tipo, mensagem em português no imperativo, e a disciplina de UM COMMIT POR
  FUNCIONALIDADE. Quando o stage mistura assuntos diferentes, ela BLOQUEIA e propõe
  dividir em commits separados (com os comandos de staging seletivo) antes de
  prosseguir. Use SEMPRE que for criar/escrever/gerar um commit, fazer `git commit`,
  fazer stage de mudanças para commitar, ou pedir "faz o commit", "escreve a
  mensagem de commit", "commita isso", "gera o commit" — mesmo sem citar
  "conventional" ou "gitmoji". Também ao revisar/corrigir uma mensagem de commit que
  já existe. Honra convenções do repositório (rodapé Co-Authored-By, citação de
  regra de negócio como RN-xx/D-xxx, escopos permitidos) quando o repo as define.
  NÃO use para escrever código/PR/changelog/release notes, nem quando o usuário
  pedir explicitamente modo caveman/compressão (aí use caveman-commit).
---

# conventional-commit-gitmoji — padrão de commits

Esta skill **produz a mensagem de commit e conduz o ato de commitar** seguindo um
padrão fixo. Ela não descreve "boas práticas de git": ela **decide** o tipo, monta a
linha no formato exato, escolhe o emoji certo e, antes de commitar, **verifica se o
stage contém uma única funcionalidade** — se contiver mais de uma, para e propõe a
divisão.

> Por que isso importa: um histórico só é útil quando cada commit conta **uma**
> história coerente. "Um commit por funcionalidade" não é estética — é o que torna
> `revert`, `bisect`, `cherry-pick` e code review possíveis. Misturar feature + fix +
> refactor num commit destrói essa propriedade. O emoji e o tipo dão leitura
> instantânea da intenção; a mensagem em português imperativo mantém o histórico
> consistente.

## O formato (siga exatamente)

```
<emoji> <tipo>(<escopo opcional>): <resumo no imperativo, minúsculas, ≤ 72 chars>

<corpo opcional: o PORQUÊ, não o "o quê"; uma linha em branco antes>

<rodapé(s) opcional(is): uma linha em branco antes>
```

Regras da linha de assunto:
- **Emoji ANTES do tipo**, separado por um espaço: `✨ feat(dominio): adiciona Money`.
- **Português, imperativo, minúsculas** no resumo ("adiciona", "corrige", "remove" —
  não "adicionado"/"adicionando"/"Adiciona").
- Sem ponto final. Resumo ≤ 72 caracteres (idealmente ≤ 50).
- Escopo entre parênteses é **opcional** mas recomendado: um substantivo curto da área
  tocada (`dominio`, `api`, `ui`, `frete`, `infra`, `docs`, `ci`).

> **Compatibilidade com validadores:** o emoji antes do tipo é seguro para o git e
> para o GitHub. Só quebra Conventional Commits *estrito* (ex.: `commitlint` com a
> regra padrão), porque o header deixa de começar pelo tipo. Se o repo adotar
> commitlint, use a receita emoji-aware em
> [references/commitlint-emoji.md](references/commitlint-emoji.md) — não largue o emoji.

## Tabela tipo → emoji (a referência fixa)

Use **um** tipo por commit. O emoji é derivado direto do tipo:

| Tipo | Emoji | Shortcode | Quando usar |
|---|---|---|---|
| `feat` | ✨ | `:sparkles:` | nova funcionalidade / capacidade |
| `fix` | 🐛 | `:bug:` | correção de bug / comportamento errado |
| `docs` | 📝 | `:memo:` | só documentação (README, docs/, comentários) |
| `refactor` | ♻️ | `:recycle:` | reestrutura sem mudar comportamento |
| `test` | ✅ | `:white_check_mark:` | adiciona/ajusta testes |
| `perf` | ⚡️ | `:zap:` | melhora performance |
| `style` | 🎨 | `:art:` | formatação/estilo de código (sem lógica) |
| `chore` | 🔧 | `:wrench:` | config, tooling, manutenção sem feature/fix (o repo pode definir outro — ex.: 🧹) |
| `build` | 📦️ | `:package:` | build, empacotamento, artefatos |
| `ci` | 👷 | `:construction_worker:` | pipeline/CI |
| `revert` | ⏪️ | `:rewind:` | reverte um commit anterior |

Variações úteis (mesmo tipo, emoji mais específico — opcional): 🚑️ `fix` crítico/hotfix,
💄 `feat`/`style` de UI, ⬆️/⬇️ `chore`/`build` de dependências, 🔥 `refactor`/`chore` que
remove código, 🔒️ `fix` de segurança. Lista completa em
[references/gitmoji-completo.md](references/gitmoji-completo.md). Na dúvida, prefira o
emoji canônico da tabela acima — consistência > variedade.

### Como escolher o tipo (ordem de decisão)
1. Mudou o **comportamento** observável? Novo → `feat`. Corrige defeito → `fix`.
2. Não mudou comportamento? Reestrutura → `refactor`. Só testes → `test`. Só docs →
   `docs`. Só performance → `perf`. Só formatação → `style`.
3. Config/tooling/manutenção sem nada acima → `chore` (ou `build`/`ci` se for o caso).
4. **TDD:** o commit do teste (`test`) pode vir **antes** do commit da implementação
   (`feat`/`fix`). São dois commits, não um.

## Lock de arquivos do repositório (se existir) — checar ANTES de montar a mensagem

Antes de decidir tipo/emoji/mensagem, verifique se o repositório documenta um
mecanismo de **lock de arquivos protegidos** (ex.: o registro de travas do Guia Fluxo
em `.guia/locks/registry.yaml` com o verificador que o projeto expõe, ou equivalente
citado no `CLAUDE.md`/`AGENTS.md`/`CONTRIBUTING.md` do projeto). Se existir, rode a
checagem sobre os arquivos que serão commitados, com o comando que o projeto documenta:

```powershell
python <verificador-de-travas> check <arquivo1> <arquivo2> ...
```

Se algum arquivo estiver **travado** e não houver uma marca de unlock já combinada
com o usuário nesta conversa (ex.: `[unlock:<feature-id>] motivo: <razão>`), **PARE e
pergunte** antes de gerar o commit — não decida sozinho, não contorne o lock.

> Por que isso importa: a única barreira contra commit em arquivo travado costuma ser
> um hook git local (`commit-msg`) que valida essa marca — e hooks podem estar
> desligados por falha de configuração do clone (`core.hooksPath` não apontando para
> `.githooks`), sem que ninguém perceba. Se esta skill também checar o lock antes de
> montar a mensagem, ela pega o problema mesmo com o hook inativo — uma segunda camada
> de defesa independente do ambiente.

Se o repositório **não** documentar nenhum mecanismo de lock, pule esta etapa e siga
normalmente.

## Um commit por funcionalidade — o coração

Antes de commitar, **inspecione o que está staged** e confirme que é **uma intenção
coerente**. Em PowerShell (Windows), comandos git são iguais; só não encadeie com
`&&` — uma linha por comando.

```powershell
git status --short
git diff --cached --stat
```

### Commit por PATHSPEC — nunca `git add -A` (regra geral)

Sempre stage e commit pelos **caminhos exatos** da funcionalidade. **Nunca** confie em
`git add -A`, `git add .`, `git add --all` nem `git commit -a` para montar um commit —
eles varrem a árvore inteira e são a causa nº 1 de commit "contaminado", mesmo numa
sessão só:
- **Ruído não relacionado:** artefatos de build, relatórios, `.env` e sobras entram sem você ver.
- **Arquivos travados / bookkeeping de lock:** `-A` arrasta arquivos protegidos sem a marca
  `[unlock:]`, quebrando o lock e fazendo o commit ser **rejeitado** pelo hook/CI de lock.

```powershell
# certo: só os arquivos desta funcionalidade
git add -- caminho/exato/A.cs caminho/exato/B.cs
git commit -- caminho/exato/A.cs caminho/exato/B.cs -m "✨ feat(x): ..."
```

O `-- <caminhos>` no `commit` é cinto-e-suspensório: commita **apenas** aqueles caminhos,
ignorando o que mais estiver no index. Prefira essa forma sempre que a árvore não estiver
limpa. Sob **execução concorrente** (várias sessões/agentes no mesmo índice) isto deixa de
ser higiene e vira inegociável — veja [§ Concorrência](#concorrência-árvore-git-compartilhada-por-várias-sessõesagentes).

### Sinais de que o stage tem MAIS de uma funcionalidade (gatilho de bloqueio)
- Mistura de **tipos**: arquivos de uma feature nova **junto com** uma correção de bug
  não relacionada, ou refactor amplo + feature.
- Arquivos em **áreas/módulos não relacionados** (ex.: `Domain/Money.cs` **e**
  `frontend/Dashboard.tsx` sem relação entre si).
- Mudança de **formatação em massa** misturada com mudança de lógica.
- Você precisaria de um **"e"** para descrever o commit ("adiciona X **e** corrige Y").
  Esse "e" é o cheiro: são dois commits.

> Exceção legítima: arquivos diferentes que servem **à mesma** funcionalidade
> (implementação + seu teste + a doc daquela feature) podem ir juntos — é uma intenção
> só. O critério é a **intenção**, não a contagem de arquivos.

### Fluxo ao detectar mistura — BLOQUEAR e propor (não commitar)
Quando os sinais acima aparecem, **não execute o commit**. Em vez disso:

1. **Pare e exponha os grupos.** Liste os conjuntos de arquivos por intenção, cada um
   com o tipo e a mensagem que receberia. Ex.:
   - Grupo 1 — `✨ feat(dominio): adiciona value object Money` → `Domain/Money.cs`, `tests/MoneyTests.cs`
   - Grupo 2 — `🐛 fix(api): corrige total de pedido sem itens` → `Api/OrderController.cs`
2. **Proponha a sequência de commits** (a ordem importa: teste antes da impl em TDD;
   fix/refactor que a feature depende vem antes).
3. **Dê os comandos de staging seletivo** para isolar cada grupo — sempre por
   **pathspec** (o `git commit -- <caminhos>` garante que só aquele grupo entra,
   mesmo se o index tiver outras sobras):
   ```powershell
   # grupo 1 — só estes caminhos
   git add -- Domain/Money.cs tests/MoneyTests.cs
   git commit -- Domain/Money.cs tests/MoneyTests.cs -m "✨ feat(dominio): adiciona value object Money"
   # grupo 2
   git add -- Api/OrderController.cs
   git commit -- Api/OrderController.cs -m "🐛 fix(api): corrige total de pedido sem itens"
   ```
   Quando a separação é dentro do **mesmo arquivo**, use `git add -p` (staging por
   trecho) e explique os hunks.
4. **Só prossiga após a escolha do usuário.** Esse bloqueio é o padrão — não commite
   tudo junto "para adiantar".

### Concorrência: árvore git compartilhada por várias sessões/agentes

Quando **outra sessão, agente ou processo** pode estar mexendo na **mesma árvore
git** (ex.: agentes em paralelo, worktree compartilhada, engine de fluxo rodando em
background), o stage **não é seu** — o índice é global e outro processo pode ter
deixado arquivos staged que não são seus. Aqui `git commit` sem pathspec e
`git add -A` **quebram** "um commit por funcionalidade": varrem tudo que estiver
staged, misturam intenções alheias e podem commitar arquivo travado **sem** a
marca `[unlock:]`, atribuindo a mudança ao commit errado.

Regra sob concorrência — **sempre por pathspec, nunca varredura**:
- **NUNCA** `git add -A`, `git add .` nem `git commit` sem pathspec.
- Faça `git add -- <arquivo>...` e commite os **mesmos** caminhos na **mesma
  janela**: `git commit -- <arquivo>...` (ou `git commit <arquivo>` após um add
  seletivo imediatamente antes, sem outra operação de stage no meio).
- **Verifique depois de cada commit** que só o esperado entrou:
  `git log -1 --stat -- <arquivo>` e `git show --stat HEAD`.
- Minimize a janela entre `add` e `commit` — não intercale outros comandos que
  mexem no índice.

```powershell
# uma funcionalidade, caminhos explícitos, verificação imediata
git add -- Domain/Money.cs tests/MoneyTests.cs
git commit -- Domain/Money.cs tests/MoneyTests.cs -m "✨ feat(dominio): adiciona value object Money"
git show --stat HEAD    # confirma que SÓ esses arquivos entraram
```

> É a mesma disciplina de "um commit por funcionalidade", só que sob índice
> compartilhado o descuido não gera commit feio — gera commit **de outra pessoa**.
> Se `git show --stat HEAD` trouxer arquivo que você não adicionou, desfaça
> (`git reset --soft HEAD~1`) e refaça por pathspec.

## Rodapé e convenções do repositório (honre o que o repo define)

Antes de finalizar, cheque convenções do repositório (em `CLAUDE.md`, `AGENTS.md` ou
um plano de commits em `docs/`) e **aplique-as**:
- **A tabela tipo → emoji do repo prevalece sobre a desta skill.** Se o `AGENTS.md`
  manda 🧹 para `chore`, é 🧹 — confira também o `git log` recente: o histórico
  mostra a convenção em uso.
- **Rodapé de co-autoria** quando o repo o exige, com o **modelo que está rodando de
  fato** (ou o texto exato que a sessão/o repo mandar):
  `Co-Authored-By: Claude <modelo> <noreply@anthropic.com>`. Não copie o nome de
  modelo de um exemplo.
- **Citação de origem** quando o commit implementa uma regra: cite `RN-xx` / `D-xxx`
  (ou equivalente) no corpo — "toda regra implementada aponta sua origem".
- **Escopos permitidos** se o repo os lista.
- **Segurança:** nunca inclua segredos, `.env`, tokens ou dados reais na mensagem;
  respeite o `.gitignore`.

Commit com corpo + rodapé em PowerShell — use **um arquivo de mensagem** ou múltiplos
`-m` (evite here-strings problemáticos):
```powershell
git commit -m "✨ feat(dominio): implementa desconto progressivo" -m "Aplica faixas de desconto por quantidade. Origem: RN-xx." -m "Co-Authored-By: Claude <modelo> <noreply@anthropic.com>"
```

## Checklist antes de efetivar o commit
- [ ] O stage é **uma** funcionalidade (passou no teste do "e"). Se não → fluxo de divisão.
- [ ] Tipo correto pela ordem de decisão; **emoji** correspondente **antes** do tipo.
- [ ] Resumo em **português imperativo**, minúsculas, sem ponto, ≤ 72 chars.
- [ ] Corpo explica o **porquê** se não for óbvio; cita `RN-xx`/`D-xxx` se for regra.
- [ ] Rodapé `Co-Authored-By` (se o repo exige) e **sem segredos/dados reais**.
- [ ] Stage por **pathspec exato** (`git add -- <caminhos>`), **nunca** `git add -A`/`.`/`git commit -a`. **Árvore compartilhada?** Commitei com `git commit -- <caminhos>` e verifiquei com `git show --stat HEAD`.

## Exemplos

**Bom:**
```
✨ feat(frete): adiciona fallback à última tabela de frete conhecida

Quando o serviço de frete não responde, usa a última tabela persistida.
Origem: RN-xx.

Co-Authored-By: Claude <modelo> <noreply@anthropic.com>
```
*Por quê:* um tipo, emoji antes, imperativo PT, corpo dá o porquê + origem, rodapé.

**Ruim → corrigido:**
- `feat: Added new dashboard and fixed login bug` →
  ❌ inglês, sem emoji, particípio, **duas intenções**. Vira **dois** commits:
  `✨ feat(ui): adiciona painel de pedidos` e `🐛 fix(api): corrige login com sessão expirada`.
- `🐛 fix: varias melhorias` → ❌ vago, sem escopo, plural genérico. →
  `🐛 fix(dominio): corrige arredondamento do total com desconto` (origem: RN-xx).
- `✨✨ feat(api):endpoints` → ❌ emoji duplicado, sem espaço após `:`. →
  `✨ feat(api): adiciona endpoints de pedidos`.

## Arquivos de referência (leia sob demanda)
- [references/gitmoji-completo.md](references/gitmoji-completo.md) — tabela gitmoji
  completa (emoji, shortcode, intenção) para casos fora do subset.
- [references/breaking-changes-e-semver.md](references/breaking-changes-e-semver.md) —
  `BREAKING CHANGE` / `!`, footers múltiplos, relação com SemVer.
- [references/commitlint-emoji.md](references/commitlint-emoji.md) — como manter o
  emoji antes do tipo passando no commitlint (regex/parserOpts), se o repo o adotar.

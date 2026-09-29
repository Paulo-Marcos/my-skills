---
name: pr-bump
description: >-
  Resolve em LOTE os PRs de atualização de dependência (Dependabot e afins):
  confere que cada um só mexe em dependência, junta todos numa atualização
  local levando cada pacote à versão compatível mais nova, aplica o piso de
  supply-chain (registro oficial, nome exato, sem fonte git nem hook novo),
  roda o portão do projeto UMA vez sobre o conjunto, remede as linhas de base
  de catraca que dependem de versão (pyright), faz um commit que fecha os PRs
  e deixa todo PR não incorporado com uma decisão visível. Use quando o usuário
  disser "resolve os PRs do Dependabot", "atualiza as dependências", "tem bump
  aberto", "junta os bumps". Pip/requirements, npm (vários lockfiles) e GitHub
  Actions; Windows primeiro. NÃO use para PR que mexe em código, migração,
  workflow além de versão de action ou configuração (pr-audit).
---

# pr-bump

**Vários bumps são uma unidade de trabalho só.** Mergear um PR do Dependabot
por vez gera uma fila de CIs, conflitos de lockfile e bumps de bumps. O certo
é juntar tudo, atualizar de uma vez, testar uma vez e consertar por cima.

## Guarda-corpos

- Nada de mudança alheia no commit: `git status --short --branch` antes,
  `git diff --cached --stat` antes de commitar, commit por pathspec.
- PR que toca código de aplicação, migração, Dockerfile, workflow (além da
  linha `uses:` de uma action) ou configuração **não é bump**: vai para
  `pr-audit`.
- Nada de formatador amplo "para o lint passar" — se o lint quebrou por
  causa do bump, correção pequena e dirigida, em commit separado.
- Não alargue restrição (`==` → `>=`, `^1` → `^2`) nem suba major sem pedido.
  Se o mais novo exige isso, aplique o mais novo compatível e diga o que
  faltaria.

## 1. Inventário

```powershell
gh pr list --state open --json number,title,author,labels,headRefName,url
gh pr diff <N> --name-only
gh pr view <N> --json files,commits,statusCheckRollup
```

Sinais de bump de rotina: autor `app/dependabot`; título "Bump X from A to
B"; arquivos só de dependência — `requirements*.txt`, lockfile,
`package.json` (só a versão) e `package-lock.json`, `.github/workflows/*`
(só o `uses:`); patch ou minor.

CI vermelho no ramo do Dependabot não condena o bump: o lockfile dele pode
estar parcial. A prova é a atualização consolidada local.

Antes de decidir o que segurar, **leia o backlog e o `dependabot.yml`**: a
versão segurada de propósito costuma já ter demanda e motivo escritos.

Confira quem **fixa** o pacote além de você: framework que exige uma versão
exata (`npm view <framework> dependencies.<pacote>`) deixa duas cópias se só
a sua subir — o zod do Remotion quebra o `<Composition schema>` assim. E o
**peer** do major (`npm view <pacote>@<versao> peerDependencies`): plugin que
exige a ferramenta num major acima não é bump, é migração.

## 2. Piso de supply-chain (antes de instalar)

Para cada pacote que vai subir:

- vem do registro oficial (PyPI, npm) com o **nome exato** —
  `pip index versions <pacote>`, `npm view <pacote> version dist.integrity`;
  nome a uma letra de um famoso é typosquat até prova em contrário;
- nada de fonte `git+`, `file:`, caminho local ou índice extra;
- no npm, script de instalação **novo** (`preinstall`/`install`/`postinstall`)
  na árvore resolvida é parada: vai para `pr-audit`;
- action do GitHub: fixe pelo **SHA** do commit da versão nova, com a tag em
  comentário (`uses: dono/acao@<sha> # v5.1.0`).

`pip-audit`/`npm audit` só pegam falha **conhecida**; um pacote comprometido
novo passa neles. O piso existe para esse caso.

## 3. Consolidar

Atualize tudo de uma vez, cada pacote para a versão compatível mais nova (que
pode ser maior que a do PR):

| Ecossistema | Como |
|---|---|
| pip com versões fixas (`==`) | edite as linhas de todos os bumps no `requirements*.txt`; `.venv\Scripts\python.exe -m pip install -r requirements.txt -r requirements-dev.txt` |
| pip com lockfile (`uv`/`pip-tools`) | `uv pip compile --upgrade-package <a> --upgrade-package <b> ...` |
| npm | em **cada** pasta com `package-lock.json`: `npm install <a>@latest <b>@latest` dentro da faixa, ou `npm update <a> <b>` |
| GitHub Actions | troque o SHA em todos os workflows que usam a action |

Registre dependências transitivas que mudaram junto.

Lock gerado (`uv pip compile`, `pip-compile`) se **regera** a partir da
intenção (`requirements.in`); não aceite o lock que o bot editou à mão. Lock
que outro PR também mexeu e que o rebase "juntou sozinho" não está provado:
instalação limpa por ele (`npm ci`, `uv pip sync`) e portão de novo sobre a
combinação.

## 4. Verificar uma vez

1. Portão completo do projeto (o do `AGENTS.md`/CI) sobre o conjunto — nunca
   por bump.
2. **Catracas que dependem de versão:** se o projeto tem linha de base
   medida (ex.: lista de erros do pyright), um bump de biblioteca pode mudar a
   contagem **sem o código mudar**. Remeça no ambiente sincronizado com o
   `requirements` atualizado e explique no commit quais entradas mudaram e
   por quê. Nunca aumente um teto para "fazer passar" sem entender o erro novo.
3. Worktree: o `.venv` e os `node_modules` precisam refletir o lock **do
   lote** (um `.venv` próprio sincronizado; junction só para pacote que o lote
   não mexeu), e nada de `.env.local` sobrando de um teste no navegador —
   há testes que dependem da URL padrão.
4. Falhou? Reproduza, descubra se é o bump, o ambiente ou teste frágil;
   corrija o mínimo **por cima** do lote. Para isolar o culpado, use um
   worktree de rascunho e traga o resultado como pin, restrição ou correção —
   não desmonte o lote em merges individuais.

## 5. Commit e envio

```powershell
gh repo view --json defaultBranchRef --jq .defaultBranchRef.name
git commit <arquivos> -F msg.txt     # corpo com "Closes #N" de cada PR incorporado
```

`Closes #N` só fecha o PR quando o commit chega ao ramo padrão. Correções de
teste ou CI vão em commit separado. Envio, e depois
`gh run watch <id> --exit-status` no SHA enviado. Enviar e comentar em PR são
ações públicas: com o ok do usuário.

## 6. Todo PR tem destino

PR não incorporado (major, build quebrado, arquivo que não é dependência,
fonte suspeita) recebe **na própria página do PR** um comentário com o motivo
e então é **fechado** ou **ligado a uma issue** que acompanha a pendência.
Descrever só no relatório final não resolve: quem olha a lista de PRs precisa
ver a decisão lá.

## Relatório

- PRs fechados pelo commit (`#N`);
- versões diretas e transitivas (`de → para`), marcando quando ficou mais
  nova que a proposta do PR;
- linha de base de catraca remedida (o que mudou e por quê);
- portão local e CI no SHA;
- PRs não incorporados e o estado em que ficaram (comentado + fechado, ou
  issue #N);
- mudanças locais deixadas de fora de propósito.

---
Método inspirado na `pr-bump` de Fabio Akita (akitaonrails/my-skills); texto
próprio para pip, npm com vários lockfiles e GitHub Actions no Windows.

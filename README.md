# my-skills

As skills de **desenvolvimento** do Paulo: como trabalhar, revisar, testar,
entregar. Valem para qualquer projeto, então moram aqui, e não dentro de cada
repositório.

## O modelo

Uma fonte, vários agentes. Cada skill é uma pasta com um `SKILL.md`, e o
repositório é também um **marketplace de plugins**
(`.claude-plugin/marketplace.json`, um plugin por skill, `source` na própria
pasta). O Claude Code lê as skills pelo marketplace, no PC e na nuvem — uma
estrutura só, e a versão que vale é a do GitHub:

```
github.com/Paulo-Marcos/my-skills (main)
  ├─ claude.ai → sessões na nuvem               pr-audit:pr-audit
  └─ instalar.ps1 → Claude Code no PC           pr-audit:pr-audit
C:\DEV\my-skills\<skill> ──junction── ~\.agents\skills\<skill>  (Antigravity, Codex e afins)
```

O histórico do git mostra por que cada regra entrou — cada linha de skill
costuma ser a cicatriz de um erro.

Inspirado no [my-skills do Fabio Akita](https://github.com/akitaonrails/my-skills)
(o modelo de repositório único; o conteúdo das skills é próprio).

## O que fica fora daqui

- **Skills de um projeto só** (vocabulário do domínio, regras do produto):
  ficam no repositório do projeto. O que é específico de um projeto vem do
  `AGENTS.md` dele — as skills daqui mandam lê-lo, e ele tem precedência.
- **Skills de terceiros** instaladas por plugin ou por outro instalador (ex.:
  `caveman`): continuam onde o instalador as pôs.
- **Workspaces de avaliação** (`*-workspace/`) do skill-creator: ficam em
  `~\.claude\skills`, são rascunho de teste, não skill.

## Uso

```powershell
# instalar ou atualizar no PC (idempotente): marketplace no Claude Code,
# junctions em ~\.agents\skills
powershell -ExecutionPolicy Bypass -File instalar.ps1
```

- **Editou uma skill:** commit, `git push` e rode o `instalar.ps1` de novo; a
  sessão nova pega a versão. Para testar antes do push, carregue a pasta numa
  sessão só: `claude --plugin-dir C:\DEV\my-skills\<skill>`.
- **Skill nova:** crie a pasta com `SKILL.md` e a entrada no
  `marketplace.json`. O `pre-commit` recusa o commit quando os dois divergem.
- Cópia antiga com o mesmo nome em `~\.agents\skills` não é apagada: vai para
  `~\.claude\skills-backup\<data>\`.

**Cabeçalho em YAML válido.** O carregador de plugins é estrito: a
`epic-router` tinha `(ex.: docs/...)` na descrição sem aspas, o `: ` quebra o
YAML e ela sumia calada, enquanto a antiga junction a carregava. Valide com
`claude plugin validate .` e o `quick_validate.py` do `pre-commit`.

## Na nuvem

A sessão do Claude Code na nuvem não enxerga nada do PC; ela recebe os
plugins ativados na conta do claude.ai.

- **Ligar, uma vez:** em claude.ai/customize/plugins, *Add marketplace* com
  `Paulo-Marcos/my-skills`. O repositório é privado: autorize o app do Claude
  no GitHub quando o diálogo pedir, e marque *Sync automatically*. Depois,
  ative os plugins das skills que a nuvem deve ter.
- **Atualizar:** `git push` na `main`; cada sessão nova pega a versão do
  momento em que começa.
- **Não chega ao PC:** medido em 20/12, o marketplace ligado no claude.ai não
  aparece no Claude Code local; por isso o `instalar.ps1` o adiciona lá. Já os
  ZIPs enviados em "My Uploads" chegam aos dois lados e duplicam o plugin:
  apague-os.

## Skills de terceiros

Vieram de repositórios da comunidade e moravam dentro do gerador-cortes até
28/09/2026 (D-775). O `source:` no frontmatter de cada `SKILL.md` aponta a
origem; ao atualizar, compare com ela antes.

| Skill | Origem |
|---|---|
| `clean-code` | [ClawForge](https://github.com/jackjin1997/ClawForge) |
| `senior-frontend` | [alirezarezvani/claude-skills](https://github.com/alirezarezvani/claude-skills) |
| `ui-skills` | [ibelick/ui-skills](https://github.com/ibelick/ui-skills) |
| `react-best-practices`, `uncle-bob-craft` | comunidade (sem repositório declarado) |
| `remotion-best-practices` | Remotion (ver `metadata` no frontmatter) |
| `domain-driven-design` | própria |

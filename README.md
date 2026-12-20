# my-skills

As skills de **desenvolvimento** do Paulo: como trabalhar, revisar, testar,
entregar. Valem para qualquer projeto, então moram aqui, e não dentro de cada
repositório.

## O modelo

Uma fonte, vários agentes. Cada skill é uma pasta com um `SKILL.md`. O
`instalar.ps1` cria, em cada pasta de skills dos agentes, uma **junction** (o
link de pasta do Windows) por skill apontando para cá:

```
C:\DEV\my-skills\clean-code-review          ← a skill de verdade (versionada)
~\.claude\skills\clean-code-review  ──link──┘  (Claude Code)
~\.agents\skills\clean-code-review  ──link──┘  (Antigravity, Codex e afins)
```

Editou aqui, todos os agentes enxergam. O histórico do git mostra por que cada
regra entrou — cada linha de skill costuma ser a cicatriz de um erro.

Inspirado no [my-skills do Fabio Akita](https://github.com/akitaonrails/my-skills)
(o modelo de repositório único com links; o conteúdo das skills é próprio).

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
# instalar ou reparar os links (idempotente)
powershell -ExecutionPolicy Bypass -File instalar.ps1

# skill nova: crie a pasta com SKILL.md aqui, rode o instalar.ps1 e reinicie o agente
```

Uma cópia antiga com o mesmo nome no destino não é apagada: vai para
`~\.claude\skills-backup\<data>\`.

Junction, e não symlink, porque não exige administrador nem Modo de
Desenvolvedor e funciona para qualquer pasta num disco local.

## Na nuvem: o marketplace

A sessão do Claude Code na nuvem não enxerga o `~\.claude\skills` do PC. Por
isso este repositório também é um **marketplace de plugins**: o
`.claude-plugin/marketplace.json` lista um plugin por skill, e o `source` de
cada um é a própria pasta. Uma pasta com `SKILL.md` na raiz vale como plugin de
uma skill só, então nada precisa mudar de lugar.

- **Ligar, uma vez:** em claude.ai/customize/plugins, *Add marketplace* com
  `Paulo-Marcos/my-skills`. O repositório é privado: autorize o app do Claude
  no GitHub quando o diálogo pedir, e marque *Sync automatically*. Depois,
  ative os plugins das skills que a nuvem deve ter.
- **Atualizar:** `git push` na `main`. A sincronização é automática, e cada
  sessão nova pega a versão do momento em que começa.
- **Nome:** pelo plugin, a skill aparece como `<skill>:<skill>`
  (ex.: `pr-audit:pr-audit`).
- **Sem cópia em dobro no PC:** o claude.ai também sincroniza os plugins para o
  PC. Skill ativada lá e com junction aqui aparece duas vezes. Escolha uma
  origem por skill; para editar e testar antes do push, use
  `claude --plugin-dir C:\DEV\my-skills\<skill>`.
- **Skill nova:** acrescente a entrada no `marketplace.json`. O `pre-commit`
  recusa o commit quando uma pasta com `SKILL.md` está fora do manifesto, ou
  quando o manifesto lista uma pasta que não existe. Valide com
  `claude plugin validate .`.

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

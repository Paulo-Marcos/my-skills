# Alavancas reais de ativação de skills

Estas são as **únicas** alavancas que governam quando/se uma skill dispara no Claude Code.
Não há um roteador embutido: o modelo lê `name` + `description` de cada skill e decide
sozinho. Toda recomendação do `skill-router` precisa se apoiar em uma destas alavancas. Se a
necessidade não couber em nenhuma, diga ao usuário — não invente mecanismo.

Fontes oficiais (citar quando o usuário pedir embasamento):
- Agent Skills — overview e best-practices (platform.claude.com / docs.claude.com)
- Claude Code skills (code.claude.com/docs/en/skills)
- "Equipping agents for the real world with Agent Skills" (anthropic.com/engineering) — confirma que a ativação é emergente, sem dispatcher.

## 1. `description` (+ `when_to_use`) — o gatilho primário
A `description` do frontmatter é o que decide o disparo. Só ela e o `name` ficam sempre
carregados (nível 1 da progressive disclosure, ~100 tokens/skill). Regras de qualidade em
[auditing-and-evals.md](auditing-and-evals.md). No Claude Code há o campo opcional
`when_to_use` (frases-gatilho/exemplos), anexado à `description`.

- **Limite de orçamento**: no listing a `description`+`when_to_use` é truncada (~1.536 chars
  por skill, e mais ainda sob pressão de contexto). **Front-load os termos-gatilho** — o que
  vier no fim pode ser cortado.
- Alavanca para: precisão de disparo, desambiguação entre skills, conter excesso.

## 2. `paths:` — escopo→skill declarativo (o mais próximo de roteamento real)
Globs no frontmatter que **limitam a auto-ativação da skill a arquivos que casam**. É a forma
mais determinística de amarrar uma skill a um escopo de diretório.

```yaml
---
name: ef-core-data-architect
description: ...
paths:
  - "backend/src/Infrastructure/**"
  - "**/*DbContext.cs"
  - "**/migrations/**"
---
```
- Alavanca para: lacuna de cobertura por escopo de pasta; conter skill que só faz sentido
  numa subárvore (monorepo).
- Limite: depende do arquivo em foco; não cobre pedidos puramente conversacionais.

## 3. `skillOverrides` (settings.json) — disponibilidade por skill
Controla o **estado efetivo** de cada skill, não a inteligência de seleção.

```json
{
  "skillOverrides": {
    "expo:expo-deployment": "off",
    "some-noisy-skill": "name-only",
    "internal-only": "user-invocable-only"
  }
}
```
Estados: `on` | `name-only` (consultável só por nome) | `user-invocable-only` | `off`.
Vive em `~/.claude/settings.json` (global), `.claude/settings.json` (projeto) ou
`.claude/settings.local.json` (local, não versionado).
- Alavanca para: desligar skills irrelevantes ao projeto (reduz ruído e disputa de seleção);
  rebaixar uma skill barulhenta sem apagá-la.

## 4. `permissions … Skill(nome)` — allow/deny de invocação
Regras de permissão podem permitir/negar a invocação de uma skill específica. Útil para
**travar** uma skill perigosa/fora de escopo de forma dura.
- Alavanca para: gatilho largo demais que você quer barrar com garantia, não só desencorajar.

## 5. `disable-model-invocation: true` (frontmatter) — manual-only
Remove a `description` do contexto do modelo: a skill só roda quando o usuário a chama
explicitamente (`/nome`). Diferente de `user-invocable: false`, que a torna conhecimento de
fundo só para o modelo.
- Alavanca para: skill útil mas ruidosa que deve existir só sob demanda.

## 6. Regras de roteamento no `CLAUDE.md`
`CLAUDE.md` é doc sempre-carregada; instruções nele **orientam** a seleção ("ao trabalhar em
`backend/Domain`, prefira `ddd-implementation`; para revisão estrutural use
`clean-architecture-guardian`; evite `frontend-design` aqui"). Não é um dispatcher — é texto
que o modelo lê — mas é a forma legível de codificar desambiguação e prioridade.
- Alavanca para: desambiguar skills do mesmo escopo; declarar prioridade; documentar o mapa.

## 7. Hooks e subagents (avançado, casos de borda)
- **Hooks** (settings.json / `hooks:` no frontmatter): aplicação **determinística** em torno
  de eventos de ferramenta — não "escolhem" skill por raciocínio, disparam por evento. Use
  quando precisar garantir um comportamento, não sugeri-lo.
- **Subagents**: uma skill com `context: fork` roda como subagente; um subagente pode
  **pré-carregar** skills (corpo injetado no início, ignorando o disparo por `description`).
  É o único ponto em que conteúdo de skill entra sem decisão de gatilho.

## Mapa rápido: problema → alavanca
| Sintoma | Alavanca primária |
|---|---|
| Skill certa não dispara em frases naturais | `description`/`when_to_use` (termos) |
| Skill deve agir só numa pasta/escopo | `paths:` |
| Skill irrelevante ao projeto faz ruído | `skillOverride: off`/`name-only` |
| Duas skills competem pelo mesmo escopo | `description` mais específica + regra no CLAUDE.md |
| Skill dispara fora de hora (desenfreada) | `description` mais estreita; se grave, `permissions Skill()` ou `disable-model-invocation` |
| Garantir comportamento, não sugerir | hook |

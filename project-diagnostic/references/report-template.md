# Template do relatório consolidado + exemplo

Grave em `docs/diagnostico/diagnostico-<AAAA-MM-DD>.md`. No chat, mostre só o **Resumo
executivo** + os 3–5 itens mais urgentes + o caminho do arquivo.

## Template (use exatamente esta estrutura)

```
# Diagnóstico do projeto — <nome>  ·  <AAAA-MM-DD>

## Resumo executivo
<1 parágrafo: estado geral do projeto nas lentes avaliadas.>

## Cobertura das skills
| Skill planejada | Invocada? | Status | Nº de achados |
|---|---|---|---|
<uma linha por skill confirmada — prova de que nenhuma foi ignorada>

## Prioridades (todas as severidades ALTAS, agrupadas por tema)
| # | severidade | tema | achado | skill | arquivo:linha | próximo passo |
|---|---|---|---|---|---|---|

## Achados por skill
### skill-router
<seção retornada pelo subagente, sem reformatar>

### clean-architecture-guardian
<...>

### clean-code-review
<...>

### open-source-readiness
<...>

### proposal-architect
<...>

### conventional-commit-gitmoji
<...>

## Pontos a confirmar
<itens sem evidência suficiente — dúvidas a validar com o usuário, não afirmações>

## Próximos passos sugeridos
<lista curta e priorizada; cada item aponta a skill específica que faria a correção —
lembrando que ESTE diagnóstico não corrige nada>
```

## Regras de consolidação
- **Ordene por severidade**: a tabela de Prioridades reúne todos os achados `alta` de todas
  as skills, agrupados por tema (ex.: "fronteira de camada", "prontidão CI", "padrão de
  commit"), para o usuário ver o que dói primeiro sem ler tudo.
- **Não reescreva os achados** dos subagentes; agregue e ordene.
- **Nada de correção**: a seção de próximos passos só **aponta** qual skill específica
  resolveria cada item (ex.: "→ `ef-core-data-architect` para a migration"), respeitando que
  o diagnóstico é read-only.
- **Sem segredos/dados reais** no texto.

## Exemplo enxuto (ilustrativo)

```
# Diagnóstico do projeto — Controle de Investimentos · 2026-06-22

## Resumo executivo
Projeto em fase de especificação (docs/), arquitetura bem definida no ADR-0001. Maior risco
está na prontidão para GitHub (sem CI rodando testes) e em duas regras de commit não seguidas
no histórico recente. Arquitetura e legibilidade sem achados altos — esperado, ainda há pouco
código.

## Cobertura das skills
| Skill | Invocada? | Status | Achados |
|---|---|---|---|
| skill-router | sim | ok | 2 |
| clean-architecture-guardian | sim | sem-achados | 0 |
| clean-code-review | sim | sem-achados | 0 |
| open-source-readiness | sim | ok | 3 |
| proposal-architect | sim | ok | 1 |
| conventional-commit-gitmoji | sim | ok | 2 |

## Prioridades (severidade ALTA)
| # | sev | tema | achado | skill | arquivo:linha | próximo passo |
|---|---|---|---|---|---|---|
| 1 | alta | CI | Sem workflow que rode `dotnet test` | open-source-readiness | (ausente) | → open-source-readiness para andaimar ci.yml |
| 2 | alta | commit | Commits misturando docs+config sem split | conventional-commit-gitmoji | git log | → conventional-commit-gitmoji ao próximo commit |
...
```

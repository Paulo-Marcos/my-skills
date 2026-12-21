---
name: skill-router
description: >-
  Skill norteadora que MAPEIA quais skills devem estar ativas em cada escopo de um
  projeto e AUDITA se disparam certo — nem de menos (útil que nunca ativa) nem
  desenfreada (ativa fora de hora). Detecta os escopos (domínio/DDD, dados/EF,
  frontend, testes, ADR/docs, fluxo), inventaria as skills e entrega um MAPA
  escopo→skills e um RELATÓRIO com achados classificados (lacuna, gatilho fraco,
  sobreposto, largo demais) e diffs propostos — só recomenda, aplica com confirmação.
  Use SEMPRE que quiser organizar/disciplinar o uso das skills, perguntar "que skills
  usar neste escopo", investigar "por que tal skill (não) dispara", dizer "minhas
  skills ativam demais/de menos", ou auditar a configuração — mesmo sem dizer
  "roteamento" ou "auditoria". NÃO é dispatcher de runtime (o disparo é emergente de
  name+description). Para criar/otimizar UMA skill use skill-creator; para virar uma
  ideia em brief use skill-prompt-builder.
---

# skill-router — Mapeamento e auditoria de ativação de skills

## O que esta skill faz (e o que NÃO faz)

Esta é uma skill **norteadora**: ela não executa o trabalho de domínio do projeto — ela
organiza **como as outras skills são ativadas**. Dado um projeto, ela responde a duas
perguntas, em dois **modos**:

- **Modo MAPEAR** → "Quais skills devem estar ativas em cada escopo deste projeto, e por
  qual alavanca?" Produz um **Mapa escopo→skills**.
- **Modo AUDITAR** → "A configuração atual faz as skills dispararem certo?" Produz um
  **Relatório de auditoria** com achados classificados e correções.

### A verdade que fundamenta tudo (não invente um dispatcher)

Não existe roteador embutido no Claude Code. O disparo de uma skill é **emergente**: o
modelo lê `name` + `description` de cada skill e decide sozinho se consulta aquela skill.
Portanto **"ativação inteligente por escopo" se constrói com alavancas reais**, não com um
despachante mágico. As alavancas são:

| Alavanca | Onde | Efeito |
|---|---|---|
| `description` / `when_to_use` | frontmatter da SKILL.md | É *o* gatilho. Precisão de disparo. |
| `paths:` (globs) | frontmatter | Auto-ativa a skill **só** em arquivos que casam → escopo→skill declarativo |
| `skillOverrides` | `settings.json` | `on` / `name-only` / `user-invocable-only` / `off` por skill |
| `permissions: Skill(nome)` | `settings.json` | allow/deny da invocação |
| `disable-model-invocation: true` | frontmatter | torna a skill manual-only (silencia ruído) |
| Regra no `CLAUDE.md` | doc sempre-carregada | "ao trabalhar em X, prefira a skill Y" |

Detalhe e sintaxe de cada alavanca em
[references/activation-mechanisms.md](references/activation-mechanisms.md). **Nunca proponha
um mecanismo que não esteja nessa lista** — se a doc não suporta, diga ao usuário em vez de
inventar.

### Fronteira com skills vizinhas
- **Criar / otimizar UMA skill** (incl. o loop de otimização de `description`) → `skill-creator`.
  Esta skill **encaminha** para lá quando o conserto exige tuning rigoroso (ver abaixo).
- **Transformar uma ideia em brief de skill** → `skill-prompt-builder`.
- `skill-router` opera no **portfólio**: o conjunto de skills × os escopos do projeto.

## Regras de conduta (inegociáveis)

1. **Diagnostica; não muda config sozinha.** O artefato é um mapa + relatório. Mudanças em
   `description`/frontmatter, `settings.json` ou `CLAUDE.md` saem como **diffs propostos** e
   só são aplicados **após confirmação explícita** do usuário (coerente com a regra de UX de
   confirmar ações que alteram configuração).
2. **Respeita e estende o que já existe.** Se houver `CLAUDE.md`, ADRs ou um fluxo de tarefas
   (ex.: família `guia:*`, `.guia/`), leia-os como **fonte de verdade** e encaixe o roteamento
   nessas regras — nunca compita com elas.
3. **Toda recomendação cita evidência.** Cada achado aponta o arquivo/campo e o texto exato
   (a `description` fraca, o `skillOverride`, etc.). Sem evidência → marque como "ponto a
   confirmar", não afirme.
4. **Saída na língua do usuário** (docs/UI); identificadores e nomes de skill em inglês.

## Fundação compartilhada (rode antes de qualquer modo)

Os dois modos partem do mesmo levantamento. Faça os dois passos e mostre o resultado antes
de produzir o artefato final.

### Passo 1 — Inventariar as skills disponíveis
Enumere as skills e leia o frontmatter relevante de cada uma (não confie só no que aparece
no contexto — o frontmatter tem campos que o listing esconde, como `paths`).

- Skills de usuário: `~/.claude/skills/*/SKILL.md`
- Skills do projeto: `.claude/skills/*/SKILL.md`
- Skills de plugin e **built-in**: aparecem no listing (prefixo `plugin:skill` ou nome simples,
  ex.: `claude-api`, `caveman*`, `code-review`). **Inclua-as** — uma skill ruidosa costuma ser
  de plugin/built-in, não de usuário.
- Config: `~/.claude/settings.json`, `.claude/settings.json`, `.claude/settings.local.json`
  → extraia `skillOverrides` e regras `permissions … Skill(nome)`
- **Convenções documentadas do projeto**: leia o `CLAUDE.md`/ADRs em busca de regras com que um
  gatilho de skill possa **colidir** (estilo de commit, fase atual "só-docs", proibições). Uma
  skill pode disparar contra uma convenção, não só contra outra skill — registre isso para a
  auditoria.

Para cada skill capture: `name`, `description`, `when_to_use`, `paths`,
`disable-model-invocation`, `user-invocable`, e o estado efetivo (on/name-only/off).
Comando útil para localizar os arquivos: `Glob **/SKILL.md`. Leia o frontmatter com `Read`.

### Passo 2 — Detectar os escopos do projeto
Leia os sinais e derive os **escopos de trabalho** presentes. Sinais (catálogo completo e
heurísticas em [references/scope-detection.md](references/scope-detection.md)):

- Manifestos/stack: `*.csproj`, `package.json`, `requirements.txt`, `go.mod`, `pom.xml`…
- Estrutura de pastas: `Domain/`, `Infrastructure/`, `migrations/`, `components/`, `tests/`…
- Docs canônicas: `CLAUDE.md`, `AGENTS.md`, `docs/adr/`, especificações
- Fluxo/automação: `.guia/`, `.github/workflows/`, hooks
- O próprio inventário de skills (uma família forte de skills sinaliza um escopo importante)

Apresente a lista de escopos detectados e confirme com o usuário se algum falta/sobra antes
de seguir. Dúvida sem evidência → registre como "ponto a confirmar".

## Modo MAPEAR

Para cada escopo detectado, decida: quais skills **devem ativar**, quais **devem ser
evitadas** ali (para conter o uso desenfreado), e **por qual alavanca** isso se sustenta.
Critérios de relevância: casar os sinais do escopo com o domínio declarado na `description`
da skill; preferir a skill mais específica quando várias competem.

Saída — **use exatamente este template**:

```
# Mapa de roteamento de skills — <projeto>

## Escopos detectados
<lista curta, 1 linha cada, com a evidência>

## Mapa escopo → skills
| Escopo | Sinais de detecção | Skills a ATIVAR | Skills a EVITAR | Alavanca | Justificativa |
|---|---|---|---|---|---|
| <escopo> | <arquivos/pastas> | <skill(s)> | <skill(s)> | <description/paths/skillOverride/CLAUDE.md> | <por quê> |

## Regras de roteamento sugeridas para o CLAUDE.md
<bloco de texto pronto para colar, "ao trabalhar em X, prefira a skill Y; evite Z">
(apresentar como diff proposto — aplicar só com confirmação)
```

Escolha da alavanca: skill com escopo bem ligado a um diretório → sugira `paths:`; skill
irrelevante ao projeto inteiro → `skillOverride: off`/`name-only`; desambiguação entre duas
skills do mesmo escopo → regra no `CLAUDE.md` + descrição mais específica. Ver
[references/activation-mechanisms.md](references/activation-mechanisms.md).

## Modo AUDITAR

Compare a configuração **atual** com o mapa ideal e levante achados. Classifique cada um em
uma das quatro classes (definição, detecção e correção em
[references/auditing-and-evals.md](references/auditing-and-evals.md)):

- **Lacuna de cobertura** — escopo sem skill relevante, ou skill relevante desligada/`name-only`.
- **Gatilho fraco** — `description` sem os termos que o usuário diria → a skill não dispara.
- **Gatilho sobreposto** — duas+ skills competem pelos mesmos termos/escopo → seleção ambígua.
- **Gatilho largo demais** — `description` genérica que dispara fora do escopo (desenfreado).

> **Cobertura de ângulos (não deixe escapar):** além das skills de usuário, audite (a) colisões
> de skills **built-in/plugin** com as **convenções do projeto** (ex.: uma skill que dispara ao
> escrever commits contra um padrão de commit documentado; skills de código numa fase só-docs);
> (b) o **anti-padrão de `description` *pushy*** repetido ("Use SEMPRE…", "dispara mesmo sem…")
> que infla o disparo de várias skills ao mesmo tempo; (c) **skill global acoplada a um único
> projeto** (description que cita o nome do projeto mas vive em `~/.claude/skills`, logo fica
> fraca nos outros repos). Heurísticas em
> [references/auditing-and-evals.md](references/auditing-and-evals.md).

Saída — **use exatamente este template**:

```
# Auditoria de ativação de skills — <projeto>

## Resumo
<n achados: x lacunas, y fracos, z sobrepostos, w largos. Estado geral em 1 parágrafo.>

## Achados
| # | Severidade | Classe | Skill / Escopo | Evidência (arquivo:campo + trecho) | Ação concreta | Verificação |
|---|---|---|---|---|---|---|
| 1 | alta/média/baixa | <classe> | <skill> | <description atual / skillOverride> | <diff / paths / lever> | <query should / should-not> |

## Diffs propostos
<para cada ação: o bloco antes/depois do frontmatter, settings.json ou CLAUDE.md>
(aplicar só com confirmação)

## Encaminhamentos
<itens que pedem o loop rigoroso de tuning → skill-creator (ver abaixo)>
```

Cada achado precisa de **ação concreta** (não "considere melhorar"): o diff da `description`,
o `paths:` a adicionar, o `skillOverride` a setar, a regra de `CLAUDE.md`. E uma
**verificação**: pelo menos uma query *should-trigger* e uma *should-not-trigger* (near-miss)
que comprovem o conserto empiricamente. Design dessas queries em
[references/auditing-and-evals.md](references/auditing-and-evals.md).

## Encaminhar para o skill-creator

Quando o conserto for "a `description` desta skill precisa de tuning rigoroso", **não
reinvente o loop** — encaminhe: o `skill-creator` tem um otimizador de `description` que gera
queries should/should-not, mede a taxa de disparo (cada query 3×, split 60/40 train-test) e
propõe edições selecionando pela nota de teste. Esta skill entrega o **diagnóstico e as
queries-semente**; o `skill-creator` roda a otimização. Diga isso explicitamente ao usuário.

## Exemplo completo

Um exemplo ponta-a-ponta (projeto .NET + React com DDD), com o Mapa e o Relatório
preenchidos e diffs de exemplo, está em
[references/worked-example.md](references/worked-example.md). Leia-o quando precisar calibrar
o nível de detalhe e o tom dos artefatos.

## Checklist antes de entregar
- [ ] Inventário de skills + estados efetivos levantado (não só o listing).
- [ ] Escopos detectados confirmados com o usuário.
- [ ] Toda alavanca proposta existe na tabela de mecanismos reais (nada inventado).
- [ ] Cada achado tem severidade, evidência citada, ação concreta e verificação should/should-not.
- [ ] Mudanças saíram como diffs propostos; nada aplicado sem confirmação.
- [ ] Regras existentes (CLAUDE.md/ADR/guia) respeitadas, não substituídas.

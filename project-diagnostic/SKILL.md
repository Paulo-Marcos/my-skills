---
name: project-diagnostic
description: >-
  Skill ORQUESTRADORA que roda um diagnóstico geral do projeto acionando, em
  paralelo, as skills genéricas/transversais já existentes (skill-router,
  clean-architecture-guardian, clean-code-review, open-source-readiness,
  proposal-architect, conventional-commit-gitmoji) — cada uma em ÂNGULO DE
  AVALIAÇÃO (read-only): o que está adequado, o que melhorar, que problemas
  existem — e consolida tudo num relatório único (arquivo + resumo no chat). NÃO
  implementa, NÃO refatora, NÃO cria commit/ADR; só avalia o projeto. Trabalha em
  DUAS FASES: primeiro PLANEJA e APRESENTA a lista de skills e PEDE CONFIRMAÇÃO;
  só depois EXECUTA. Use SEMPRE que o usuário pedir "rodar diagnóstico do
  projeto", "checkup/check-up geral", "auditoria geral", "passar as skills (genéricas)
  no projeto", "o que está pendente/saudável aqui", "raio-x do repositório", "como
  está meu projeto" — mesmo sem dizer "diagnóstico". NÃO use para rodar UMA skill
  isolada, nem para implementar/corrigir/refatorar/commitar (aí use a skill
  específica). Diferente de skill-router (que mapeia/audita a ATIVAÇÃO das skills);
  esta EXECUTA as skills para avaliar o PROJETO.
---

# project-diagnostic — Diagnóstico orquestrado do projeto

## O que esta skill faz (e o que NÃO faz)

Esta é uma skill **centralizadora**: ela não executa trabalho de domínio nem escreve
código. Ela **coordena** as skills genéricas/transversais já instaladas, faz cada uma
**avaliar o estado atual do projeto** sob a sua lente, e **consolida** os achados num
diagnóstico único.

**Postura inegociável — read-only / avaliativa.** Todas as skills orquestradas rodam para
**avaliar**, nunca para produzir artefato. Em concreto: **não** criar/alterar código, **não**
fazer `git commit`, **não** escrever um ADR novo, **não** rodar migrations, **não** mexer em
config. Mesmo skills que normalmente *produzem* algo (ex.: `conventional-commit-gitmoji`,
`proposal-architect`) entram aqui só para responder *"pelo contexto deste projeto, isto está
adequado? o que dá para melhorar? que problemas existem?"*. Se um subagente tentar produzir
artefato em vez de avaliar, o achado é inválido — reexecute pedindo só a avaliação.

**Não dispare** esta skill para: rodar **uma** skill isolada; implementar, corrigir,
refatorar ou commitar (use a skill específica do escopo). Para mapear/auditar **como as
skills disparam** (e não avaliar o projeto), use `skill-router`.

## Por que duas fases (planejar → confirmar → executar)

O usuário precisa **ver e ajustar** o conjunto antes do gasto de um fan-out de subagentes, e
a auto-detecção pode errar. Por isso **nunca execute direto**: primeiro monte o plano,
apresente-o, e **só prossiga após o "ok"**. Isso também é a regra de UX do projeto (confirmar
antes de ações custosas/que produzem artefato).

---

## FASE 1 — Planejar e confirmar (gate obrigatório)

### Passo 1.1 — Inventariar as skills disponíveis
Não confie só no listing do contexto — leia o frontmatter (campos como `paths` ficam
escondidos). Enumere:
- Projeto: `.claude/skills/*/SKILL.md`
- Usuário: `~/.claude/skills/*/SKILL.md`
- Plugin/built-in: aparecem no listing.

Capture de cada uma: `name`, `description`. Use `Glob **/SKILL.md` + `Read` no frontmatter.

### Passo 1.2 — Classificar (genérica/diagnóstica vs. implementação)
Só entram skills **transversais/avaliativas**. **Excluir sempre** as de produção de código
(elas não "avaliam o projeto", elas *fazem* o trabalho de uma etapa):

> **Lista de bloqueio (nunca orquestrar):** `ddd-implementation`, `csharp-craft`,
> `tdd-dotnet`, `tdd-react`, `ef-core-data-architect`, `react-frontend-engineer`,
> `ux-usability`, qualquer skill do **plugin Expo**, e qualquer skill cuja `description`
> diga que *escreve/implementa/refatora/gera código ou testes*.

Critério de inclusão (a skill **avalia/audita/revisa** algo do projeto sem produzir
artefato) e a lista detalhada com o **ângulo diagnóstico de cada uma** estão em
[references/skills-catalog.md](references/skills-catalog.md). Leia esse arquivo antes de
montar o plano.

**Núcleo fixo (sempre proposto, quando instalado):**
`skill-router` · `clean-architecture-guardian` · `clean-code-review` ·
`open-source-readiness` · `proposal-architect` · `conventional-commit-gitmoji`.

> Esta é uma skill **global** (roda em qualquer repositório). Confira no inventário do Passo
> 1.1 quais skills do núcleo estão **realmente instaladas** neste projeto/usuário. Se alguma
> faltar, **marque-a como "ausente"** no plano (não a invente nem a substitua às cegas) e
> proponha só as presentes. Case também o núcleo com os escopos detectados: skill irrelevante
> à stack deste repo pode ser apresentada como opcional, não no núcleo.

**Auto-detectadas (sugerir, nunca forçar):** outras transversais/avaliativas encontradas no
inventário (ex.: `convention-harvester`, `delivery-report`, ou qualquer skill nova que case o
critério do catálogo). Marque-as como "sugestão" — entram só se o usuário aceitar.

### Passo 1.3 — Apresentar o plano e PARAR
Mostre ao usuário, e **aguarde confirmação** antes de qualquer execução:

```
# Plano de diagnóstico — <projeto>  (<AAAA-MM-DD>)

## Skills que vou executar (núcleo)
| Skill | Ângulo de avaliação neste projeto |
|---|---|
| skill-router | ... |
| ... | ... |

## Sugeridas pela auto-detecção (confirmar)
| Skill | Por que pode ajudar | Incluir? |
|---|---|---|

## Excluídas (implementação / fora de escopo)
<lista curta com o motivo>

## Saída
Relatório em `docs/diagnostico/diagnostico-<AAAA-MM-DD>.md` + resumo no chat.

> Confirma esta lista (ou ajuste: tire/acrescente skills) para eu executar?
```

Não avance sem resposta. Se o usuário ajustar, reflita o ajuste e siga.

---

## FASE 2 — Executar em paralelo e consolidar

### Passo 2.1 — Fan-out: um subagente por skill
Dispare **um subagente isolado para cada skill confirmada**, todos no mesmo turno
(paralelo), respeitando o limite de concorrência do ambiente. Cada subagente recebe um prompt
que **o obriga a invocar explicitamente a skill** (o disparo dentro de subagente é menos
garantido que no thread principal — não confie na ativação emergente) e a devolver **saída
estruturada**. O template exato do prompt está em
[references/subagent-prompts.md](references/subagent-prompts.md) — use-o; ele já carrega a
postura read-only, a instrução de invocar a skill pelo nome, e o formato de retorno.

Forma do retorno de cada subagente (uma seção pronta para colar no relatório):
- `skill`, `status` (ok | sem-achados | falhou),
- lista de achados: **severidade** (alta/média/baixa), descrição, **arquivo:linha** quando
  houver, **fonte/regra** (RN-xx, D-xxx, capítulo, princípio), e **próximo passo concreto**.

### Passo 2.2 — Checklist de cobertura (defesa contra skill ignorada)
Antes de fechar, verifique **explicitamente** que **toda** skill do plano confirmado retornou
uma seção. Monte esta tabela e **bloqueie o fechamento** se algo faltar:

```
| Skill planejada | Subagente disparado? | Skill realmente invocada? | Seção recebida? |
```

Se uma skill não foi invocada (o subagente respondeu sem usar a ferramenta Skill) ou não
retornou seção, **reexecute aquele subagente** com o template reforçado antes de consolidar.
Nunca entregue um diagnóstico "parcial silencioso" — ou todas cobertas, ou o relatório diz
claramente qual faltou e por quê.

### Passo 2.3 — Consolidar
Grave o relatório em `docs/diagnostico/diagnostico-<AAAA-MM-DD>.md` por padrão (crie a pasta
se não existir). Se o repo não tiver `docs/`, use `diagnostico/diagnostico-<AAAA-MM-DD>.md` na
raiz — e confirme o caminho no gate da Fase 1. Mostre também o **resumo executivo no chat**. Use o template de
[references/report-template.md](references/report-template.md) — uma seção por skill + uma
visão geral priorizada (achados de severidade alta primeiro, agrupados por tema). O resumo no
chat traz só: estado geral em 1 parágrafo, os 3–5 itens mais urgentes, e o caminho do arquivo.

---

## Regras de conduta

1. **Read-only.** O diagnóstico nunca altera o projeto. A única escrita permitida é o próprio
   arquivo de relatório (em `docs/diagnostico/` ou no caminho confirmado no gate).
2. **Confirma antes de executar.** A Fase 2 só roda após o "ok" da Fase 1.
3. **Cobertura comprovada.** Cada skill confirmada tem de aparecer no checklist como
   efetivamente invocada e com seção retornada.
4. **Evidência sempre.** Todo achado cita arquivo:linha/campo e a fonte (RN-xx, D-xxx,
   capítulo de Clean Code, princípio SOLID, artigo). Sem evidência → "ponto a confirmar".
5. **Segurança.** Nunca leia/exponha/versiona segredos, `.env`, tokens, chaves ou dados
   reais (planilhas/dumps/fixtures sensíveis); o relatório não transcreve esses conteúdos.
   Se o projeto declarar caminhos sensíveis (ex.: no `CLAUDE.md`/`.gitignore`), respeite-os.
6. **Saída em português**; identificadores/nomes de skill em inglês.

## Checklist antes de entregar
- [ ] Inventário lido do frontmatter (não só do listing).
- [ ] Lista de bloqueio aplicada (nenhuma skill de implementação no plano).
- [ ] Plano apresentado e **confirmado** pelo usuário (gate da Fase 1).
- [ ] Um subagente por skill, cada um instruído a **invocar a skill explicitamente** e a só
      **avaliar** (read-only).
- [ ] Checklist de cobertura preenchido; nenhuma skill ignorada em silêncio.
- [ ] Relatório gravado em `docs/diagnostico/` + resumo executivo no chat.
- [ ] Nenhum segredo/dado real exposto.

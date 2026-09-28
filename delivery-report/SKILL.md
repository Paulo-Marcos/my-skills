---
name: delivery-report
description: >-
  Protocolo de ENTREGA: define COMO o agente fecha a resposta sempre que conclui um
  marco ou uma tarefa de desenvolvimento, com um relatório fixo de 3 partes — (1)
  resumo claro do que foi feito (mudança + porquê + arquivo:linha + regra de negócio
  quando houver), (2) como validar (os comandos de validação DO PROJETO, lidos do
  AGENTS.md/CLAUDE.md — pytest, ruff, dotnet test, vitest… — com o resultado
  esperado, e a conferência contra a fonte de verdade do domínio quando o projeto
  tem uma) e (3) feito vs. faltando comparado ao combinado, com pontos a confirmar e
  próximo passo. Quando a mudança externaliza/remove/move algo, o relatório traz
  ainda a prova de não-regressão em PROD (diff de saída antes→depois) e as ações
  manuais que o operador precisa executar em produção. As seções mapeiam 1:1 para os
  campos do `guia:ready` (summary/file/validation/pending). Use ao terminar de
  implementar/alterar algo substantivo e for reportar de volta — mesmo sem o usuário
  pedir "relatório" — e quando pedirem "resumo do que foi feito", "como valido
  isso?", "o que falta?", "isso está pronto?", "fecha essa tarefa", "pode dar
  ready". Funciona com ou sem o Guia Fluxo ativo (sem tarefa, usa o combinado no
  chat). NÃO use para micro-edições triviais, respostas puramente conversacionais,
  nem como substituto de fazer o trabalho — é a CAMADA DE FECHAMENTO, complementar
  às skills guia:ready/guia:finish (esta gera o conteúdo; o `ready` registra).
---

# delivery-report — Protocolo de entrega

Esta skill **conduz o fechamento** de uma entrega. Ela não descreve "boas práticas
de comunicação": ela impõe um **relatório fixo** que o agente anexa ao final da
resposta sempre que termina um marco. O objetivo é que toda entrega chegue ao
usuário **verificável** — não "confie em mim, ficou pronto", e sim "aqui está o que
mudou, **assim você confere**, e isto ainda falta".

> Por que isso importa: um "Definition of Done" só vale se cada item tiver
> **pass/fail claro** e separar **"eu já rodei e passou"** de **"você ainda precisa
> conferir"**. Relatórios narrativos escondem buracos; este formato os expõe. E
> como o `guia:ready` já coleta exatamente `summary/file/validation/pending`, o
> relatório vira o **rascunho do handoff** — escrever uma vez serve aos dois.

## Quando usar
Ao **terminar um marco ou uma tarefa**: uma regra de domínio, um caso de uso, um
endpoint, um componente/tela, uma migration, um conjunto coeso de mudanças. Também
quando pedirem "resumo do que foi feito", "como valido isso?", "o que falta?",
"isso está pronto?", "fecha a tarefa" ou antes de um `ready`/`finish`.

## Quando NÃO usar
- **Micro-edição** (renomear variável, corrigir typo, 1 linha óbvia) → uma frase
  basta; relatório completo aqui é ruído. Veja "Formato curto" abaixo.
- **Resposta conversacional / pergunta** (explicar um conceito, decidir arquitetura,
  responder "onde está X") → não houve entrega para reportar.
- **No meio do trabalho** → o relatório é **fechamento**, não narração de progresso.

---

## O gatilho, de forma concreta

Dispare ao cruzar uma destas linhas de chegada — **não** a cada arquivo salvo:
- O comportamento que o usuário pediu agora **funciona** (ou o teste que o prova
  está verde).
- Uma fatia combinada da tarefa `.guia` ativa foi **concluída**.
- O usuário sinaliza fim ("pode fechar", "ready", "terminou isso?").

Na dúvida entre "marco" e "micro-edição": se há **algo para validar**, é marco.

---

## O TEMPLATE FIXO (o coração — siga exatamente)

Anexe ao final da resposta, **depois** de explicar o trabalho. Use estas 4 seções
(a 4ª só quando há tarefa `.guia` ou ao promover para `ready`). Omita uma linha
quando ela não se aplica — nunca a preencha com enchimento.

```markdown
## ✅ O que foi feito
- <mudança em 1 linha> — <por quê> (`caminho/arquivo:42`)  · RN-xx (se aplicável)
- **Decisões:** <o que foi decidido e a razão, se houve escolha não óbvia>

## 🔍 Como validar
**Automático (rodei e passou):**
- `<comando de validação do projeto>` → esperado: <resultado> (ex.: `pytest tests/x.py` → 12 passed)
**Manual (você confere em uso real):**
1. <passo concreto> → esperado: <resultado observável>
**Não-regressão em PROD (quando a mudança externaliza/remove/move algo):**
- <saída ANTES> → <saída DEPOIS> — prova de que a produção segue idêntica
  (ex.: render antes/depois com os mesmos overlays; payload do endpoint idêntico;
   hash/screenshot igual). Sem esse diff, "não regrediu" é promessa, não prova.
**Contra a fonte de verdade do domínio (se o projeto tiver):** <referência> = <valor esperado>

## 📋 Feito vs. faltando — combinado: <F-NNN/I-NNN ativa | "acordado no chat">
- [x] <item entregue>
- [ ] <item pendente> — <próximo passo / por que ficou de fora>
**Ações do operador em PROD (antes de concluir):** passos manuais que só o dono
executa para não regredir — cada um vira um `--pending` no ready.
- [ ] <ação concreta em PROD> → como conferir que surtiu efeito
  (ex.: criar `instance/channels/<ativo>/editorial/mascote.yaml`; materializar `public/mascote`)
**Pontos a confirmar:** <dúvida sem evidência na fonte>
**Próximo passo sugerido:** <a ação mais útil agora>
**CHANGELOG:** <entrada adicionada em `[Unreleased]` | "projeto não mantém CHANGELOG.md — não aplicável">

## ↪ Pronto para `ready` (Guia Fluxo)
`summary:` … `| file:` … `| validation:` … `| pending:` …
```

### Regras por seção (o que separa um relatório forte de um genérico)

**✅ O que foi feito** — concreto e rastreável.
- Cada item: *o que mudou + por quê + `arquivo:linha`*. Linha clicável > prosa vaga.
- Cite a **regra de negócio** (RN-xx ou o equivalente do projeto) quando a mudança
  implementa uma — toda regra implementada aponta sua origem.
- "Decisões" só quando houve uma escolha não óbvia (ex.: arredondamento
  meio-para-cima, um fallback). Sem escolha → omita a linha.

**🔍 Como validar** — a parte que mais falha. Separe sempre os dois tipos:
- **Automático (rodei e passou):** comandos **reais e executáveis** que você de fato
  rodou, com o **resultado esperado**. Os comandos são **os do projeto**: leia o
  portão de qualidade no `AGENTS.md`/`CLAUDE.md` (ou o CI) e use o recorte que casa
  com o que você tocou — `pytest tests/…`, `ruff check`, `dotnet test --filter …`,
  `npx vitest run …`. Não invente comandos nem prometa testes que não rodou.
- **Confira o diff real antes de reportar arquivos:** antes de listar os arquivos
  mudados no relatório (e antes de passar `--file` para o `guia:ready`), rode
  `git status --porcelain` e/ou `git diff --stat` (staged e unstaged) e confirme
  que a lista bate **exatamente** com o que você pretende reportar. Qualquer
  arquivo fora do escopo da entrega deve ser resolvido antes de reportar —
  devolvido ao stage (`git restore --staged <arquivo>`) ou investigado — nunca
  reportado como "feito" sem explicação. Isso importa especialmente em working
  tree compartilhada (o `git add -A` do `guia:ready`/`guia:finish` pode arrastar
  mudanças de outra frente concorrente): nunca passe um `--file` que não reflita
  o diff real do commit.
- **Correção de defeito traz o teste de regressão com antes/depois:** o teste
  que reproduz o bug, dizendo que **falhou antes** da correção (e por quê) e
  **passa depois**. Sem ele, "corrigido" é promessa. Quando o teste é
  impossível (glitch visual, timing de hardware), diga isso e descreva a
  checagem manual que o substitui. Portão ou regra nova, que não tem "antes"
  para falhar, se prova por mutação: introduza a violação, veja o portão
  barrar, reverta.
- **Manual (o usuário confere em uso real):** passos numerados com **resultado
  observável** — abrir a tela X, fazer a ação Y, ver Z aparecer. É o que o `ready` chama de `--pending`.
- **Não-regressão em PROD:** obrigatória quando a mudança tira algo do lugar —
  externaliza para `instance/`, remove um default, move um asset. O relatório traz o
  diff de saída **antes → depois** (render, payload, hash, screenshot) provando que a
  produção segue idêntica. Produção idêntica é a **condição de aprovação**, não um
  detalhe; sem o diff é promessa. Mudança que não mexe em PROD → omita a linha.
- **Contra a fonte de verdade do domínio:** quando o projeto declara uma (uma
  planilha, um catálogo de regras, um documento de referência), todo número ou regra
  nova aponta onde conferir e o valor esperado, com a tolerância que o projeto usa.
  Projeto sem fonte declarada → omita a linha.

**📋 Feito vs. faltando** — honestidade verificável.
- Primeiro descubra **o combinado** (veja abaixo) e marque cada item `[x]`/`[ ]`.
- Todo `[ ]` aberto ganha um **próximo passo**. Sem próximo passo, o item é só uma
  reclamação.
- **Ações do operador em PROD:** todo passo manual que só o dono executa em produção
  para não regredir (criar `instance/channels/<ativo>/editorial/mascote.yaml`,
  materializar `public/mascote`, rodar uma migração de dados) vira um item `[ ]` aqui
  **e** um `--pending` no ready. Cada um traz *como conferir que surtiu efeito*. Sem
  materializar esses passos, a saída regride em silêncio no ambiente real.
- **Pontos a confirmar:** toda dúvida sem evidência vira aqui um item explícito —
  **não assuma** em silêncio.
- **CHANGELOG:** se o repositório mantém um `CHANGELOG.md` no formato
  [Keep a Changelog](https://keepachangelog.com) (verifique com um `ls`/`cat` rápido
  se não tiver certeza), a entrega só está completa com uma entrada nova em
  `[Unreleased]` descrevendo a mudança — adicione-a **antes** de marcar o item como
  `[x]` ou de emitir `ready`. Projetos sem esse arquivo: omita a linha do template,
  não invente changelog onde não há convenção.

---

## Como descobrir "o combinado"

A seção 3 compara o entregue contra um escopo. A fonte, nesta ordem:

1. **Tarefa `.guia` ativa** — leia `.guia/current-task.json`. Se tiver conteúdo
   (id + título + escopo), **é a fonte**: cite o id real, com o prefixo que o
   projeto usa (D-NNN, F-NNN…), e confronte o entregue com o escopo/critérios da
   tarefa. Em árvore compartilhada o `current-task.json` pode estar desatualizado:
   se a conversa fala de outra tarefa, pergunte ou use o id explícito.
2. **Fallback: o chat** — se `current-task.json` for `{}` (sem tarefa ativa, que é o
   use **o que foi acordado nesta conversa** e rotule o combinado como
   "acordado no chat". A skill funciona standalone, sem Guia Fluxo.

Nunca trave por falta de tarefa formal — sempre há um "combinado" a confrontar.

---

## A costura com o Guia Fluxo (por que as seções têm esse formato)

O relatório foi desenhado para **virar um `ready` sem retrabalho**. O mapeamento é
1:1 — ao emitir `guia:ready`, copie cada seção para a flag correspondente:

| Seção do relatório | Flag do `guia:ready` |
|---|---|
| ✅ cada ponto do "o que foi feito" | `--summary "<ponto>"` |
| ✅ arquivos citados | `--file <caminho>` |
| 🔍 Automático (rodei e passou) + 🔍 diff de não-regressão em PROD | `--validation "<comando>"` |
| 🔍 Manual + 📋 itens `[ ]` + 📋 Ações do operador em PROD + Pontos a confirmar | `--pending "<gap>"` |

Fluxo: o relatório acompanha o **`ready`** (status → *Aguardando validacao*); o
usuário valida em uso real; aí sim `finish`/`validate` (→ *Validada*). **Esta skill
gera o conteúdo; o `guia:ready` o registra** — não a confunda com `ready`/`finish`,
nem rode esses comandos por conta própria.

Exemplos completos (de projetos diferentes — adapte comandos e fonte de verdade ao
seu), o detalhe do mapeamento e a variante de formato curto estão em
[references/exemplos-e-ready.md](references/exemplos-e-ready.md) — leia sob demanda.

---

## Formato curto (entregas pequenas)

Para uma mudança pequena mas ainda verificável, colapse em poucas linhas — mantendo
os **três sinais** (feito / como validar / o que falta):

```markdown
**Feito:** <mudança> (`arquivo:linha`). **Validar:** `<comando do projeto>` → verde.
**Falta:** nada / <pendência + próximo passo>.
```

Se nem isso se justifica (typo, rename), uma frase normal basta — não force o ritual.

---
name: epic-router
description: Skill ORQUESTRADORA que transforma um diagnóstico de projeto já existente num ROTEIRO DE IMPLEMENTAÇÃO por épics no backlog. Pega o documento de diagnóstico (ex.: docs/diagnostico/diagnostico-AAAA-MM-DD.md da skill project-diagnostic), roda/consulta a skill skill-router para mapear skills por escopo, particiona os achados restantes em ÉPICS por camada/preocupação com dependências explícitas e camadas isoladas, emite a diretriz de ISOLAMENTO de execução (worktree por chip ou serialização estrita) quando os épics sobrepõem arquivos e serão despachados em paralelo, e marca stories que REESCREVEM HISTÓRICO git para rodarem sozinhas, e cria os épics + stories no guia em status backlog — SEM iniciar implementação. É a continuação natural da sequência project-diagnostic → skill-router → (esta). Use SEMPRE que o usuário pedir "transforma o diagnóstico em épics", "monta o roteiro/backlog a partir do diagnóstico", "particiona os achados em demandas/épics", "cria as épicas do diagnóstico", "organiza o diagnóstico em camadas", ou logo após rodar project-diagnostic e quiser planejar a execução — mesmo sem dizer "épico" ou "roteiro". Trabalha em DUAS FASES: primeiro PLANEJA o mapa achado→camada→épico→dependências→skills-base e PEDE CONFIRMAÇÃO; só depois cria as tarefas. NÃO use para implementar/corrigir/refatorar código (é read-only quanto a código; só planeja e cria backlog), nem para rodar o diagnóstico em si (use project-diagnostic), nem para auditar a ATIVAÇÃO das skills (use skill-router).
---

# epic-router — Do diagnóstico ao roteiro de épics

## O que esta skill faz (e o que NÃO faz)

Esta é uma skill **orquestradora e de planejamento**. Ela fecha o ciclo iniciado pela
`project-diagnostic`: pega um **diagnóstico já produzido**, passa pela lente da
`skill-router`, e converte os achados num **roteiro de implementação** — um conjunto de
**épics por camada**, com **dependências explícitas** e **skills-base no contexto** de cada
demanda, tudo gravado no `guia` como **backlog**.

**Postura inegociável — read-only quanto a código.** Esta skill **não** escreve, edita,
refatora nem corrige código; **não** roda testes; **não** faz commit. A única escrita
permitida é **criar tarefas no guia** (épics e stories em `status backlog`). Implementar é
trabalho das skills de cada escopo, depois, quando a story sair do backlog.

**Por que isolar por camada.** Cada épico deve corresponder a **uma camada/preocupação**
(backend-arquitetura, backend-legibilidade, frontend, docs/ADR, CI/OSS, processo…). Mudanças
que cruzam camadas inflam o PR, misturam motivos de mudança e degradam a revisão. Isolar a
camada mantém cada entrega pequena, revisável e de baixo acoplamento — é o que melhora a
qualidade. Dependência **inter-épico** só onde há **sobreposição real de arquivos**.

**Não dispare** esta skill para: rodar o diagnóstico (use `project-diagnostic`); auditar como
as skills ativam (use `skill-router`); implementar/corrigir/commitar (use a skill do escopo).

## Por que duas fases (planejar → confirmar → executar)

Criar um lote de épics+stories no guia é uma ação custosa e que produz artefato persistente.
O usuário precisa **ver e ajustar a granularidade** antes do gasto. Por isso **nunca crie
tarefas direto**: monte o mapa, apresente-o, e **só crie após o "ok"**.

---

## FASE 1 — Planejar e confirmar (gate obrigatório)

### Passo 1.1 — Localizar o diagnóstico
Receba o caminho do usuário ou localize o documento mais recente (padrão da
`project-diagnostic`): `docs/diagnostico/diagnostico-AAAA-MM-DD.md` (ou
`diagnostico/diagnostico-*.md` na raiz). Leia-o inteiro. Se não houver diagnóstico, **pare**
e ofereça rodar a `project-diagnostic` antes — esta skill consome um diagnóstico, não o gera.

### Passo 1.2 — Passar pela lente da skill-router
Invoque a skill **`skill-router`** (ferramenta Skill) em modo MAPEAR/AUDITAR, usando o
diagnóstico como insumo, para obter **o mapa escopo→skills** e as **lacunas de skills**. Esse
mapa é a fonte das **skills-base** que você vai anexar a cada épico/story (Passo 1.4). Se o
diagnóstico já contém uma seção de skill-router, você pode reusá-la em vez de reexecutar —
mas confirme que ela cobre os escopos atuais.

### Passo 1.3 — Detectar o guia e os achados a tratar
- Confirme que o projeto usa **guia** (existe `.guia/`, ou os comandos `guia` respondem). Se
  não usar, **pare** e diga ao usuário — esta skill depende do guia para gravar o roteiro.
- Liste os achados do diagnóstico. **Exclua os já tratados**: o que foi resolvido nesta ou em
  sessões anteriores (ex.: o próprio `skill-router`, se as rules já foram corrigidas), e o que
  o usuário pedir para deixar de fora. Registre o que excluiu e por quê.

### Passo 1.4 — Particionar em épics por camada (o núcleo)
Agrupe os achados restantes em **épics, um por camada/preocupação**. Heurística de
agrupamento, a tabela achado→camada→épico e exemplos estão em
[references/agrupamento-por-camada.md](references/agrupamento-por-camada.md) — **leia antes de
montar o mapa**. Para cada épico decida:

- **Stories filhas** — cada achado acionável vira uma story (`feature`/`bug`/`chore`).
- **Skills-base** — quais skills da lente (Passo 1.2) embasam aquele trabalho. **Esta linha é
  obrigatória** (ver regra abaixo).
- **Dependências** — encadeie stories que mexem no **mesmo arquivo** (linear); declare
  dependência **inter-épico** só quando uma camada sobrepõe arquivos da outra (ver Passo 1.4.1).
- **Não-regressão PROD (remoções)** — se o achado **remove/genericiza** algo que existe em
  produção, a story carrega `Estratégia não-regressão PROD:` no contexto (ver regra abaixo).
- **Severidade/ordem** — destaque o que é crítico/alta e o que é opcional.
- **Verificar a fonte de verdade antes de apontá-la** — antes de escrever uma story que diz
  "alinhar X ao Y (fonte de verdade)", confirme que o **trecho específico de Y referenciado**
  está de fato correto — não assuma que o documento inteiro é confiável só por ser chamado de
  fonte de verdade em CLAUDE.md ou similar. Se Y tiver o mesmo defeito que se quer tirar de X,
  a story deve corrigir os dois (ou registrar a divergência), não só espelhar X em Y.
- **Isolamento de execução** — se o épico **sobrepõe arquivos** de outro que poderá rodar ao
  mesmo tempo (despacho como chips concorrentes), marque-o para **worktree isolado por chip** ou
  **serialização estrita** (uma story de cada vez, com verificação de "árvore limpa" entre elas).
  Ver regra abaixo.
- **Reescrita de histórico** — se um achado exige **reescrever o histórico git** (remover
  segredo do histórico, `git-filter-repo`, `bfg`, "limpar o repo"), marque a story
  **HISTORY-REWRITING**: ela roda **sozinha**, nenhum outro chip ativo. Ver regra abaixo.

> **REGRA OBRIGATÓRIA — Skills-base no contexto.** Toda demanda e todo épico criado **deve**
> carregar, no `--context`, uma linha `Skills-base: <skills>` citando quais skills usar como
> base para aquele trabalho (derivadas do mapa da `skill-router`). Motivo: a story nasce já
> com a lente certa apontada, sem depender da ativação emergente na hora de implementar. Uma
> story sem `Skills-base:` está **incompleta** — não a crie assim.

> **REGRA OBRIGATÓRIA — Não-regressão PROD em remoções.** Toda story cujo achado seja
> **remoção / genericização / limpeza** que possa fazer sumir algo que existe em produção
> **deve** carregar, no `--context`, a linha `Estratégia não-regressão PROD: <...>`. Padrão que
> funcionou: **identidade canônica + fallback + exemplo neutro versionado + validação
> antes/depois**. Uma story de remoção sem essa linha está **incompleta** — não a crie assim.

> **REGRA OBRIGATÓRIA — Isolamento sob concorrência.** Se dois ou mais épics/stories
> **sobrepõem arquivos** e o plano é despachá-los **em paralelo** (chips concorrentes na mesma
> árvore), o roteiro **deve** exigir **worktree isolado por chip** — ou **serializá-los
> estritamente** com checagem de árvore limpa entre eles. Motivo: `guia:finish` faz
> **`git add -A`**, então numa árvore compartilhada os edits **não-commitados** de um chip são
> varridos para o commit de outro (inclusive tocando arquivos travados sem a marca
> `[unlock:]`). Concorrência em árvore compartilhada só é segura entre épics **sem sobreposição
> de arquivos**.
>
> **REGRA OBRIGATÓRIA — Reescrita de histórico é serializada sozinha.** Toda story que
> reescreve o histórico git (`git-filter-repo`, `bfg`, remoção de segredo do histórico) é
> marcada **HISTORY-REWRITING** e roda **isolada — nenhum outro chip ativo na onda**. Motivo:
> filter-repo **invalida todos os SHAs**, quebrando qualquer rebase/merge de chips que estejam
> correndo em paralelo.

### Passo 1.4.1 — Detectar sobreposição de arquivos entre épics (antes de paralelizar)
"Uma camada = um épico" **não** garante independência: dois épics de camadas nominalmente
distintas podem ser **a mesma preocupação** vista em ângulos diferentes e tocar os **mesmos
arquivos/entidades**. Antes de marcar qualquer par de épics como independente/paralelo:

1. Para cada épico, liste o **conjunto de arquivos/entidades** que suas stories tocam.
2. **Cruze os conjuntos.** Onde dois épics compartilham arquivo/entidade — ainda que a camada
   seja diferente — eles **não são independentes**. Resolva no **planejamento**, escolhendo:
   **fundir** os épics (se são a mesma preocupação), **declarar dependência inter-épico**, ou
   **serializar**. Só então, se ainda forem despachados em paralelo, aplique o **isolamento de
   execução** (worktree por chip) da regra acima — as duas coisas são complementares:
   dependência resolve a *ordem*; worktree resolve a *árvore compartilhada*.
3. **Afinidade temática não basta** para criar dependência; **arquivo compartilhado, sim.**

> **Exemplo canônico (mascote).** Um épico "editorial" e um épico "naming" parecem camadas
> diferentes, mas são **a mesma preocupação** (a identidade do mascote) e mexem nos **mesmos
> arquivos**. Deveriam **virar um só épico** ou ter **dependência inter-épica declarada** —
> jamais rodar em paralelo como preocupações independentes. Procedimento em
> [references/agrupamento-por-camada.md](references/agrupamento-por-camada.md).

### Passo 1.5 — Apresentar o mapa e PARAR
Mostre ao usuário, e **aguarde confirmação** antes de criar qualquer tarefa:

```
# Roteiro de épics — <projeto>  (<AAAA-MM-DD>)

## Excluídos do roteiro (já tratados / fora de escopo)
<lista curta com o motivo>

## Mapa achado → camada → épico
| Épico (camada) | Skills-base | Stories (achado → ação) | Dependências | Isolamento |
|---|---|---|---|---|
| E? <nome> | <skills> | <story 1> · <story 2> | <intra/inter-épico> | worktree / serial / paralelo-ok |

## Ordem sugerida de execução
<curta, priorizada; o que isola melhor a camada / o que guarda os refactors (ex.: CI 1º)>

## Isolamento de execução (se for despachar como chips concorrentes)
| Onda | Épics em paralelo | Isolamento exigido | Rodar sozinho? |
|---|---|---|---|
| 1 | <E-a> ∥ <E-b> (sem sobreposição) | paralelo-ok | não |
| 2 | <E-c> | worktree isolado (sobrepõe E-b) | não |
| N | <story HISTORY-REWRITING> | serial | SIM — nenhum outro chip ativo |

> Épics que **sobrepõem arquivos** → **worktree por chip** (ou serialização com "árvore
> limpa" entre eles). `guia:finish` (`git add -A`) torna a árvore compartilhada insegura.
> Stories **HISTORY-REWRITING** rodam **sozinhas** (filter-repo invalida todos os SHAs).

> Confirma esta partição e granularidade (ou ajuste: fundir/dividir épicos, tirar/incluir
> stories) para eu criar no backlog?
```

Não avance sem resposta. Se o usuário ajustar (fundir épicos, mudar dependências, incluir
opcionais), reflita e siga. Ofereça as escolhas reais de granularidade — não decida sozinho
quando houver tensão (ex.: "fundir backend-arquitetura + backend-legibilidade?").

---

## FASE 2 — Criar no guia e comprovar cobertura

### Passo 2.1 — Criar os épics, depois as stories
Use os comandos do **guia** (mecânica exata, flags e template de `--context` em
[references/guia-comandos.md](references/guia-comandos.md)). Trabalhe em **dois passos** —
criar tudo capturando os ids reais, **depois** amarrar dependências:

1. **Criar (sem dependência):** crie **cada épico** (`guia epic "<título>" --status backlog
   --context "..."`) e depois **cada story** sob o épico (`guia feature|bug|chore "<título>"
   --under E-NNN --status backlog --context "..."`), **capturando o `E-NNN`/`D-NNN` real do
   stdout de cada criação** e guardando em variável.
2. **Amarrar dependências (2º passo, por id capturado):** só depois, ligue as arestas com
   `guia depends add <filha> --on <pai capturado>`, usando **exclusivamente** ids lidos do
   stdout. Confira **todas** com `guia depends list`.
3. **Todo `--context` carrega a linha `Skills-base: ...`** (regra do Passo 1.4) e cita a fonte
   (o arquivo de diagnóstico e o achado, ex.: `arquivo:linha`).

> **⚠️ NUNCA presuma IDs sequenciais.** Sessões concorrentes consomem `D-NNN`/`E-NNN` fora de
> ordem — "o próximo número" pode ser de uma tarefa **alheia**. Toda dependência usa **só** o id
> lido do stdout da criação, amarrado no 2º passo; **nunca** um número presumido inline. Depois
> de amarrar, `guia depends list` prova que cada aresta aponta para a tarefa certa.

Tudo nasce em **`backlog`** — esta skill **não inicia implementação**.

### Passo 2.2 — Checklist de cobertura (defesa contra achado perdido)
Antes de fechar, comprove que **todo achado não-excluído** virou uma story, que **todo
épico/story** tem `Skills-base:` e que **toda story de remoção** tem `Estratégia
não-regressão PROD:`. Monte esta tabela e **bloqueie o fechamento** se algo faltar:

```
| Achado do diagnóstico | Virou story? | Épico | Skills-base? | É remoção? | Não-regressão PROD? |
```

Liste os épics criados com `guia status E-NNN` para provar que as stories existem.

### Passo 2.3 — Resumo final
Mostre a árvore criada (épics + stories + dependências) e a **ordem sugerida**. Lembre que
está tudo em backlog e aponte por onde começar. **Não** comece a implementar — se o usuário
quiser, ele tira a story do backlog (ex.: `guia start`) numa próxima etapa. Avise também que,
quando todas as stories filhas de um épico chegarem a status terminal, é preciso **fechar o
próprio épico** (`guia:epic finish E-NNN`) — fechar as stories não fecha o épico
automaticamente.

---

## Regras de conduta

1. **Read-only quanto a código.** O único artefato gravado são tarefas do guia em backlog.
2. **Confirma antes de criar.** A Fase 2 só roda após o "ok" da Fase 1.
3. **Skills-base sempre.** Nenhuma demanda/épico é criado sem a linha `Skills-base:` no
   contexto.
4. **Uma camada = um épico, mas independência se prova por arquivos.** Antes de marcar dois
   épics como paralelos, cruze os arquivos que tocam (Passo 1.4.1): sobreposição real vira
   **fusão, dependência inter-épico ou serialização** — afinidade temática por si só não gera
   dependência; **arquivo compartilhado, sim**.
5. **Dependência por id capturado.** Amarre dependências no 2º passo, com `guia depends add`
   usando **só** o id lido do stdout; **nunca** presuma o próximo `D-NNN`/`E-NNN`. Confira com
   `guia depends list`.
6. **Não-regressão PROD em remoções.** Nenhuma story de remoção/genericização é criada sem a
   linha `Estratégia não-regressão PROD:` no contexto (identidade canônica + fallback +
   exemplo neutro versionado + validação antes/depois).
7. **Respeita o guia e os locks.** Não contorne o fluxo de tarefas existente nem edite
   arquivos travados (`.guia/locks/registry.yaml`); se um achado tocar arquivo travado,
   **registre o aviso no contexto da story** (unlock será tratado na implementação, não aqui).
8. **Evidência sempre.** Cada story cita o achado e a fonte (`arquivo:linha`, RN/D-xxx).
9. **Não re-tratar o já feito.** Exclua do roteiro o que sessões anteriores resolveram.
10. **Saída em português**; identificadores e nomes de skill em inglês.
11. **Isolamento sob concorrência.** Épics que sobrepõem arquivos e vão em paralelo exigem
    worktree por chip ou serialização estrita; o `git add -A` do `finish` torna a árvore
    compartilhada insegura.
12. **História reescrita roda sozinha.** Stories `HISTORY-REWRITING` (filter-repo/bfg) são
    serializadas isoladas — nenhum outro chip ativo.

## Checklist antes de entregar
- [ ] Diagnóstico localizado e lido (ou oferta de rodar `project-diagnostic` se faltar).
- [ ] `skill-router` consultada/reaproveitada → mapa escopo→skills obtido.
- [ ] Guia detectado; achados já tratados excluídos com motivo.
- [ ] Mapa achado→camada→épico apresentado e **confirmado** (gate da Fase 1).
- [ ] Épics e stories criados em `backlog`, cada um com `Skills-base:` no contexto.
- [ ] **Overlap de arquivos entre épics cruzado** (Passo 1.4.1): sobreposição virou fusão,
  dependência inter-épico ou serialização — não paralelo por afinidade temática.
- [ ] Dependências amarradas no **2º passo por id capturado do stdout** (nunca presumido) e
  conferidas com `guia depends list`; intra-épico p/ mesmo arquivo, inter-épico p/ overlap.
- [ ] **Não-regressão PROD**: toda story de remoção/genericização carrega `Estratégia
  não-regressão PROD:` no contexto.
- [ ] **Isolamento avaliado**: épics com sobreposição de arquivos marcados p/ worktree ou
  serial; paralelismo só entre camadas sem sobreposição.
- [ ] **Reescrita de histórico** detectada e marcada `HISTORY-REWRITING` (roda sozinha), se
  houver achado do tipo.
- [ ] Checklist de cobertura preenchido; nenhum achado perdido em silêncio.
- [ ] Nada implementado/commitado; resumo + ordem sugerida entregues.

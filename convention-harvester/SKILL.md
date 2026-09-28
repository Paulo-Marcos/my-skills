---
name: convention-harvester
description: >-
  Retrospectiva de fim de sessão que transforma orientações ad-hoc dadas no chat
  em convenções padronizadas e roteadas para o lar certo. Lê A CONVERSA ATUAL,
  detecta preferências/regras que o usuário expressou de passagem (ex.: "sempre
  recomendar melhorias", "dar feedback ao final", "citar a origem", "confirmar
  antes de ação destrutiva"), mantém só as GENERALIZÁVEIS (válidas para a maioria
  das tarefas/skills, descartando o que é específico de uma tarefa), confere se
  já não estão codificadas, e PROPÕE item a item — com diff e a citação literal
  da frase de origem — a inclusão no destino certo (skill-prompt-builder,
  CLAUDE.md do projeto, ~/.claude/CLAUDE.md global, ou ai-memory). Nunca escreve
  sem aprovação por item. Use SEMPRE que o usuário disser "revisar o que
  conversamos e padronizar", "extrair convenções/aprendizados deste chat", "o que
  daqui vira padrão/regra", "transforma esse feedback recorrente em regra", ao
  fechar uma sessão em que deu várias orientações de processo, ou ao invocar
  /convention-harvester. Dispara mesmo sem as palavras "convenção" ou
  "retrospectiva". NÃO use para feedback específico de uma única tarefa/arquivo
  (isso é one-off, não vira regra), para consolidar memória rotineira (o
  ai-memory já faz isso nos hooks), nem para criar/otimizar uma skill (use
  skill-creator / skill-prompt-builder).
---

# Convention Harvester

Colhe, da conversa atual, as orientações que o usuário deu de passagem e que
deveriam ser **padrão** — não improviso repetido a cada chat — e propõe gravá-las
no lugar certo. O valor está em **promover só o que é generalizável** e em
**propor, nunca impor**: na dúvida, descarta. É melhor deixar passar uma regra
boa do que poluir a configuração com uma regra fraca ou específica demais.

## O que é e o que não é

- **É:** uma retrospectiva. Você fechou (ou está fechando) uma sessão na qual,
  além da tarefa, disse coisas como "sempre confirme antes de apagar", "cite a
  origem de cada regra", "evite overengineering". Essas falas viraram acordo
  tácito, mas não estão escritas em lugar nenhum. Esta skill as resgata e as
  encaminha para onde passem a valer sozinhas.
- **Não é:** um consolidador de memória rotineira (o `ai-memory` já captura tudo
  via hooks), nem um coletor de feedback de uma tarefa única. Feedback do tipo
  "neste arquivo, renomeie `x` para `y`" é one-off — não vira regra.

## Princípio condutor — "sem forçar a barra"

Toda a skill é um **portão conservador**. A regra de ouro: **uma proposta só
existe se houver evidência literal na conversa.** Sem citação, não há candidato.
Sessão trivial (nenhuma orientação de processo dita) → não invente nada, diga que
não há convenções a colher e pare. Modelos que se auto-avaliam tendem a
super-gerar; aqui o freio é a evidência + a sua aprovação item a item.

## Procedimento

O fluxo é um pipeline sobre os mesmos candidatos. Não pule fases — cada uma é um
filtro que protege a qualidade do que chega até você.

### 1. Varrer a conversa (coletar sinal)

Releia a conversa atual em contexto. Por padrão, opere sobre o chat em contexto;
se o usuário apontar um arquivo de transcrição, leia-o também. Marque toda fala do
usuário que seja **orientação sobre COMO trabalhar**, não sobre O QUE fazer nesta
tarefa. Sinais fortes:

- correções de processo ("não faça X sem antes Y", "da próxima vez…");
- preferências de estilo/saída ("sempre me dê um diff antes", "responda em PT");
- portões e cuidados ("confirme antes de ação destrutiva", "cite a fonte");
- repetições — algo que o usuário pediu mais de uma vez é sinal forte de padrão.

Para cada sinal, **guarde a citação literal** (frase entre aspas). Ela é a prova e
vai aparecer na proposta. Nada de paráfrase inventada.

### 2. Aplicar os 4 testes de generalização

Cada candidato precisa passar nos **quatro** testes — falhou um, é local, descarta
(ou rebaixa a "talvez", fora da proposta). A rubrica completa, com exemplos de
passa/reprova, está em **[references/generalization-rubric.md](references/generalization-rubric.md)** — leia-a na primeira vez e em qualquer caso duvidoso.

1. **Exemplo-agnóstica** — vale sem citar arquivo/ticket/valor desta conversa?
2. **Recorrente** — você repetiria isso em tarefas futuras quaisquer?
3. **Acionável/verificável** — é concreta o bastante para checar? ("citar fonte
   com URL", não "seja minucioso"). Se for vaga mas valiosa, **reescreva-a**
   concreta antes de propor; não proponha vaguidão.
4. **Não-derivável** — ainda não é óbvia do código nem de regra já existente.

### 3. Conferir idempotência (dedup multi-destino)

Antes de propor, verifique se a convenção **já não está codificada** em algum
destino. Para cada candidato classifique a operação — `ADD`, `UPDATE` (existe
versão pior/parcial), `SKIP` (já existe equivalente) ou `FLAG` (conflita com algo
escrito). Não re-proponha o que já foi aceito antes nem o que você já rejeitou em
execução anterior. O como — onde procurar em cada destino, o ledger de decisões e
os marcadores de escrita — está em **[references/idempotency-and-writes.md](references/idempotency-and-writes.md)**.

### 4. Rotear cada candidato ao lar certo

Decida o **destino** de cada convenção pela sua natureza, não pelo acaso. Resumo:

| Natureza da convenção | Destino |
|---|---|
| DNA que todo *brief de skill novo* deve carregar | `skill-prompt-builder` |
| Regra transversal **deste projeto** | `CLAUDE.md` do projeto |
| Preferência pessoal **cross-projeto** (vale p/ a maioria das skills/sessões) | `~/.claude/CLAUDE.md` (global) |
| Aprendizado/preferência durável e consultável | `ai-memory` (`_rules/`) |
| Algo que **tem de acontecer sempre** (enforcement) | *Sinalize* → pertence a um hook (não escreva o hook; aponte `update-config`) |

A árvore de decisão completa, os caminhos exatos de cada arquivo e como escrever em
cada lar estão em **[references/routing-table.md](references/routing-table.md)**.
Quando um candidato couber em dois lares, prefira o de **menor alcance que ainda
resolve** e explique a escolha — é mais fácil promover depois do que recolher.

### 5. Apresentar a tabela de propostas (formato fixo)

Mostre **todos** os candidatos aprovados pelos filtros, numerados, neste formato —
sempre as quatro colunas, nesta ordem:

```
### Candidato N — <título curto>
- **Origem (citação literal):** "<frase exata que o usuário disse>"
- **Por que é genérica:** <1 linha: qual teste/uso a torna padrão>
- **Destino proposto:** <arquivo/lar> — <operação: ADD/UPDATE> — <por que esse lar>
- **Diff exato:**
  ```diff
  + <texto exato a inserir, já concreto e na voz do destino>
  ```
```

Se não houver nenhum candidato, diga isso claramente e pare — é um resultado
válido e esperado em sessões focadas só na tarefa.

### 6. Aplicar sob aprovação — item a item

**Nunca grave sem o OK explícito do usuário, por item.** Depois da tabela,
convide a decidir com este vocabulário (estilo `git add -p`):

- **aprovar N** → grava o candidato N como está;
- **editar N: <texto>** → grava uma versão ajustada por você;
- **rejeitar N [motivo]** → não grava e registra a rejeição (não re-propõe depois);
- **re-rotear N → <destino>** → muda o lar e mostra o diff novo;
- **aprovar todos / rejeitar todos** → atalhos para quem confia ou quer encerrar.

Para coletar a decisão de forma limpa você pode usar `AskUserQuestion` (uma
pergunta por candidato ou em lote), mas o texto numerado também serve. Só depois
da decisão, escreva nos destinos aprovados usando os marcadores/idempotência da
referência, e confirme o que foi gravado (arquivo + 1 linha por item).

## Quando não propor nada

Sessão sem orientação de processo, ou em que tudo que foi dito é específico da
tarefa, **não rende convenção**. Diga "Nenhuma convenção generalizável nesta
conversa" e encerre. Resistir a fabricar é parte do trabalho — é o que separa esta
skill de um gerador de reg-bloat.

## Referências

- **[references/generalization-rubric.md](references/generalization-rubric.md)** — os 4 testes com exemplos de passa/reprova e como reescrever vago→concreto.
- **[references/routing-table.md](references/routing-table.md)** — árvore de decisão de destino, caminhos exatos e como escrever em cada lar.
- **[references/idempotency-and-writes.md](references/idempotency-and-writes.md)** — dedup multi-destino (ADD/UPDATE/SKIP/FLAG), ledger de decisões, marcadores de escrita e memória de rejeições.

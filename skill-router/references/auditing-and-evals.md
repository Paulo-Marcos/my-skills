# Auditoria de gatilhos e trigger-evals

Como classificar achados de ativação, escrever a correção e **comprovar** que ela funciona.

## As quatro classes de achado

Toda anomalia de ativação cai em uma destas. Para cada uma: como detectar e como corrigir.

### 1. Lacuna de cobertura
Um escopo do projeto não tem skill relevante ativa — ou tem, mas está `off`/`name-only`.
- **Detectar**: cruze os escopos detectados com o estado efetivo das skills. Escopo sem
  skill candidata `on` = lacuna.
- **Corrigir**: ativar a skill (`skillOverride: on`); amarrá-la ao escopo com `paths:`; ou,
  se nenhuma skill cobre o escopo, sinalizar que talvez falte criar uma (→ `skill-creator`).

### 2. Gatilho fraco (under-trigger)
A skill existe e é relevante, mas a `description` não contém os termos que o usuário
realmente diria → o modelo não a consulta. O Claude tende a **sub-disparar** skills.
- **Detectar**: leia a `description` e pergunte "que frases naturais um usuário usaria para
  este escopo? elas aparecem aqui?". Teste com queries should-trigger (abaixo).
- **Corrigir**: enriquecer a `description` com os termos/contextos faltantes e uma cláusula
  "Use SEMPRE que…". Tornar a `description` levemente **"pushy"** combate o sub-disparo. Se
  exigir tuning fino, encaminhar ao otimizador do `skill-creator`.

### 3. Gatilho sobreposto (ambíguo)
Duas+ skills disputam os mesmos termos/escopo; a seleção fica instável. Acontece quando
descrições de skills vizinhas não traçam fronteira.
- **Detectar**: agrupe skills por escopo; procure descrições com keywords coincidentes sem
  cláusula "NÃO use para… use X".
- **Corrigir**: adicionar fronteiras explícitas em cada `description` (o padrão "NÃO use para
  A (use skill-X), para B (use skill-Y)") + regra de prioridade no `CLAUDE.md`. Tornar a
  mais específica vencer pela especificidade da descrição.

### 4. Gatilho largo demais (over-trigger / desenfreado)
A `description` é genérica e a skill dispara fora do escopo.
- **Detectar**: descrições vagas ("ajuda com documentos", "processa dados"); skill que
  aparece em contextos não relacionados. Teste com queries should-not-trigger (near-miss).
- **Corrigir**: estreitar a `description` (escopo e condições explícitos); em casos graves,
  `disable-model-invocation: true` ou `permissions Skill()` deny fora do escopo.

## Ângulos que não podem faltar (breadth)

A maior falha de uma auditoria é **não ser larga o bastante**: olhar só as skills de usuário e
só a colisão entre skills. Antes de fechar o relatório, varra estes ângulos — cada um costuma
render um achado que a análise "skill × skill" não pega:

1. **Built-in e plugin, não só usuário.** As skills mais ruidosas costumam ser de plugin ou
   built-in (`claude-api`, família `caveman*`, `code-review`, plugins de framework). Inclua-as
   no inventário e na auditoria.
2. **Colisão com convenções do projeto, não só com outra skill.** Confronte cada gatilho com as
   regras documentadas no `CLAUDE.md`/ADRs. Exemplos reais: uma skill que dispara ao mencionar
   um modelo LLM colide com um rodapé de commit que cita esse modelo; uma família de compressão
   colide com um padrão de commit legível; skills de código se candidatam numa fase "só-docs".
   Classe: gatilho largo demais (contra convenção).
3. **Anti-padrão de `description` *pushy* em massa.** Quando muitas skills abrem com "Use SEMPRE
   que…" / "dispara mesmo sem as palavras…", elas competem por agressividade e o disparo vira
   ruído. Sinalize o **padrão sistêmico** (não só uma skill) e proponha estreitar o gatilho de
   entrada das que se sobrepõem.
4. **Skill global acoplada a um projeto.** Uma `description` que cita o nome de um projeto
   específico mas mora em `~/.claude/skills` (global) fica fraca em todos os outros repos.
   Decisão a propor ao usuário: generalizar a description **ou** mover a skill para
   `.claude/skills/` do projeto.
5. **Ferramenta certa não roteada.** Um escopo ativo pode ter a skill ideal *existindo* mas
   nunca considerada (lacuna de cobertura por falta de menção/roteamento), ex.: uma skill de
   `.xlsx` para um projeto cuja fonte de verdade é uma planilha.

Registre cada achado destes nas mesmas 4 classes; o que muda é o **alvo** (plugin/built-in,
convenção, padrão sistêmico, instalação global), não a taxonomia.

## Boas práticas de `description` (use ao reescrever)
Fundadas na doc oficial de best-practices:
- **3ª pessoa, sempre.** A descrição entra no system prompt; ponto de vista inconsistente
  atrapalha a descoberta. Bom: "Processa arquivos Excel e gera relatórios." Evite: "Eu ajudo
  você a…".
- **WHAT + WHEN + termos-gatilho concretos.** Diga o que faz e *quando* usar, com as palavras
  que o usuário diria. Ex.: "Extrai texto e tabelas de PDFs… **Use quando** trabalhar com
  PDFs ou o usuário mencionar PDF, formulário, extração."
- **Front-load** o caso de uso principal (orçamento de ~1.536 chars trunca o resto).
- **Fronteiras explícitas** quando houver skills vizinhas ("NÃO use para X, use skill-Y").
- Levemente **pushy** para vencer o sub-disparo, sem virar genérica (equilíbrio com a classe 4).

## Trigger-evals: comprovar o conserto
Disparar não prova qualidade; meça **duas coisas separadas**: (1) a skill é consultada nos
prompts certos? (2) a saída está correta quando é? Aqui focamos (1).

### Desenho das queries
Para cada skill auditada, escreva queries **realistas e substanciais** (parágrafos como um
usuário real escreveria, com caminhos de arquivo, nomes, contexto), não strings de brinquedo
("formata isso") — pedidos triviais não disparam skill nenhuma, independentemente da descrição.

- **should-trigger (8–10)**: fraseados variados do mesmo intento; formais e casuais; casos em
  que o usuário **não nomeia** a skill; um par de usos incomuns; casos onde esta skill compete
  com outra mas **deve** vencer.
- **should-not-trigger (8–10)**: os valiosos são os **near-miss** — compartilham keywords mas
  precisam de outra coisa. Evite negativos óbvios (não testam nada).

Formato:
```json
[
  {"query": "...", "should_trigger": true},
  {"query": "...", "should_trigger": false}
]
```

### Medir
Rode cada query algumas vezes (3× dá uma taxa estável; o disparo tem variância). Compare a
taxa observada com o esperado. Para um conserto, basta confirmar que as should-trigger passam
a disparar e as near-miss continuam silenciosas.

## Encaminhar ao skill-creator
Quando o conserto for tuning rigoroso de `description`, **não reinvente o loop**. O
`skill-creator` tem um otimizador que: gera should/should-not, mede taxa de disparo (cada
query 3×, split 60/40 train-test), propõe edições e seleciona pela nota de **teste** (evita
overfit). O `skill-router` entrega o diagnóstico + as queries-semente; o `skill-creator` roda
a otimização. Deixe esse handoff explícito no relatório.

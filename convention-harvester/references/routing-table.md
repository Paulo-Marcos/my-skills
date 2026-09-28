# Tabela de roteamento — qual lar para cada convenção

Roteie por **semântica da regra**, não pelo arquivo que vier à cabeça. O critério
central é o **alcance**: uma convenção deve morar no lugar de **menor alcance que
ainda a faça valer onde precisa**. É mais barato promover depois (ex.: de projeto
para global) do que recolher uma regra que vazou para todo lugar.

## Árvore de decisão

Pergunte, nesta ordem, e pare no primeiro "sim":

1. **É um comportamento que TODO brief de skill novo deveria carregar?**
   (ex.: "toda skill deve recomendar melhorias ao final", "todo brief deve mandar
   pesquisar antes de escrever") → **`skill-prompt-builder`**.

2. **É uma regra que vale para TODAS as suas sessões/skills, em qualquer projeto?**
   (preferência pessoal de processo: idioma, "sempre diff antes de gravar config",
   "confirme antes de destrutivo") → **`~/.claude/CLAUDE.md` (global)**. É o único
   arquivo sempre carregado em toda sessão — o mais próximo de "vale para a maioria
   das skills".

3. **É uma regra transversal SÓ deste projeto?** (padrão de código, de teste, de
   commit, decisão de arquitetura) → **`CLAUDE.md` do projeto**.

4. **É um aprendizado/preferência durável que você quer poder CONSULTAR depois,**
   mas não precisa estar sempre carregado? → **`ai-memory` (`_rules/`)**.

5. **É algo que TEM de acontecer sempre, sem depender do agente lembrar?**
   (enforcement determinístico: rodar um lint, bloquear commit) → **não escreva um
   hook por conta própria.** Sinalize que isso pertence a um hook em
   `settings.json` e aponte a skill `update-config`. Hooks são código que executa;
   ficam fora do escopo conservador desta skill.

Se um candidato empata entre 2 e 3, prefira o **projeto** (menor alcance). Se
empata entre 3 e 4, pergunte: "preciso que o agente **sempre** siga" (CLAUDE.md) ou
"quero poder **buscar** quando relevante" (ai-memory)?

## Destinos — caminhos e como escrever

### skill-prompt-builder
- **Arquivo:** `C:\Users\paulo\.claude\skills\skill-prompt-builder\SKILL.md`
  (lista de **não-negociáveis** dentro de "Assemble the brief") e
  `references\prompt-anatomy.md` (parte 8, "Process expectations").
- **Como escrever:** acrescente um bullet à lista de não-negociáveis, na mesma voz
  imperativa e curta dos existentes. Cada brief gerado passa a carregar a regra.
- **Exemplo de diff:**
  ```diff
  - **Effectiveness bar.** Demand a skill that is concrete and opinionated...
  + **Recomendar melhorias.** Exija que toda skill, ao concluir, ofereça 1–3
  +   melhorias ranqueadas relacionadas ao que acabou de fazer — sem forçar.
  ```

### CLAUDE.md do projeto
- **Arquivo:** `C:\Users\paulo\OneDrive\DEV\investimentos\CLAUDE.md`.
- **Como escrever:** encaixe na seção existente certa ("Padrões de código",
  "Padrões de teste", "Como trabalhar" etc.) em vez de criar seção solta. Mantenha
  o arquivo enxuto; referencie docs longas em vez de colar conteúdo.
- **Cuidado:** não duplique algo que já está lá — isso é `SKIP`, não `ADD`.

### ~/.claude/CLAUDE.md (global)
- **Arquivo:** `C:\Users\paulo\.claude\CLAUDE.md`. **Hoje não existe** — se for o
  destino escolhido e não existir, **crie-o** com um cabeçalho mínimo e a primeira
  regra. Avise o usuário que está criando o arquivo global pela primeira vez.
- **Como escrever:** preferências pessoais cross-projeto, curtas, em PT. Ex.:
  ```markdown
  ## Processo (vale para todas as sessões)
  - Antes de gravar em arquivo de configuração, mostre o diff e peça OK.
  ```

### ai-memory (`_rules/`)
- **Como escrever:** use a tool MCP `memory_write_page` (carregue via ToolSearch se
  estiver deferida). Título como `# H1` na primeira linha do corpo; o servidor
  deriva o título. Classifique como regra (`_rules/`). O ai-memory já faz dedup por
  título normalizado + similaridade e mantém cadeias de supersessão — mas confira
  antes com `memory_query` para não propor o que já existe lá.

## Regra anti-duplicação entre lares

Antes de escolher o destino, lembre que a mesma convenção **não deve morar em dois
lares**. Se ela já está (ou vai) no global, não a repita no projeto. Se já é um
`_rules/` no ai-memory, não a recrie no CLAUDE.md. Ver
[idempotency-and-writes.md](idempotency-and-writes.md) para a varredura completa.

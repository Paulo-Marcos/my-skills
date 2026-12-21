# Guia — comandos para gravar o roteiro

Mecânica do `guia` que esta skill usa para criar épics e stories. **Só criação em backlog** —
nenhum comando aqui inicia implementação.

## Como invocar o guia

O motor do guia roda via Python. Conforme a instalação, use uma das formas:

- **Skills `guia:*`** (se disponíveis no ambiente): `guia:epic`, `guia:feature`, `guia:bug`,
  `guia:chore` — invocadas pela ferramenta Skill. Elas chamam o motor por baixo.
- **Binário do plugin** (caminho típico em cache de plugin):
  `python "<CLAUDE_PLUGIN_ROOT>/bin/guia.py" <comando>` — em PowerShell,
  `python "$env:CLAUDE_PLUGIN_ROOT/bin/guia.py" <comando>`.

Descubra o caminho real uma vez (ex.: localizar `guia.py` sob o diretório de plugins) e reuse.
Rode sempre a partir da raiz do projeto — o motor enraíza o `.guia/` ali.

## Comando: épico

```
guia epic "<título imperativo ≤60 chars>" \
  --status backlog \
  --origin "<fonte, ex.: Diagnostico AAAA-MM-DD>" \
  --context "<contexto + Skills-base: ...>"
```

Retorna `E-NNN created: <título>`. **Capture o `E-NNN` do stdout** para pendurar as stories.
Dependência inter-épico **não** vai aqui — é amarrada depois, no 2º passo (ver "Dependências
em 2 passos").

## Comando: story (feature | bug | chore) sob um épico

Escolha o tipo pela natureza do achado:
- `feature` — nova capacidade (ex.: criar `ci.yml`, criar `docs/adr/`).
- `bug` — defeito/regressão/comportamento incorreto.
- `chore` — manutenção sem mudança de comportamento (refactor, mover função, trocar `print`
  por logger, limpar dead code). **A maioria dos achados de diagnóstico é `chore`.**

```
guia <feature|bug|chore> "<título ≤60 chars>" \
  --under E-NNN \             # pendura a story no épico (hierarquia de 2 níveis)
  --status backlog \
  --origin "<fonte>" \
  --context "<contexto + Skills-base: ...>"
```

Retorna `D-NNN created: <título>`. **Capture o `D-NNN` do stdout** de cada criação. O
encadeamento entre stories **não** é feito aqui: crie todas primeiro, depois amarre por id
capturado (ver "Dependências em 2 passos").

## Template do `--context` (sempre com Skills-base)

Cada contexto deve conter, no mínimo:

1. **O quê + porquê** do achado (uma a duas frases).
2. **Fonte/evidência**: arquivo do diagnóstico e `arquivo:linha` do achado.
3. **`Skills-base: <skills>`** — obrigatório, derivado do mapa da `skill-router`.
4. **`Estratégia não-regressão PROD: <...>`** — obrigatório **quando a story remove/genericiza**
   algo que existe em produção. Padrão: **identidade canônica + fallback + exemplo neutro
   versionado + validação antes/depois**.
5. Marcas relevantes: `[Opcional]` se baixa prioridade; aviso de **lock** se o achado tocar
   arquivo travado (o unlock é tratado na implementação, não aqui).

**Exemplo (chore de backend-arquitetura):**

```
--context "Quebrar ciclo service->router: ExportService importa _calcular_totais
de routers/pedidos.py (export.py:788) -> dependencia invertida. Acao: mover a funcao para
services/calculo_totais.py; router chama de la. Fonte: docs/diagnostico/diagnostico-AAAA-MM-DD.md
(clean-architecture-guardian, achado #1). Skills-base: clean-architecture-guardian, uncle-bob-craft."
```

**Exemplo (chore de REMOÇÃO — com estratégia anti-regressão):**

```
--context "Genericizar a identidade visual fora do codigo do produto: remover referencias
hardcoded a marca atual em X/Y. Fonte: docs/diagnostico/diagnostico-AAAA-MM-DD.md (achado #7).
Skills-base: clean-code-review. Estrategia nao-regressao PROD: manter a identidade canonica em
instance/ (sobrevive ao pull); fallback quando ausente; versionar um exemplo neutro no repo;
validar o documento gerado antes/depois (a marca do tenant ativo continua aparecendo)."
```

## Dependências em 2 passos (capturar id → amarrar → conferir)

**Nunca** passe um `D-NNN`/`E-NNN` presumido ("o próximo número"). Sessões concorrentes
consomem ids fora de ordem, e um número chutado pode apontar para uma **tarefa alheia**. O fluxo
correto tem três etapas:

```
# 1) CRIAR tudo, capturando o id REAL do stdout de cada criação (sem --depends-on):
#    guia epic ...   -> "E-NNN created: ..."
#    guia chore ...  -> "D-NNN created: ..."
#    guarde cada id numa variável.

# 2) AMARRAR por id capturado (2º passo):
guia depends add D-<filha> --on D-<pai capturado>     # story depende de story
guia depends add E-<b>     --on E-<a capturado>        # épico depende de épico

# 3) CONFERIR todas as arestas — prova que nada aponta para tarefa errada:
guia depends list
```

### Padrão de captura de id (shell)

Crie tudo primeiro guardando cada id; só depois amarre as arestas por id capturado:

```bash
G='python <caminho>/guia.py'
mk(){ $G "$1" "$2" --under "$3" --status backlog --origin "$ORIG" \
       --context "$4" 2>&1 | grep -oE 'D-[0-9]+' | head -1; }   # captura o id REAL do stdout

# passo 1 — criar, capturando ids (nunca presuma o próximo número):
EPIC=E-NNN   # o id do épico capturado na criação dele
A=$(mk chore "Quebrar ciclo service->router"   "$EPIC" "<ctx ... Skills-base: ...>")
B=$(mk chore "Fatiar router extraindo service" "$EPIC" "<ctx ... Skills-base: ...>")

# passo 2 — amarrar por id capturado:
$G depends add "$B" --on "$A"     # B depende de A (mesmo arquivo/região)

# passo 3 — conferir:
$G depends list
```

## Verificar a árvore criada

```
guia status E-NNN     # mostra o épico, progresso e as stories filhas
```

Use na Fase 2 (checklist de cobertura) para **provar** que todas as stories foram criadas.

## Lembretes

- **Tudo em `--status backlog`.** Esta skill planeja; não inicia trabalho.
- Títulos curtos e imperativos (≤60 chars); o detalhe vai no `--context`.
- **Dependência nunca por id presumido.** Capture o id do stdout e amarre no 2º passo com
  `guia depends add`; confira com `guia depends list`.
- **Story de remoção** carrega `Estratégia não-regressão PROD:` no `--context`.
- Honre `.guia/locks/registry.yaml`: não edite arquivos travados; se um achado tocar um, só
  **registre o aviso** no contexto da story.

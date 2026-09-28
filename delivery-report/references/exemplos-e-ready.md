# Exemplos trabalhados + costura com o `guia:ready`

> Os exemplos vêm de **projetos diferentes** (um .NET com planilha como fonte de
> verdade, um Python/React com render de vídeo). O formato é o que importa: troque os
> comandos pelos do portão do seu projeto e a "planilha" pela fonte de verdade que ele
> declarar — ou omita a linha, se ele não declara nenhuma.

Profundidade que não precisa estar no `SKILL.md`. Leia quando quiser ver o template
preenchido de ponta a ponta, ou na hora de promover o relatório para um `ready`.

## Índice
- [Exemplo 1 — backend: cálculo de domínio (preço médio)](#exemplo-1)
- [Exemplo 2 — frontend: componente/tela (card de posição)](#exemplo-2)
- [Exemplo 3 — externalização em PROD (não-regressão + ação do operador)](#exemplo-3)
- [Mapa relatório → `guia:ready` (passo a passo)](#mapa-ready)
- [Caso sem tarefa `.guia` (fallback chat)](#sem-tarefa)
- [Variante de formato curto](#formato-curto)

---

<a id="exemplo-1"></a>
## Exemplo 1 — backend .NET: cálculo de domínio (preço médio)

Contexto: o agente implementou `AverageCostCalculator` test-first. Há tarefa ativa
`F-012` ("Cálculo de preço médio de ações"). O relatório anexado ao fim da resposta:

```markdown
## ✅ O que foi feito
- `AverageCostCalculator.Average()` calcula o preço médio como média ponderada do
  volume pela quantidade (`backend/src/Domain/Pricing/AverageCostCalculator.cs:18`) · RN-02 / RN-08
- Bonificação entra com `Amount = 0`: soma quantidade, não altera o custo
  (`AverageCostCalculator.cs:34`) · RN-15
- **Decisões:** arredondamento monetário fixado em `MidpointRounding.AwayFromZero`
  (a planilha arredonda "meio para cima"), pinado em teste citando RN-08.

## 🔍 Como validar
**Automático (rodei e passou):**
- `dotnet test --filter "FullyQualifiedName~AverageCost"` → esperado: 7 testes verdes
**Manual (você confere em uso real):**
1. Lançar 100 @ 10,00 e 50 @ 13,00 no mesmo ativo → o preço médio exibido deve ser 11,00
**Cálculo vs. planilha:** `Histórico Ações!F23` = 11,00 (tolerância de centavos)

## 📋 Feito vs. faltando — combinado: F-012
- [x] Preço médio ponderado (compras)
- [x] Bonificação sem alterar custo (RN-15)
- [ ] Desdobramento/grupamento ajustando quantidade — próximo passo: teste RED para RN-17
**Pontos a confirmar:** a planilha trata "compra com taxa" somando a taxa ao custo?
Não achei a célula que comprova — confirmar antes de implementar RN-09.
**Próximo passo sugerido:** atacar desdobramento (RN-17) ou fechar F-012 sem ele e abrir issue.

## ↪ Pronto para `ready` (Guia Fluxo)
summary: "Preço médio ponderado + bonificação (RN-02/08/15)" | file: backend/src/Domain/Pricing/AverageCostCalculator.cs |
validation: "dotnet test --filter ~AverageCost (7 verdes)" |
pending: "Desdobramento RN-17 não implementado; confirmar tratamento de taxa de compra (RN-09)"
```

Por que funciona: cada mudança tem arquivo:linha e RN; valida automático **e**
manual; confere contra a célula da planilha; o `[ ]` aberto tem próximo passo; a
dúvida virou "ponto a confirmar" em vez de suposição silenciosa.

---

<a id="exemplo-2"></a>
## Exemplo 2 — frontend: componente/tela (card de posição)

Contexto: sem tarefa `.guia` ativa (`current-task.json` = `{}`). O combinado veio do
chat: "fazer o card de posição mostrar lucro/prejuízo por cor + sinal, com estados
de carregando e erro".

```markdown
## ✅ O que foi feito
- `PositionCard` exibe lucro/prejuízo com cor + sinal (verde `+`, vermelho `−`)
  (`frontend/src/features/positions/PositionCard.tsx:27`)
- Estados de carregando (skeleton) e erro (mensagem + retry) cobertos
  (`PositionCard.tsx:41`) · plano-ux: estados vazio/carregando/erro/sucesso
- **Decisões:** sinal/cor não dependem só de cor (acessibilidade WCAG AA) — o `+/−`
  carrega a informação para quem não distingue as cores.

## 🔍 Como validar
**Automático (rodei e passou):**
- `npm run test -- PositionCard` → esperado: 5 testes verdes (sucesso, lucro,
  prejuízo, carregando, erro)
**Manual (você confere em uso real):**
1. Abrir a carteira com um ativo em lucro → card verde com `+R$…`
2. Forçar erro de rede (DevTools offline) → card mostra erro + botão "Tentar de novo"
**Cálculo vs. planilha:** n/a (sem número novo; reusa o consolidado já testado)

## 📋 Feito vs. faltando — combinado: acordado no chat
- [x] Cor + sinal para ganho/perda
- [x] Estados carregando e erro
- [ ] Estado vazio (carteira sem ativos) — próximo passo: combinar a copy do vazio
**Pontos a confirmar:** o texto do estado de erro ("Tentar de novo") está ok ou
prefere outro tom? (ux-copy)
**Próximo passo sugerido:** fechar o estado vazio para completar os 4 estados do plano-ux.
```

Note: sem tarefa formal, o "combinado" é o chat, e está rotulado como tal. O número
financeiro foi reusado, então "Cálculo vs. planilha" virou `n/a` em vez de inventar
uma conferência.

---

<a id="exemplo-3"></a>
## Exemplo 3 — externalização em PROD (não-regressão + ação do operador)

Contexto: tarefa `F-041` ("Genericizar o mascote para publicação no GitHub"). A
mudança **externaliza** a identidade do mascote do repositório para `instance/`, para
o app público não trazer o mascote embutido. O risco é regredir a produção — o canal
real depende do mascote nos overlays. O relatório precisa **provar** que PROD segue
idêntico **e** listar o que o dono materializa antes de fechar.

```markdown
## ✅ O que foi feito
- Mascote deixa de ser embutido: leitura passa a `instance/channels/<ativo>/editorial/`
  com fallback vazio quando ausente (`backend/app/channels.py:88`)
- `public/mascote` vira cache materializado por canal, não asset versionado
  (`video-renderer/remotion.config.ts:31`)
- **Decisões:** identidade fica em `instance/` (sobrevive a `git pull`); o repo público
  não carrega o mascote, mas PROD continua lendo do canal ativo.

## 🔍 Como validar
**Automático (rodei e passou):**
- `pytest tests/test_channels.py -k mascote` → esperado: 4 testes verdes (com e sem `instance/`)
**Manual (você confere em uso real):**
1. Abrir um projeto do canal ativo e renderizar um corte → overlays do mascote presentes
**Não-regressão em PROD (antes → depois):**
- Render do corte `abc123` **antes** desta mudança vs. **depois**: mesmos overlays,
  mesmos frames de mascote — `ffmpeg -i antes.mp4 ... hash` == `depois.mp4` (idêntico).
- `GET /api/canais/ativo/identidade` → payload igual antes/depois (mesmo handle/nome/crédito).

## 📋 Feito vs. faltando — combinado: F-041
- [x] Leitura do mascote a partir de `instance/` com fallback
- [x] `public/mascote` como cache (fingerprint invalida por canal)
- [ ] Onboarding no README para quem clona sem mascote — próximo passo: seção "materializar mascote"
**Ações do operador em PROD (antes de concluir):**
- [ ] Criar `instance/channels/<ativo>/editorial/mascote.yaml` no ambiente real →
  conferir: `GET /identidade` responde com o mascote correto
- [ ] Materializar `public/mascote` (rodar o sync do canal ativo) →
  conferir: um render de teste mostra os overlays; sem isso, o mascote some silenciosamente
**Pontos a confirmar:** o canal ativo em PROD já tem o `mascote.yaml` versionado em
`instance/`, ou preciso gerar a partir do backup antes do primeiro render?
**Próximo passo sugerido:** materializar `instance/` em PROD e rodar um render de fumaça antes do `finish`.
```

Por que funciona: a mudança **remove algo do lugar**, então o "não regrediu" não é
promessa — há o diff render-antes/render-depois e o payload idêntico. E os passos que
só o dono executa em produção (`mascote.yaml`, `public/mascote`) estão como `[ ]`
explícitos com *como conferir*, prontos para virar `--pending` — em vez de enterrados
no corpo, que foi exatamente a lacuna dos épics de externalização.

---

<a id="mapa-ready"></a>
## Mapa relatório → `guia:ready` (passo a passo)

O `guia:ready` aceita quatro flags repetíveis. Para promover o relatório:

| Origem no relatório | Vira | Observação |
|---|---|---|
| Cada bullet de "✅ O que foi feito" | `--summary "<texto>"` | uma flag por ponto |
| Cada `arquivo:linha` citado | `--file <caminho>` | só o caminho, sem `:linha` |
| Cada item de "🔍 Automático (rodei e passou)" + o diff de "🔍 Não-regressão em PROD" | `--validation "<comando>"` | é o que **passou / foi provado** |
| "🔍 Manual", itens `[ ]`, "📋 Ações do operador em PROD" e "Pontos a confirmar" | `--pending "<gap>"` | o que o humano ainda confere / executa |

Comando montado a partir do Exemplo 1 (id real lido de `current-task.json`):

```text
ready F-012 \
  --summary "Preço médio ponderado + bonificação (RN-02/08/15)" \
  --file backend/src/Domain/Pricing/AverageCostCalculator.cs \
  --validation "dotnet test --filter ~AverageCost (7 verdes)" \
  --pending "Desdobramento RN-17 pendente" \
  --pending "Confirmar tratamento de taxa de compra (RN-09)"
```

Lembre: **esta skill não roda `ready`/`finish`**. Ela entrega o conteúdo pronto;
quem decide promover (e quando) é o fluxo do Guia / o desenvolvedor. O `ready`
move o status para *Aguardando validacao*; após o humano validar em uso real,
`finish`/`validate` fecha em *Validada*.

---

<a id="sem-tarefa"></a>
## Caso sem tarefa `.guia` (fallback chat)

`current-task.json` vazio (`{}`) é o estado atual do projeto. Nesse caso:
- A seção 3 usa "combinado: acordado no chat".
- A seção 4 (`↪ Pronto para ready`) é **opcional** — inclua só se o usuário sinalizar
  que vai criar/abrir uma tarefa para esta entrega; caso contrário, omita-a para não
  sugerir um fluxo que não está ativo.

---

<a id="formato-curto"></a>
## Variante de formato curto

Para uma mudança pequena mas verificável (ex.: corrigir o sinal de um percentual num
helper já testado):

```markdown
**Feito:** `Percentage.Format()` agora prefixa `+` em valores positivos (`frontend/src/lib/format.ts:12`).
**Validar:** `npm run test -- format` → esperado: verde (caso "+1,5%" coberto).
**Falta:** nada.
```

Mantém os três sinais (feito / validar / falta) sem o peso das 4 seções. Abaixo
disso (typo, rename de variável), uma frase comum basta — não ritualize o trivial.

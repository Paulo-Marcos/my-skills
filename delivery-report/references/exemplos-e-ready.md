# Exemplos trabalhados + costura com o `guia:ready`

> Os exemplos são **ilustrativos e de projetos diferentes** (um .NET com planilha
> como fonte de verdade, um React, um Python que gera documentos). O formato é o que importa: troque os
> comandos pelos do portão do seu projeto e a "planilha" pela fonte de verdade que ele
> declarar — ou omita a linha, se ele não declara nenhuma.

Profundidade que não precisa estar no `SKILL.md`. Leia quando quiser ver o template
preenchido de ponta a ponta, ou na hora de promover o relatório para um `ready`.

## Índice
- [Exemplo 1 — backend: cálculo de domínio (encargos de atraso)](#exemplo-1)
- [Exemplo 2 — frontend: componente/tela (card de métrica)](#exemplo-2)
- [Exemplo 3 — externalização em PROD (não-regressão + ação do operador)](#exemplo-3)
- [Mapa relatório → `guia:ready` (passo a passo)](#mapa-ready)
- [Caso sem tarefa `.guia` (fallback chat)](#sem-tarefa)
- [Variante de formato curto](#formato-curto)

---

<a id="exemplo-1"></a>
## Exemplo 1 — backend .NET: cálculo de domínio (encargos de atraso)

Contexto: o agente implementou `LateFeeCalculator` test-first. Há tarefa ativa
`F-NNN` ("Cálculo de encargos de fatura em atraso"). Os IDs de regra abaixo são
ilustrativos. O relatório anexado ao fim da resposta:

```markdown
## ✅ O que foi feito
- `LateFeeCalculator.Total()` soma multa fixa sobre o valor da fatura e juros
  diários pro rata pelos dias de atraso (`backend/src/Domain/Billing/LateFeeCalculator.cs:18`) · RN-01 / RN-02
- Atraso dentro da carência não gera encargo: dias de carência saem da contagem
  (`LateFeeCalculator.cs:34`) · RN-03
- **Decisões:** arredondamento monetário fixado em `MidpointRounding.AwayFromZero`
  (a planilha arredonda "meio para cima"), pinado em teste citando RN-02.

## 🔍 Como validar
**Automático (rodei e passou):**
- `dotnet test --filter "FullyQualifiedName~LateFee"` → esperado: 7 testes verdes
**Manual (você confere em uso real):**
1. Fatura de 1.000,00 vencida há 10 dias, sem carência → encargo exibido deve ser 23,33
**Cálculo vs. planilha:** `Tabela de Cobrança!F23` = 23,33 (tolerância de centavos)

## 📋 Feito vs. faltando — combinado: F-NNN
- [x] Multa + juros pro rata
- [x] Carência sem encargo (RN-03)
- [ ] Teto de encargo por fatura — próximo passo: teste RED para RN-04
**Pontos a confirmar:** a planilha aplica juros sobre o valor com multa ou só sobre
o principal? Não achei a célula que comprova — confirmar antes de implementar RN-05.
**Próximo passo sugerido:** atacar o teto (RN-04) ou fechar F-NNN sem ele e abrir issue.

## ↪ Pronto para `ready` (Guia Fluxo)
summary: "Multa + juros pro rata + carência (RN-01/02/03)" | file: backend/src/Domain/Billing/LateFeeCalculator.cs |
validation: "dotnet test --filter ~LateFee (7 verdes)" |
pending: "Teto RN-04 não implementado; confirmar base de cálculo dos juros (RN-05)"
```

Por que funciona: cada mudança tem arquivo:linha e RN; valida automático **e**
manual; confere contra a célula da planilha; o `[ ]` aberto tem próximo passo; a
dúvida virou "ponto a confirmar" em vez de suposição silenciosa.

---

<a id="exemplo-2"></a>
## Exemplo 2 — frontend: componente/tela (card de métrica)

Contexto: sem tarefa `.guia` ativa (`current-task.json` = `{}`). O combinado veio do
chat: "fazer o card de métrica mostrar a variação contra o período anterior por cor
+ sinal, com estados de carregando e erro".

```markdown
## ✅ O que foi feito
- `MetricCard` exibe a variação com cor + sinal (verde `+`, vermelho `−`)
  (`frontend/src/features/dashboard/MetricCard.tsx:27`)
- Estados de carregando (skeleton) e erro (mensagem + retry) cobertos
  (`MetricCard.tsx:41`) · checklist de UX: estados vazio/carregando/erro/sucesso
- **Decisões:** sinal/cor não dependem só de cor (acessibilidade WCAG AA) — o `+/−`
  carrega a informação para quem não distingue as cores.

## 🔍 Como validar
**Automático (rodei e passou):**
- `npm run test -- MetricCard` → esperado: 5 testes verdes (sucesso, alta,
  queda, carregando, erro)
**Manual (você confere em uso real):**
1. Abrir o painel com uma métrica em alta → card verde com `+12%`
2. Forçar erro de rede (DevTools offline) → card mostra erro + botão "Tentar de novo"
**Cálculo vs. planilha:** n/a (sem número novo; reusa o consolidado já testado)

## 📋 Feito vs. faltando — combinado: acordado no chat
- [x] Cor + sinal para alta/queda
- [x] Estados carregando e erro
- [ ] Estado vazio (métrica sem dados no período) — próximo passo: combinar a copy do vazio
**Pontos a confirmar:** o texto do estado de erro ("Tentar de novo") está ok ou
prefere outro tom?
**Próximo passo sugerido:** fechar o estado vazio para completar os 4 estados do checklist.
```

Note: sem tarefa formal, o "combinado" é o chat, e está rotulado como tal. O número
foi reusado, então "Cálculo vs. planilha" virou `n/a` em vez de inventar uma
conferência.

---

<a id="exemplo-3"></a>
## Exemplo 3 — externalização em PROD (não-regressão + ação do operador)

Contexto: tarefa `F-NNN` ("Tirar a marca do cliente do repositório para publicá-lo").
A mudança **externaliza** a identidade visual (logo, cores, rodapé) do repositório
para `instance/`, para o código público não trazer a marca embutida. O risco é
regredir a produção — os documentos gerados dependem da marca. O relatório precisa
**provar** que PROD segue idêntico **e** listar o que o operador materializa antes
de fechar.

```markdown
## ✅ O que foi feito
- Marca deixa de ser embutida: leitura passa a `instance/tenants/<ativo>/branding.yaml`
  com fallback neutro quando ausente (`backend/app/tenants.py:88`)
- `public/branding` vira cache materializado por tenant, não asset versionado
  (`frontend/vite.config.ts:31`)
- **Decisões:** identidade fica em `instance/` (sobrevive a `git pull`); o repo público
  não carrega a marca, mas PROD continua lendo do tenant ativo.

## 🔍 Como validar
**Automático (rodei e passou):**
- `pytest tests/test_tenants.py -k branding` → esperado: 4 testes verdes (com e sem `instance/`)
**Manual (você confere em uso real):**
1. Gerar o PDF de uma fatura do tenant ativo → logo, cores e rodapé presentes
**Não-regressão em PROD (antes → depois):**
- PDF da fatura `abc123` **antes** desta mudança vs. **depois**: mesmo conteúdo
  renderizado — hash das páginas rasterizadas de `antes.pdf` == `depois.pdf` (idêntico).
- `GET /api/tenants/ativo/branding` → payload igual antes/depois (mesmo nome/logo/rodapé).

## 📋 Feito vs. faltando — combinado: F-NNN
- [x] Leitura da marca a partir de `instance/` com fallback
- [x] `public/branding` como cache (fingerprint invalida por tenant)
- [ ] Onboarding no README para quem clona sem marca — próximo passo: seção "materializar a marca"
**Ações do operador em PROD (antes de concluir):**
- [ ] Criar `instance/tenants/<ativo>/branding.yaml` no ambiente real →
  conferir: `GET /branding` responde com a marca correta
- [ ] Materializar `public/branding` (rodar o sync do tenant ativo) →
  conferir: um PDF de teste mostra o logo; sem isso, a marca some silenciosamente
**Pontos a confirmar:** o tenant ativo em PROD já tem o `branding.yaml` em
`instance/`, ou preciso gerar a partir do backup antes da primeira fatura?
**Próximo passo sugerido:** materializar `instance/` em PROD e gerar um PDF de fumaça antes do `finish`.
```

Por que funciona: a mudança **remove algo do lugar**, então o "não regrediu" não é
promessa — há o diff PDF-antes/PDF-depois e o payload idêntico. E os passos que
só o operador executa em produção (`branding.yaml`, `public/branding`) estão como `[ ]`
explícitos com *como conferir*, prontos para virar `--pending` — em vez de enterrados
no corpo, que é a lacuna mais comum em mudanças de externalização.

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
ready F-NNN \
  --summary "Multa + juros pro rata + carência (RN-01/02/03)" \
  --file backend/src/Domain/Billing/LateFeeCalculator.cs \
  --validation "dotnet test --filter ~LateFee (7 verdes)" \
  --pending "Teto RN-04 pendente" \
  --pending "Confirmar base de cálculo dos juros (RN-05)"
```

Lembre: **esta skill não roda `ready`/`finish`**. Ela entrega o conteúdo pronto;
quem decide promover (e quando) é o fluxo do Guia / o desenvolvedor. O `ready`
move o status para *Aguardando validacao*; após o humano validar em uso real,
`finish`/`validate` fecha em *Validada*.

---

<a id="sem-tarefa"></a>
## Caso sem tarefa `.guia` (fallback chat)

Quando `current-task.json` está vazio (`{}`) ou não existe:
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

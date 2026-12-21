# Aplicar ao domínio do projeto — glossário, telas e regras

Os princípios da skill são agnósticos de domínio. Para aplicá-los a um produto real,
monte uma **camada do domínio**: o **vocabulário** que a UI usa e o mapa **tela →
regra → validação/estado**. Esta camada é uma **ponte**, não a fonte de verdade —
quando houver conflito, vale o documento canônico do projeto.

Antes de decidir, procure no repositório (os nomes variam):

- o plano de UX (princípios, inventário de telas, estados, copy, tokens);
- o catálogo de regras de negócio (ex.: `RN-xx`) e o registro de decisões/escopo
  (ex.: `D-NNN`, ADRs);
- as instruções do agente (`CLAUDE.md`/`AGENTS.md`), seção de regras de UX, se houver.

Se o projeto cataloga regras, **cite a origem** (`RN-xx`, `D-NNN`) ao aplicar uma —
quem lê a decisão de UX consegue rastrear de onde ela veio. Se não houver nada disso,
construa o glossário e o mapa abaixo com o usuário e proponha guardá-los no repositório.

O exemplo usado ao longo desta página é um **app de carteira de ações** (MVP, um
usuário). Troque pelos termos e regras do seu domínio; a forma é a mesma.

## 1. Glossário (use estes nomes na UI)

Uma linha por conceito: o termo que aparece na tela, o que significa e **como
aparece** (formato, estado, restrição). É daqui que saem rótulos, colunas e mensagens.

| Termo (UI) | Significado | Como aparece |
|---|---|---|
| **Ativo** | Ação identificada pelo código (ex.: PETR4) | Código em MAIÚSCULAS; único por dono |
| **Operação** | Compra ou Venda de um ativo numa data | Tipo: **Compra** \| **Venda** (não "transação") |
| **Quantidade** | Volume de ações | Decimal (permite fracionário) |
| **Preço médio** | Custo unitário da posição (volume ÷ quantidade) | Calculado, não editável |
| **Posição** | Saldo de ações em aberto no ativo | Badge **Aberta** / **Fechada** |
| **Preço atual** | Cotação de mercado ou último preço conhecido | Com estado: online / "último preço de DD/MM" |
| **Valor de mercado** | Preço atual × quantidade | Zero **com motivo** se sem cotação |
| **Variação** | Lucro/prejuízo **não realizado** (atual − médio) | R$/% por cor + sinal + ícone |
| **Lucro realizado** | Resultado de vendas concluídas | **Omitido** enquanto aberto, não "R$ 0,00" |
| **Proventos** | Distribuição: dividendo, JCP, rendimento, bonificação | Tipo por **seleção** (enum), nunca texto |
| **Bonificação em ativos** | Provento que aumenta quantidade, sem R$ | Separada de "proventos em R$" |
| **Consolidado** | Resumo agregado | Filtro **Global / Ativos / Inativos** |
| **Status do ativo** | Ativo (posição > 0) / Inativo (= 0) | Badge derivado do saldo |

Liste também o que **evitar** na UI — sinônimos e jargão técnico que o usuário não
diz. No exemplo: "stock", "papel", "transação", e o código técnico como rótulo de
coluna visível (use "Ativo").

## 2. Mapa tela → regra → validação/estado

Para cada tela do inventário, anote os ganchos de usabilidade que ela precisa
garantir: o número que domina, os estados, as regras que viram validação e as
ações que pedem confirmação. No exemplo:

**Dashboard** — patrimônio, lucro (realizado + não realizado), proventos, distribuição.
- Número-herói: patrimônio total (hierarquia, ver `aparecer.md` §1).
- Estados: vazio (primeiro uso) / carregando / **erro de cotação** / ok.
- Ganho/perda sempre cor + sinal + ícone; consolidado com filtro Global/Ativos/Inativos.

**Carteira** — tabela rica de posições.
- Colunas: Ativo, Qtd, Preço médio, Preço atual, Variação %, Proventos, Total %.
- Números à direita + tabulares; variação colorida com sinal.
- Badge de posição Aberta/Fechada; valor de mercado zero **com motivo** sem cotação.

**Operações** — lista paginada + formulário (compra/venda).
- Prevenção de erro: quantidade > 0; valores ≥ 0; **data não futura**;
  **venda ≤ posição na data** (bloqueio + explicação).
- Confirmar exclusão de operação; estados: vazio / validação / sucesso.

**Proventos** — lista + formulário.
- Tipo por seleção (enum); **bonificação em ativos** entra como quantidade, não como
  R$; data do provento ≥ data da compra mais antiga.

**Ativos** — cadastro (código, nome, classe, símbolo de cotação).
- Código em MAIÚSCULAS e **único por dono**; classe por seleção, não texto livre.

**Cotações** (ação) — "Atualizar cotações" + status da última atualização.
- Estado de conectividade explícito: online / "último preço de DD/MM" / indisponível;
  a atualização dá feedback de status (heurística #1).

## 3. Regras de UX já decididas (não reabrir sem motivo)

Registre aqui o que o projeto já decidiu, para não rediscutir a cada tela. Exemplo de
lista típica:
- Cor com significado **e nunca só cor** (ganho/perda com sinal/ícone).
- Estados obrigatórios em **toda** tela: vazio / carregando / erro / sucesso.
- Prevenção de erro > correção; confirmar ações destrutivas.
- Tema claro/escuro; responsivo **desktop-first**; números tabulares; WCAG 2.1 AA.
- Escopo do MVP restrito a uma classe de ativo: nada de telas para o que está fora do
  escopo, mesmo que o modelo de dados já preveja (ex.: dono/conta).

## 4. Decisões de escopo que afetam a UI

Cada decisão de escopo tem um efeito visível na interface; mapeie-o para a decisão
não se perder entre o documento e a tela. Exemplo:

| Decisão (ex.: `D-NNN`) | Efeito na UI |
|---|---|
| MVP só com ações | Menu enxuto; sem telas de outras classes |
| Cotação online + histórico + fallback | Estados de conectividade; "último preço de DD/MM" |
| Um usuário por enquanto | Sem seletor de usuário/conta na UI |
| Custo médio (não FIFO) | Sem tela de "vincular venda a lote"; lucro calculado |

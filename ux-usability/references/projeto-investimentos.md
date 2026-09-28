# Aplicar ao projeto — Controle de Investimentos (Ações, MVP)

A camada específica: o **vocabulário** do domínio e o mapa **tela → regra →
validação/estado**. Esta referência é uma **ponte**, não a fonte de verdade — quando
houver conflito, vale o documento canônico:

- UX: `docs/01-especificacao/plano-ux.md` (princípios, inventário de telas, estados, copy, tokens).
- Regras de negócio: `docs/00-analise-excel/fase1-regras-negocio.md` (RN-01..RN-32).
- Decisões/escopo: `docs/01-especificacao/decisoes-e-escopo.md` (D-001..D-006).
- `CLAUDE.md` → seção "Regras de UX".

> Caminhos relativos à **raiz do repositório `investimentos`** (o diretório de trabalho
> do agente ao usar esta skill). Sempre cite a origem (RN-xx / D-xxx / aba!célula) ao
> aplicar uma regra — convenção do projeto.

## 1. Glossário PT-BR (use estes nomes na UI)

| Termo (UI) | Significado | Como aparece |
|---|---|---|
| **Ativo / Ticker** | Ação identificada (PETR4, VALE3) | Ticker em MAIÚSCULAS; único por dono (RN-32) |
| **Operação** | Compra ou Venda de um ativo numa data | Tipo: **Compra** \| **Venda** (não "transação") |
| **Quantidade** | Volume de ações | Decimal (permite fracionário) |
| **Preço médio** | Custo unitário da posição (Volume ÷ Qtd) | Calculado, não editável (RN-02) |
| **Posição** | Saldo de ações em aberto no ativo | Badge **Aberta** / **Fechada** (RN-07) |
| **Preço atual** | Cotação de mercado (brapi) ou fallback | Com estado: online / "último preço de DD/MM" (RN-11) |
| **Valor de mercado** | Preço atual × quantidade | Zero **com motivo** se sem cotação (RN-13) |
| **Variação** | Lucro/prejuízo **não realizado** (atual − médio) | R$/% por cor + sinal + ícone (RN-14) |
| **Lucro realizado** | Resultado de vendas concluídas | **Omitido** enquanto aberto, não "R$ 0,00" (RN-05) |
| **Proventos** | Distribuição: dividendo, JCP, rendimento, bonificação | Tipo por **seleção** (enum), nunca texto (RN-16) |
| **Bonificação em ativos** | Provento que aumenta quantidade, sem R$ | Separada de "proventos em R$" (RN-17) |
| **Consolidado** | Resumo agregado | Filtro **Global / Ativos / Inativos** (RN-20) |
| **Status do ativo** | Ativo (posição > 0) / Inativo (= 0) | Badge derivado do saldo (RN-10) |

Evite na UI: "stock", "papel", "transação", "ticker" como rótulo de coluna visível
(use "Ativo"), e qualquer jargão técnico que o investidor não diz.

## 2. Mapa tela → regra → validação/estado

Telas do MVP (inventário em `plano-ux.md`). Para cada uma, os ganchos de usabilidade a
garantir:

**Dashboard** — patrimônio, lucro (realizado + não realizado), proventos, distribuição.
- Número-herói: patrimônio total (hierarquia, ver `aparecer.md` §1).
- Estados: vazio (primeiro uso) / carregando / **erro de cotação** / ok.
- Ganho/perda sempre cor + sinal + ícone; consolidado com filtro Global/Ativos/Inativos (RN-20).

**Carteira** — tabela rica de posições.
- Colunas: Ativo, Qtd, Preço médio, Preço atual, Variação %, Proventos, Total %.
- Números à direita + tabulares; variação colorida com sinal (RN-14).
- Badge de posição Aberta/Fechada (RN-07); valor de mercado zero **com motivo** sem cotação (RN-13).

**Operações** — lista paginada + formulário (compra/venda).
- Prevenção de erro: Qtd > 0 (RN-02); valores ≥ 0 (RN-03); **data não futura**;
  **venda ≤ posição na data** (bloqueio + explicação) (RN-01/RN-07).
- Confirmar exclusão de operação; estados: vazio / validação / sucesso.

**Proventos** — lista + formulário.
- Tipo por seleção (enum) (RN-16); **bonificação em ativos** entra como quantidade, não
  como R$ (RN-17); data do provento ≥ data da compra mais antiga (RN-15).

**Ativos** — cadastro (ticker, nome, classe, símbolo de cotação).
- Ticker MAIÚSCULO e **único por dono** (RN-32); classe por seleção, não texto livre.

**Cotações** (ação) — "Atualizar cotações" + status da última atualização.
- Estado de conectividade explícito: online / "último preço de DD/MM" / indisponível
  (RN-11 / D-002); a atualização dá feedback de status (heurística #1).

## 3. Regras de UX já decididas no projeto (não reabrir sem motivo)

Do `plano-ux.md` e `CLAUDE.md`:
- Cor com significado **e nunca só cor** (ganho/perda com sinal/ícone).
- Estados obrigatórios em **toda** tela: vazio / carregando / erro / sucesso.
- Prevenção de erro > correção; confirmar ações destrutivas.
- Tema claro/escuro; responsivo **desktop-first**; números tabulares; WCAG 2.1 AA.
- Escopo MVP = **só Ações** (D-001): nada de fundos, renda fixa, multiusuário na UI
  agora (mas `OwnerId` existe no modelo — D-004).

## 4. Decisões de escopo que afetam a UI

| Decisão | Efeito na UI |
|---|---|
| **D-001** MVP só Ações | Menu enxuto; sem telas de outras classes |
| **D-002** Cotação online + histórico + fallback | Estados de conectividade; "último preço de DD/MM" |
| **D-004** Single-user agora | Sem seletor de usuário/conta na UI |
| **D-005** Custo médio (não FIFO) | Sem tela de "vincular venda a lote"; lucro calculado |

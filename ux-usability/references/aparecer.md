# Aparecer — hierarquia, densidade, estados, exibição financeira

Como cada coisa deve **aparecer** para que o olhar vá ao que importa e cada situação
seja tratada. Aqui está a decisão de UX (o que mostrar, com que peso, em que estado).
A **estética** (paleta, tipografia, "cara") é da `frontend-design`; a **implementação
em React** (o switch dos estados, `Intl`, skeleton) é da `react-frontend-engineer`.

## Índice
1. Hierarquia visual
2. Espaçamento e densidade
3. Camadas: resumo → detalhe
4. Os quatro estados (conteúdo de cada um)
5. Exibição financeira (dinheiro, ganho/perda, %)
6. Tabelas densas

## 1. Hierarquia visual

O usuário deve saber **onde olhar primeiro** sem ler tudo (Refactoring UI — Hierarchy).

- Estabeleça importância com **tamanho + peso + cor + espaço**, combinados — não só
  fonte maior. O número-herói da tela (ex.: patrimônio total) maior e mais forte;
  rótulos e metadados, menores e mais claros.
- **Desenhe em escala de cinza primeiro.** Se a hierarquia só se sustenta com cor, é
  frágil — e exclui quem não distingue cores. Cor entra por último, com significado.
- Reduza a competição: nem tudo pode estar em negrito. Destaque é relativo — destacar
  tudo é destacar nada.

## 2. Espaçamento e densidade

- Use um **sistema de espaçamento** por unidade-base (múltiplos de 4/8 px). Consistência
  de espaçamento lê como ordem.
- **Comece com espaço sobrando e reduza** até o suficiente; densidade compacta é uma
  escolha deliberada (ex.: tabela de carteira), não o default de toda tela.
- Espaço em branco agrupa e separa melhor que linhas/bordas — use divisórias só quando
  o espaço não basta.

## 3. Camadas: resumo → detalhe (progressive disclosure)

- Mostre o **essencial** na superfície; esconda o avançado num segundo nível
  (expandir, abrir detalhe, drawer). O frequente nunca fica atrás de um clique extra.
- **No máximo ~2 níveis** de disclosure; mais que isso desorienta (NN/g — *Progressive
  Disclosure*).
- Rotule o gatilho de expandir com expectativa clara ("Ver operações do ativo"), não
  um "..." mudo.

## 4. Os quatro estados — o que cada um mostra

Toda tela/seção que lê dados trata os quatro. Aqui está o **conteúdo**; o switch em
React (`isLoading/isError/data/vazio`) é da `react-frontend-engineer`.

| Estado | O que deve conter |
|---|---|
| **Vazio** | O que é + por que está vazio + CTA da próxima ação (ver `nomear.md` §5). Nunca tabela vazia muda. |
| **Carregando** | **Skeleton** que preserva o layout final (menos "pulo" que spinner); some em poucos segundos. Nunca tela branca. |
| **Erro** | Linguagem simples + **ação de recuperação** (tentar de novo). Não engole o erro nem mostra stack. Texto → `ux-copy`. |
| **Sucesso** | Os dados renderizados; se houve uma ação, um feedback curto de conclusão (toast "Operação registrada"). |

Erros **parciais** (parte da tela falhou, ex.: cotação) não devem derrubar a tela
inteira: mostre o que dá e sinalize o pedaço degradado (ver projeto: cotação offline).

## 5. Exibição financeira

O coração de um app de investimentos — e onde usabilidade e acessibilidade se cruzam.

- **Ganho/perda por cor + sinal + ícone**, nunca só cor (WCAG 1.4.1; regra do projeto):
  `+R$ 1.234,56 ▲` em verde, `−R$ 320,00 ▼` em vermelho, com texto oculto "alta/baixa"
  para leitor de tela.
- **Contraste**: o verde/vermelho "puro" costuma reprovar em AA (4.5:1 para texto
  normal) — use tons ajustados. Auditoria detalhada → `accessibility-review`.
- **Um formato monetário único e locale-aware**: `R$ 1.234.567,89` (pt-BR: ponto de
  milhar, vírgula decimal). Não misture "R$ 1,2 mi" e "R$ 1.200.000,00" na mesma vista.
- **Números à direita, com dígitos tabulares** (largura fixa), alinhados pela vírgula —
  é o que deixa uma coluna escaneável. Mantenha as casas decimais (mostre os zeros).
- **Percentual** com sinal e o mesmo critério de cor; deixe claro o período/base
  ("no dia", "desde a compra").
- **Zero com motivo, não buraco**: quando um valor é legitimamente zero/indisponível,
  diga por quê em vez de "—" ambíguo (ver projeto: valor de mercado sem cotação).
- **Dinheiro não é float**: o valor chega preciso do backend; o front **formata**, não
  recalcula em ponto flutuante (implementação → `react-frontend-engineer`).

## 6. Tabelas densas

- Mantenha só as divisórias necessárias; deixe o espaço agrupar.
- Ações por linha aparecem **sob hover/seleção**, não permanentemente poluindo.
- Cabeçalho fixa o significado da coluna; alinhe números à direita e texto à esquerda.
- Ofereça ordenação/filtro nas colunas que o usuário realmente compara.

## Fontes
- [Refactoring UI](https://refactoringui.com/) — hierarquia, espaçamento, cor, empty states
- NN/g — [Progressive Disclosure](https://www.nngroup.com/articles/progressive-disclosure/) ·
  [Empty States](https://www.nngroup.com/articles/empty-state-interface-design/) ·
  [Skeleton Screens](https://www.nngroup.com/articles/skeleton-screens/)
- [Pencil & Paper — Data Table UX](https://www.pencilandpaper.io/articles/ux-pattern-analysis-enterprise-data-tables)
- [Carbon — Loading](https://carbondesignsystem.com/patterns/loading-pattern/) ·
  [Empty states](https://carbondesignsystem.com/patterns/empty-states-pattern/)
- WCAG 2.1 — 1.4.1 (uso de cor), 1.4.3 (contraste); auditoria → `accessibility-review`
- Implementação em React (switch de estados, `Intl.NumberFormat`, skeleton) → `react-frontend-engineer`

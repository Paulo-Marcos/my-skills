# Usabilidade e estados de UI

A engenharia que torna a UI confiável e acessível. Esta referência cobre os **ganchos de
front-end** que você é responsável por construir. Auditoria WCAG profunda → delegue a
`accessibility-review`; microcopy → `ux-copy`; estética → `frontend-design`.

## Índice
1. Os quatro estados (toda tela que lê dados)
2. Validação que previne o erro
3. Ações destrutivas
4. Ganho/perda: cor + sinal (nunca só cor)
5. Acessibilidade: o mínimo que o componente deve garantir
6. Padrão de componente por estado

## 1. Os quatro estados

Nenhuma tela que busca dados está pronta sem tratar **os quatro**:

- **Vazio** — sem dados ainda (lista sem itens, primeira visita). Mostre um empty state
  útil: o que é, por que está vazio, e a próxima ação (CTA). Não mostre tabela vazia
  muda.
- **Carregando** — skeleton ou spinner; prefira **skeleton** que preserva o layout
  (menos "pulo"). Nunca tela branca.
- **Erro** — mensagem clara + ação de recuperação (tentar de novo). Não engula o erro;
  não mostre stack. (Texto do erro → `ux-copy`.)
- **Sucesso** — os dados renderizados.

Com TanStack Query isso cai naturalmente de `isLoading`/`isError`/`data` + checagem de
vazio. Modele como **discriminated union**/switch (ver typescript.md §7) para o
compilador forçar os quatro:

```tsx
if (query.isLoading) return <Skeleton/>;
if (query.isError)   return <ErrorState onRetry={query.refetch}/>;
if (!query.data?.length) return <EmptyState/>;
return <PositionsTable rows={query.data}/>;
```

## 2. Validação que previne o erro

Projete para o usuário **não conseguir** cometer o erro, em vez de só avisar depois:
- Desabilite/oculte ações inválidas (botão submit desabilitado enquanto o form é
  inválido, com motivo acessível).
- Restrinja a entrada na origem (tipos de input adequados, máscaras, limites, selects em
  vez de texto livre quando o domínio é fechado).
- Valide no blur/submit com mensagem **ancorada ao campo** e associada via
  `aria-describedby`; foque o primeiro campo inválido.
- Schema de validação com **Zod** compartilhado com a tipagem; React Hook Form para
  forms complexos (ver state-and-data.md §7).

## 3. Ações destrutivas

Toda ação irreversível (excluir lançamento, remover ativo) **confirma antes**:
- Diálogo de confirmação que nomeia o que será afetado e a consequência.
- Botão de confirmação claramente distinto (e não como ação default/foco inicial em
  casos graves).
- Onde fizer sentido, ofereça **desfazer** (undo via toast) em vez de só confirmar — é
  mais humano e à prova de engano.
- O diálogo precisa ser acessível: foco preso, `Esc` fecha, foco volta ao gatilho,
  `role="dialog"`/`aria-modal`. (Use um primitivo headless acessível — Radix/React Aria
  — em vez de reimplementar.)

## 4. Ganho/perda: cor + sinal (nunca só cor)

Regra do projeto e de acessibilidade: **cor não pode ser o único canal** de informação
(daltonismo, WCAG 1.4.1). Para valores financeiros ganho/perda:
- Combine **cor + sinal + (idealmente) ícone/seta**: `+R$ 1.234,56 ▲` em verde,
  `−R$ 320,00 ▼` em vermelho.
- Garanta **contraste** suficiente do texto colorido (WCAG AA: 4.5:1 para texto normal).
  O verde/vermelho "puro" costuma falhar — use tons ajustados.
- Exponha o significado também a leitores de tela (ex.: texto visualmente oculto "alta"/
  "baixa", ou `aria-label`).
- **Dinheiro:** formate com `Intl.NumberFormat('pt-BR', { style: 'currency', currency:
  'BRL' })`. **Não** faça aritmética de ponto flutuante com dinheiro no front — o valor
  vem preciso do backend; o front formata/exibe.

```tsx
function Money({ cents, sign = false }: { cents: number; sign?: boolean }) {
  const value = cents / 100; // backend manda inteiro em centavos ou string já formatada
  const isUp = cents > 0, isDown = cents < 0;
  const fmt = new Intl.NumberFormat('pt-BR', { style: 'currency', currency: 'BRL' });
  return (
    <span className={isUp ? 'text-positive' : isDown ? 'text-negative' : ''}>
      {sign && isUp ? '+' : ''}{fmt.format(value)}
      {isUp ? ' ▲' : isDown ? ' ▼' : ''}
      <span className="sr-only">{isUp ? ' alta' : isDown ? ' baixa' : ''}</span>
    </span>
  );
}
```

## 5. Acessibilidade: o mínimo do componente

Você não faz a auditoria (isso é `accessibility-review`), mas constrói os ganchos sem os
quais ela falha:
- **HTML semântico** primeiro: `<button>` para ação, `<a>` para navegação, `<label>`
  ligado ao input, headings em ordem. ARIA só quando o semântico não basta.
- **Teclado:** tudo que é clicável é focável e acionável por teclado; ordem de foco
  lógica; foco visível.
- **Foco gerenciado** em modais/drawers/menus (preso dentro, devolvido ao fechar).
- **Estados comunicados** além da cor (texto/ícone/`aria-*`).
- **Imagens/ícones informativos** com alt/label; decorativos com `alt=""`.
- Use **primitivos headless acessíveis** (Radix UI, React Aria, Base UI) para
  dialog/menu/combobox em vez de recriar comportamento de acessibilidade.

## 6. Padrão de componente por estado

Encapsule o "switch de quatro estados" num wrapper reutilizável para não repetir:
```tsx
type AsyncBoundaryProps<T> = {
  query: { isLoading: boolean; isError: boolean; data?: T; refetch: () => void };
  empty?: (data: T) => boolean;
  children: (data: T) => React.ReactNode;
};
function AsyncBoundary<T>({ query, empty, children }: AsyncBoundaryProps<T>) {
  if (query.isLoading) return <Skeleton/>;
  if (query.isError)   return <ErrorState onRetry={query.refetch}/>;
  if (query.data === undefined) return <Skeleton/>;
  if (empty?.(query.data)) return <EmptyState/>;
  return <>{children(query.data)}</>;
}
```
Isso garante consistência dos quatro estados em toda a app e dá um único lugar para
ajustar o padrão.

## Fontes
- react.dev → renderização condicional; padrões de loading/Suspense
- WCAG 2.1 (1.4.1 uso de cor, 1.4.3 contraste) — auditoria detalhada via `accessibility-review`
- Primitivos: Radix UI, React Aria (Adobe), Base UI

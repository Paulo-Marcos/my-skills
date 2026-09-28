# Performance React

Otimize por **medição**, não por palpite. Com o React Compiler (GA), a memoização é em
grande parte automática — então o foco de performance moderno é **estrutura de render,
trabalho desnecessário e tamanho de bundle**, não espalhar `useMemo`.

## Índice
1. Mentalidade: medir antes
2. Re-renders: causas e correções
3. Memoização (quando ainda vale na mão)
4. Listas grandes: paginação e virtualização
5. Code-splitting e lazy loading
6. Evitar waterfalls de dados

## 1. Medir antes

- Use o **React DevTools Profiler** (e "Highlight updates") para ver o que renderiza e
  por quê. Otimize o que aparece quente, não o que você imagina.
- Não adicione `memo`/`useMemo`/`useCallback` "por garantia" — eles têm custo
  (comparações, memória, ruído) e, com o Compiler ligado, costumam ser redundantes.

## 2. Re-renders: causas comuns e correção

- **Estado alto demais na árvore** → um `setState` re-renderiza toda a subárvore.
  Correção: **colocalize** o estado mais perto de quem usa (mover um `useState` para
  baixo pode eliminar re-renders de toda uma página).
- **Context com value que muda** → todo consumidor re-renderiza. Correção: split de
  contexts, ou store com seletores (Zustand)/atoms (Jotai). Ver state-and-data.md §5.
- **Novo objeto/array/função como prop a cada render** alimentando um filho memoizado →
  quebra a memo. Com Compiler: normalmente resolvido. Sem Compiler: estabilize com
  `useMemo`/`useCallback` **só** nesse caso medido.
- **`key` por índice em lista que reordena/filtra** → React reconcilia errado, recria
  estado/efeitos. Correção: `key` = id estável do dado.
- **Componente faz trabalho caro no render** → mova para `useMemo` (cálculo) ou para
  fora do componente (constantes), ou para o servidor.

## 3. Memoização (quando ainda vale na mão)

Mesmo com Compiler, há casos legítimos de memo manual:
- Valor que precisa de **igualdade referencial estável** porque é dependência de um
  Effect ou de uma lib externa que compara por referência.
- Um cálculo comprovadamente caro num componente que renderiza muito.
- Integração com `React.memo` em fronteiras com libs de terceiros.

Sem o Compiler ligado no projeto, a memoização manual volta a ser ferramenta de primeira
linha para hotspots — mas ainda guiada pelo Profiler.

## 4. Listas grandes

- **Pagine/segmente no servidor** sempre que possível (TanStack Query tem paginação e
  infinite query). Renderizar 5.000 linhas é o problema; não renderize.
- Quando precisa exibir muitas linhas de uma vez, **virtualize** (renderize só o visível)
  com **TanStack Virtual** ou `react-window`/`react-virtuoso`. Sinais de que precisa:
  scroll travando, DOM com milhares de nós, tabela/lista longa.
- Combine: paginação por padrão + virtualização quando a página ainda for grande.
- Para tabelas ricas (ordenação/filtro/colunas), **TanStack Table** (headless) +
  virtualização.

## 5. Code-splitting e lazy loading

- **Divida por rota** com `React.lazy` + `<Suspense fallback={…}>`; o Vite faz o split
  automático no import dinâmico. Cada página vira um chunk — o usuário baixa só o que
  abre.
  ```tsx
  const PortfolioPage = lazy(() => import('@/pages/portfolio'));
  // <Suspense fallback={<PageSkeleton/>}><PortfolioPage/></Suspense>
  ```
- Faça lazy de **pesos mortos**: libs grandes usadas em poucos lugares (editor de
  gráfico, exportador de PDF), modais/painéis raramente abertos.
- Dê sempre um **fallback de carregamento** decente (skeleton), não tela branca — liga
  com os quatro estados de UI (usability-states.md).
- Cuide do bundle: evite **barrels com `export *`** que quebram tree-shaking
  (architecture.md §5); importe direto o que usa de libs grandes.

## 6. Evitar waterfalls de dados

- Fetches dependentes em sequência (A → depois B → depois C) atrasam a tela. Paralelize:
  - `useQueries` para várias queries independentes de uma vez.
  - **Prefetch** no hover/na navegação (`queryClient.prefetchQuery`) para adiantar.
  - Estruture as queries para não encadear sem necessidade.
- Mostre dados parciais assim que chegam (não bloqueie a tela inteira por uma query
  lenta); Suspense por seção ajuda.

## Checklist rápido de performance
- [ ] Perfilou antes de otimizar?
- [ ] Estado está colocalizado (não alto demais)?
- [ ] Context não carrega valor que muda rápido?
- [ ] `key` estável em todas as listas?
- [ ] Lista grande paginada/virtualizada?
- [ ] Rotas e pesos mortos com `lazy` + Suspense?
- [ ] Sem `export *` quebrando tree-shaking?
- [ ] Sem waterfalls evitáveis (usou `useQueries`/prefetch)?

## Fontes
- react.dev → Profiler, `lazy`, `Suspense`, "Render and Commit"
- TanStack Query (paginação/infinite/prefetch), TanStack Virtual, TanStack Table

# Templates / snippets

Pontos de partida prontos, alinhados às regras desta skill (Vite SPA, React 19+, TS,
feature-first). Copie e adapte — não reinvente a estrutura a cada vez. Para **testes**,
estes snippets dão o esqueleto; a condução test-first (Vitest + Testing Library + MSW,
prioridade de queries por acessibilidade, 4 estados) é da skill **`tdd-react`** — delegue
a ela.

## Índice
1. Componente de feature (com query + 4 estados)
2. Custom hook coeso
3. Hook de query (camada de API por feature)
4. Hook de mutation (com invalidação)
5. Query keys factory
6. Esqueleto de teste

## 1. Componente de feature

```tsx
// features/portfolio/components/positions-table.tsx
import { usePositions } from '../api/use-positions';
import { Skeleton } from '@/components/skeleton';
import { ErrorState } from '@/components/error-state';
import { EmptyState } from '@/components/empty-state';

type PositionsTableProps = { accountId: string };

export function PositionsTable({ accountId }: PositionsTableProps) {
  const positions = usePositions(accountId);

  if (positions.isLoading) return <Skeleton rows={6} />;
  if (positions.isError)
    return <ErrorState message="Não foi possível carregar as posições." onRetry={positions.refetch} />;
  if (!positions.data?.length)
    return <EmptyState title="Sem posições ainda" action="Registrar primeira compra" />;

  return (
    <table>
      <tbody>
        {positions.data.map((p) => (
          <tr key={p.id}>
            <td>{p.ticker}</td>
            <td>{p.quantity}</td>
            {/* ganho/perda por cor + sinal: ver usability-states.md */}
          </tr>
        ))}
      </tbody>
    </table>
  );
}
```

## 2. Custom hook coeso

```tsx
// features/portfolio/hooks/use-portfolio-filters.ts
import { useQueryState, parseAsStringEnum } from 'nuqs'; // filtros que pertencem à URL

export function usePortfolioFilters() {
  const [sort, setSort] = useQueryState('sort', parseAsStringEnum(['ticker', 'pnl']).withDefault('ticker'));
  const [onlyOpen, setOnlyOpen] = useQueryState('open', { defaultValue: false, parse: (v) => v === 'true' });
  return { sort, setSort, onlyOpen, setOnlyOpen };
}
```
Princípio: o hook tem **uma** responsabilidade, retorna dados + handlers, esconde o
mecanismo (aqui, sincronizar filtros com a URL).

## 3. Hook de query

```tsx
// features/portfolio/api/use-positions.ts
import { useQuery } from '@tanstack/react-query';
import { apiClient } from '@/services/api-client';
import { positionKeys } from './query-keys';
import type { Position } from '../types';

const getPositions = (accountId: string) =>
  apiClient.get<Position[]>(`/accounts/${accountId}/positions`);

export function usePositions(accountId: string) {
  return useQuery({
    queryKey: positionKeys.list(accountId),
    queryFn: () => getPositions(accountId),
    staleTime: 30_000,
  });
}
```

## 4. Hook de mutation (com invalidação)

```tsx
// features/portfolio/api/use-create-trade.ts
import { useMutation, useQueryClient } from '@tanstack/react-query';
import { apiClient } from '@/services/api-client';
import { positionKeys } from './query-keys';
import type { NewTrade, Trade } from '../types';

export function useCreateTrade() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (body: NewTrade) => apiClient.post<Trade>('/trades', body),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: positionKeys.all }); // leituras afetadas refetcham
    },
  });
}
```

## 5. Query keys factory

```ts
// features/portfolio/api/query-keys.ts
export const positionKeys = {
  all: ['positions'] as const,
  list: (accountId: string) => [...positionKeys.all, 'list', accountId] as const,
  detail: (id: string) => [...positionKeys.all, 'detail', id] as const,
};
```
Centralizar as keys evita strings soltas e torna a invalidação previsível.

## 6. Esqueleto de teste

```tsx
// features/portfolio/components/positions-table.test.tsx
import { render, screen } from '@testing-library/react';
import { PositionsTable } from './positions-table';
// Para profundidade (MSW, QueryClient wrapper, 4 estados, cor+sinal), use a skill tdd-react.

test('mostra estado vazio quando não há posições', async () => {
  // arrange: mock da rede retornando [] (via MSW) e wrapper com QueryClient
  render(<PositionsTable accountId="acc-1" />);
  // assert pelo que o usuário vê (papel/texto acessível), não por classe CSS
  expect(await screen.findByText(/sem posições ainda/i)).toBeInTheDocument();
});
```

## Convenções aplicadas nestes templates
- Imports por alias (`@/…`) para shared; imports **relativos curtos** dentro da feature.
- Feature não importa de outra feature; componha em `pages`/`app`.
- Server state via TanStack Query; nada de fetch manual em `useEffect`.
- Estado de URL via `nuqs`/`useSearchParams`, não `useState`.
- Sem `React.FC`; props com `type`; eventos por tipagem contextual.
- Dinheiro formatado, nunca float aritmético no front.

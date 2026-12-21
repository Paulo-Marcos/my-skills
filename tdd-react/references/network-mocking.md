# Mock de rede — MSW (padrão) vs `vi.mock`

Aprofundamento da seção 6 do SKILL.md. A maior parte de um dashboard busca dados da
API (`services/`). Como você mocka isso decide o quão realista — e resistente a
refatoração — o teste é.

## Índice
- [Quando MSW, quando `vi.mock`](#quando-msw-quando-vimock)
- [Setup do MSW (server + lifecycle)](#setup-do-msw-server--lifecycle)
- [Teste de dado assíncrono nos 4 estados](#teste-de-dado-assíncrono-nos-4-estados)
- [O caso barato com `vi.mock`](#o-caso-barato-com-vimock)

## Quando MSW, quando `vi.mock`

| Use **MSW** quando… | Use **`vi.mock`** quando… |
|---|---|
| o componente realmente faz `fetch`/usa o client HTTP | você isola uma única função de `services/` |
| quer exercitar o caminho real (loading→sucesso/erro) | levantar MSW não compensa para o caso |
| os mesmos handlers servem a vários testes/Storybook | o teste é de uma unidade sem HTTP real |

Trade-off: `vi.mock` acopla o teste ao **contorno do módulo** (quebra se você
renomear/mover a função); MSW mantém o teste no **contorno da rede** (sobrevive a
refatorações internas do client). Por isso MSW é o padrão para fluxos de dados.

## Setup do MSW (server + lifecycle)

```ts
// src/test/msw/handlers.ts
import { http, HttpResponse } from 'msw';

export const handlers = [
  http.get('/api/portfolio', () =>
    HttpResponse.json([
      { ticker: 'PETR4', position: 100, marketValue: 2_000.0 },
    ]),
  ),
];
```

```ts
// src/test/msw/server.ts
import { setupServer } from 'msw/node';
import { handlers } from './handlers';

export const server = setupServer(...handlers);
```

```ts
// em src/setupTests.ts
import { beforeAll, afterEach, afterAll } from 'vitest';
import { server } from './test/msw/server';

beforeAll(() => server.listen({ onUnhandledRequest: 'error' })); // pega URL não-mockada
afterEach(() => server.resetHandlers());                          // desfaz overrides por teste
afterAll(() => server.close());
```

## Teste de dado assíncrono nos 4 estados

```tsx
import { render, screen } from '@testing-library/react';
import { http, HttpResponse } from 'msw';
import { describe, it, expect } from 'vitest';
import { server } from '../test/msw/server';
import { PortfolioPage } from './PortfolioPage';

describe('PortfolioPage', () => {
  it('shows a loading state then the resolved positions (success)', async () => {
    render(<PortfolioPage />);

    expect(screen.getByRole('status', { name: /carregando/i })).toBeInTheDocument();
    expect(await screen.findByRole('row', { name: /petr4/i })).toBeInTheDocument();
  });

  it('shows an error state when the API fails', async () => {
    server.use(http.get('/api/portfolio', () => new HttpResponse(null, { status: 500 })));
    render(<PortfolioPage />);

    expect(await screen.findByRole('alert')).toHaveTextContent(/não foi possível/i);
  });

  it('shows the empty state when there are no positions', async () => {
    server.use(http.get('/api/portfolio', () => HttpResponse.json([])));
    render(<PortfolioPage />);

    expect(await screen.findByText(/nenhum ativo/i)).toBeInTheDocument();
  });
});
```

## O caso barato com `vi.mock`

```tsx
import { render, screen } from '@testing-library/react';
import { describe, it, expect, vi } from 'vitest';
import { AssetName } from './AssetName';
import * as catalog from '../services/catalog';

vi.mock('../services/catalog'); // auto-mock do módulo

describe('AssetName', () => {
  it('renders the resolved company name', async () => {
    vi.mocked(catalog.getAssetName).mockResolvedValue('Petrobras PN');
    render(<AssetName ticker="PETR4" />);

    expect(await screen.findByText('Petrobras PN')).toBeInTheDocument();
  });
});
```

> Coloque `vi.mock` no topo do arquivo (é içado). Use `vi.mocked(...)` para tipar o
> mock. Limpe entre testes com `vi.restoreAllMocks()` em `afterEach` se necessário.

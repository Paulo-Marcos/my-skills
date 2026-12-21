# Templates de teste — frontend (Vitest + React Testing Library + user-event)

Copie e adapte. Testam comportamento observável; consultam por acessibilidade;
nunca asseram CSS. Código em inglês; copy/labels no idioma da UI (aqui, português).

## Índice
- [1. `vitest.config.ts` (bloco de teste)](#1-vitestconfigts-bloco-de-teste)
- [2. `src/setupTests.ts`](#2-srcsetupteststs)
- [3. Teste de componente (interação)](#3-teste-de-componente-interação)
- [4. Formulário com validação (previne erro)](#4-formulário-com-validação-previne-erro)
- [5. Dinheiro/percentual — sinal + valor, sem CSS](#5-dinheiropercentual--sinal--valor-sem-css)
- [6. Hook customizado (`renderHook`)](#6-hook-customizado-renderhook)

## 1. `vitest.config.ts` (bloco de teste)

```ts
import { defineConfig } from 'vitest/config';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  test: {
    environment: 'jsdom',           // DOM no Node (ou 'happy-dom', mais rápido)
    globals: true,                  // describe/it/expect sem import
    setupFiles: './src/setupTests.ts',
    css: true,                      // se componentes importam CSS
    coverage: { provider: 'v8', reporter: ['text', 'html', 'lcov'] },
  },
});
```

## 2. `src/setupTests.ts`

```ts
import '@testing-library/jest-dom/vitest'; // matchers: toBeInTheDocument, toHaveTextContent...
import { afterEach } from 'vitest';
import { cleanup } from '@testing-library/react';

afterEach(() => cleanup());

// Fixe o locale para formatação determinística (R$, %, separadores) no CI.
process.env.TZ = 'America/Sao_Paulo';

// Polyfills comuns de jsdom, se a UI usar:
// window.matchMedia = window.matchMedia ?? (() => ({ matches: false, addEventListener() {}, removeEventListener() {} } as any));
```

> Se for usar MSW, adicione o lifecycle do servidor aqui — ver
> [network-mocking.md](network-mocking.md).

## 3. Teste de componente (interação)

```tsx
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi } from 'vitest';
import { OperationForm } from './OperationForm';

describe('OperationForm', () => {
  it('submits the parsed payload when the user fills a valid buy', async () => {
    const user = userEvent.setup();
    const onSubmit = vi.fn();
    render(<OperationForm onSubmit={onSubmit} />);

    await user.selectOptions(screen.getByRole('combobox', { name: /tipo/i }), 'Compra');
    await user.type(screen.getByLabelText(/ticker/i), 'PETR4');
    await user.type(screen.getByLabelText(/quantidade/i), '100');
    await user.type(screen.getByLabelText(/valor bruto/i), '1000,00');
    await user.click(screen.getByRole('button', { name: /salvar/i }));

    // Assere o CONTRATO: payload certo — não como o componente guarda estado.
    expect(onSubmit).toHaveBeenCalledWith(
      expect.objectContaining({ type: 'Compra', ticker: 'PETR4', quantity: 100 }),
    );
  });
});
```

## 4. Formulário com validação (previne erro)

```tsx
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { describe, it, expect, vi } from 'vitest';
import { OperationForm } from './OperationForm';

describe('OperationForm — validação', () => {
  it('blocks submit and shows an alert when quantity is missing', async () => {
    const user = userEvent.setup();
    const onSubmit = vi.fn();
    render(<OperationForm onSubmit={onSubmit} />);

    await user.click(screen.getByRole('button', { name: /salvar/i }));

    // erro acessível via role="alert" (verifica a11y de quebra)
    const alert = await screen.findByRole('alert');
    expect(alert).toHaveTextContent(/quantidade.*obrigat/i);
    expect(onSubmit).not.toHaveBeenCalled();
  });

  it('clears the alert once the user fixes the field', async () => {
    const user = userEvent.setup();
    render(<OperationForm onSubmit={vi.fn()} />);
    await user.click(screen.getByRole('button', { name: /salvar/i }));
    expect(await screen.findByRole('alert')).toBeInTheDocument();

    await user.type(screen.getByLabelText(/quantidade/i), '100');

    expect(screen.queryByRole('alert')).not.toBeInTheDocument();
  });

  it('rejects a future date (RN-xx)', async () => {
    const user = userEvent.setup();
    render(<OperationForm onSubmit={vi.fn()} />);

    await user.type(screen.getByLabelText(/data/i), '2999-01-01');
    await user.click(screen.getByRole('button', { name: /salvar/i }));

    expect(await screen.findByRole('alert')).toHaveTextContent(/futur/i);
  });
});
```

## 5. Dinheiro/percentual — sinal + valor, sem CSS

```tsx
import { render, screen } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import { VariationBadge } from './VariationBadge';

describe('VariationBadge', () => {
  it('shows a gain with "+" and an accessible up-trend, never relying on color', () => {
    render(<VariationBadge percent={2.3} />);

    // sinal não-dependente de cor: papel/nome acessível (WCAG "uso de cor")
    const badge = screen.getByRole('status', { name: /alta/i });
    // \s tolera o espaço não-quebrável (U+00A0 / U+202F) do Intl.NumberFormat
    expect(badge).toHaveTextContent(/\+\s*2,30\s*%/);
  });

  it('shows a loss with "-" and an accessible down-trend', () => {
    render(<VariationBadge percent={-1.8} />);

    const badge = screen.getByRole('status', { name: /baixa/i });
    expect(badge).toHaveTextContent(/-\s*1,80\s*%/);
  });

  it('shows the empty state when there is no quote (fallback)', () => {
    render(<VariationBadge percent={null} />);

    expect(screen.getByText(/sem cotação/i)).toBeInTheDocument();
  });
});
```

> Nunca asseri `style`/`className` (`toHaveStyle({ color: 'green' })`). Cor sozinha
> não é acessível; teste o **significado** (sinal, `aria-label`, `data-trend`).

## 6. Hook customizado (`renderHook`)

Para um hook de lógica (ex.: `useOperationForm`), teste a API que ele expõe, não o
interno. Mas prefira testar via o componente que o usa quando possível (mais
parecido com o uso real).

```tsx
import { renderHook, act } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import { usePortfolioTotals } from './usePortfolioTotals';

describe('usePortfolioTotals', () => {
  it('sums market value across positions', () => {
    const { result } = renderHook(() => usePortfolioTotals([
      { ticker: 'PETR4', marketValue: 2_000 },
      { ticker: 'VALE3', marketValue: 1_500 },
    ]));

    expect(result.current.total).toBe(3_500);
  });
});
```

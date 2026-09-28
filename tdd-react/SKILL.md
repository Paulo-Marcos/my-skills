---
name: tdd-react
paths:
  - "frontend/**/*.tsx"
  - "frontend/**/*.test.tsx"
  - "frontend/**/*.spec.tsx"
description: >-
  Dirige implementação test-first (TDD red-green-refactor) no frontend React +
  TypeScript (Vite) do projeto Controle de Investimentos. Escreve o teste de
  comportamento que FALHA antes do componente/hook, testando o que o usuário vê e
  faz (não estado interno nem CSS), com Vitest + React Testing Library +
  user-event. Aplica a prioridade de queries por acessibilidade (getByRole em
  primeiro, getByTestId como último recurso), cobre os 4 estados (vazio/carregando/
  erro/sucesso), valida formulários que previnem erro, mocka rede com MSW e testa
  dinheiro/percentual por cor+sinal sem assertar CSS. Use SEMPRE que for implementar
  ou alterar um componente, hook, formulário, tela, card de carteira ou dashboard no
  frontend React deste projeto — mesmo que o usuário não diga "TDD" ou "teste" — e
  quando pedirem "escreva o teste antes", "cubra esse componente", "teste esse
  formulário", "garanta os estados de loading/erro", "testar o fetch" ou "teste de
  acessibilidade do componente". NÃO use para testes de backend .NET/C# (use
  tdd-dotnet).
---

# tdd-react — TDD no frontend React/TS (Controle de Investimentos)

Esta skill **conduz** a implementação test-first na UI. Ela decide o que testar
primeiro (o comportamento que o usuário observa), como consultar o DOM (por
acessibilidade), e produz o teste que falha **antes** do componente. Princípio
guia da Testing Library, que rege cada decisão:

> *Quanto mais seus testes se parecem com a forma como o software é usado, mais
> confiança eles dão.* (Kent C. Dodds)

E a filosofia de quantidade — o **Testing Trophy**: *escreva testes; não muitos;
na maioria de integração* (componentes reais conectados, não unidades isoladas).

## Quando usar
Implementar/alterar: componente, hook, formulário com validação, tela (carteira,
dashboard), card de ativo, badge de ganho/perda, estados de lista, integração com a
API via `services/`. Também quando pedirem cobertura, "teste antes", testar os 4
estados, validação, fetch, ou acessibilidade do componente.

## Quando NÃO usar
Backend .NET/C# → **tdd-dotnet**. Arquitetura/estado/data-fetching de React (decidir
Context vs Zustand, estrutura feature-first, re-renders) → **react-frontend-engineer**.
Estética visual → **frontend-design**. Auditoria WCAG completa de um design →
**accessibility-review**. Microcopy → **ux-copy**.

---

## 1. O ciclo na UI: RED → GREEN → REFACTOR

Um teste de cada vez, comportamento primeiro:

1. **RED.** Escreva **um** teste que renderiza o componente com props/ações e
   assere a **saída observável pelo usuário** (texto, papel acessível, presença).
   Veja-o falhar (`npx vitest run`). O componente ainda não faz aquilo.
2. **GREEN.** Implemente o mínimo do componente para passar.
3. **REFACTOR** no verde: extraia/renomeie sem mudar comportamento; rode de novo.

**Teste o contrato, não a implementação:**

| Teste (✅ comportamento) | Nunca teste (❌ detalhe de implementação) |
|---|---|
| texto/valor que o usuário vê | estado interno (`useState`), internals de hook |
| papéis e nomes acessíveis (role/label) | nomes de classe CSS / estilos inline |
| efeito de uma ação (clicar, digitar) | estrutura/aninhamento do DOM |
| chamada ao callback **com o payload certo** | contagem de chamadas como prova de comportamento |
| os 4 estados (vazio/carregando/erro/sucesso) | snapshot bruto de markup |

Por quê: detalhes de implementação quebram o teste numa refatoração sem pegar bug
real (falso positivo) e não dão confiança. Papéis acessíveis, ao contrário, são o
contrato real com o usuário.

```bash
npx vitest                       # watch mode
npx vitest run                   # uma passada (CI)
npx vitest run src/features/wallet   # um alvo
npx vitest run --coverage        # cobertura (v8) — consequência, não meta
```

## 2. A regra que rege tudo: consulte por acessibilidade

Use esta escada de queries, **de cima para baixo**. Chegar ao `getByTestId` é
sinal de problema de **acessibilidade**, não limitação do teste (e o projeto exige
WCAG AA) — então o teste vira um forçador de a11y.

1. **Acessível a todos:** `getByRole` (preferido, com a opção `name`) →
   `getByLabelText` (campos de formulário) → `getByPlaceholderText` → `getByText`
   (conteúdo não interativo) → `getByDisplayValue`.
2. **Semântico:** `getByAltText` → `getByTitle`.
3. **Último recurso:** `getByTestId` — só quando o texto é dinâmico e nada acima
   serve.

Variantes — escolha pela intenção:
- `getBy*` → o elemento **existe agora** (lança se 0 ou >1). Para asserir presença.
- `queryBy*` → **só** para asserir ausência: `expect(queryBy...).not.toBeInTheDocument()`.
- `findBy*` → **assíncrono** (espera até ~1s). Para algo que aparece após fetch/estado.
  Prefira `findBy` a `waitFor(() => getBy...)`.

## 3. Interação: `user-event`, não `fireEvent`

`userEvent` simula a sequência real (foco, keydown/up, input). Em v14, **tudo é
assíncrono** e precisa de `await`, e você chama `userEvent.setup()` uma vez no
início do teste. Reserve `fireEvent` para eventos de baixo nível que o `userEvent`
não expressa (ex.: `scroll`).

```tsx
const user = userEvent.setup();
await user.type(screen.getByLabelText(/quantidade/i), '100');
await user.click(screen.getByRole('button', { name: /salvar/i }));
```

## 4. Checklist ❌→✅ (erros comuns — Kent C. Dodds)

- Use `screen.*`; **não** desestruture queries do `render()`.
- **Não** envolva `render`/`userEvent`/`fireEvent` em `act()` — já são. Um aviso de
  `act` significa async real a aguardar (`findBy`/`waitFor`), não algo a silenciar.
- `waitFor`: callback com **uma** asserção, **sem** efeitos colaterais (faça o
  clique/digitação antes); nunca callback vazio. Prefira `findBy` para esperar um
  elemento aparecer.
- `query*` **só** para `.not.toBeInTheDocument()`; nunca `expect(queryBy...).toBeInTheDocument()`.
- Não chame `cleanup` manualmente (é automático). Não adicione `role`/`aria-*`/
  `data-testid` que o HTML semântico já dá.

## 5. UI financeira: estados, validação e dinheiro

- **Os 4 estados, cada um com teste:** *vazio* (dados vazios → copy de estado
  vazio), *carregando* (afford. de loading, ex. `findByRole('status')` ou texto
  "Carregando"), *erro* (mock rejeita → UI de erro), *sucesso* (conteúdo resolvido).
- **Validação que previne erro:** erro de campo carrega `role="alert"`. Assere com
  `await screen.findByRole('alert')` + `toHaveTextContent(/obrigatório/i)`; e o
  desaparecimento com `queryByRole('alert')` → `not.toBeInTheDocument()`. Isso
  também verifica a11y.
- **Dinheiro/percentual:** assere o **texto formatado que o usuário vê** (`R$
  1.234,56`, `+2,30%`) e o **sinal** — nunca o CSS/cor. Para ganho/perda, não
  assere a cor (hex); assere um sinal **não-dependente de cor** (o `+`/`-` no texto,
  um `aria-label`/texto visualmente-oculto "alta"/"baixa", ou `data-trend="up"`).
  Teste o **significado**, não o estilo.
- ⚠️ **Gotcha do espaço não-quebrável:** `Intl.NumberFormat` emite NBSP (U+00A0) e,
  em ICU novo, narrow-NBSP (U+202F) entre símbolo/dígitos e antes do `%`. Um
  `toHaveTextContent('R$ 1.234,56')` com espaço comum **falha**. Use regex com `\s`
  ou normalize o espaço. **Fixe o locale `pt-BR`** nos testes para formatação
  determinística no CI.

## 6. Rede: MSW-first, `vi.mock` no caso barato

- **Padrão = MSW** (Mock Service Worker) para qualquer coisa que faz fetch. Ele
  intercepta na camada de rede, então o código real de fetch do componente roda sem
  mudança, e os mesmos handlers servem a testes, Storybook e e2e. Override por teste
  com `server.use(...)` para o caso de erro.
- **`vi.mock`** para o caso barato: mockar uma única função de módulo de `services/`
  quando levantar MSW não compensa (unidade isolada). Trade-off: `vi.mock` acopla ao
  contorno do módulo; MSW mantém o teste no contorno realista da rede.

Setup e receitas em [references/network-mocking.md](references/network-mocking.md).

## 7. Exemplo mínimo (component test — o padrão a imitar)

```tsx
import { render, screen } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import { ProfitBadge } from './ProfitBadge';

describe('ProfitBadge', () => {
  // Ganho: usuário vê o valor com sinal "+"; leitor de tela ouve "alta".
  it('renders a gain with a plus sign and an accessible "alta" label', () => {
    render(<ProfitBadge amount={195.1} />);

    const badge = screen.getByRole('status', { name: /alta/i }); // sinal não-visual
    expect(badge).toHaveTextContent(/\+\s*R\$\s*195,10/);        // \s tolera o NBSP
  });
});
```

RED primeiro (o `ProfitBadge` ainda não existe / não expõe o papel/sinal → falha),
depois o mínimo para o verde, depois refatore. Templates completos
(setup, vitest.config, formulário com validação, async com MSW, formatação de
dinheiro) em [references/templates.md](references/templates.md).

## Onde aprofundar (references — leia sob demanda)

- [references/queries-and-antipatterns.md](references/queries-and-antipatterns.md) —
  a escada de queries completa, a tabela de variantes, e a lista ❌→✅ do Kent
  expandida, com o enquadramento de acessibilidade.
- [references/templates.md](references/templates.md) — `setupTests.ts`,
  `vitest.config.ts`, teste de componente, teste de formulário com validação, e
  teste de formatação de dinheiro/percentual com o gotcha do NBSP.
- [references/network-mocking.md](references/network-mocking.md) — MSW (server,
  lifecycle, override por teste) vs `vi.mock`, e o teste de dado assíncrono nos 4
  estados.

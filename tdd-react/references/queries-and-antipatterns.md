# Queries por acessibilidade + anti-padrões

Aprofundamento da seção 2 e 4 do SKILL.md. A escolha de query é a decisão mais
frequente num teste de UI — acertá-la dá testes resistentes a refatoração e que
verificam acessibilidade de graça.

## Índice
- [A escada completa de queries](#a-escada-completa-de-queries)
- [Variantes: get / query / find / all](#variantes-get--query--find--all)
- [`getByRole` na prática (papéis e nome acessível)](#getbyrole-na-prática-papéis-e-nome-acessível)
- [Lista ❌→✅ expandida (Kent C. Dodds)](#lista--expandida-kent-c-dodds)

## A escada completa de queries

Da Testing Library — use de cima para baixo; pare no primeiro que serve.

| Prioridade | Query | Quando |
|---|---|---|
| 1 | **`getByRole`** | quase tudo: botões, links, headings, inputs (com `name`) |
| 2 | `getByLabelText` | campos de formulário (o jeito que o usuário acha o campo) |
| 3 | `getByPlaceholderText` | quando não há label (placeholder não substitui label!) |
| 4 | `getByText` | conteúdo não interativo (parágrafos, divs, spans) |
| 5 | `getByDisplayValue` | valor atual de um input preenchido |
| 6 | `getByAltText` | `img`, `area`, `input type=image` |
| 7 | `getByTitle` | elementos com atributo `title` |
| 8 | `getByTestId` | **último recurso**: texto dinâmico e nada acima serve |

Por que `getByTestId` é cheiro: se o elemento não tem papel/nome acessível para ser
encontrado, um leitor de tela também não o encontra. Em vez de adicionar
`data-testid`, conserte a semântica (use `<button>`, associe `<label htmlFor>`,
adicione `aria-label`). O teste passa **e** a UI fica acessível (WCAG AA do projeto).

## Variantes: get / query / find / all

| Variante | Retorno se não acha | 0 elementos | Uso |
|---|---|---|---|
| `getBy*` | lança | erro | asserir presença de **1** elemento agora |
| `queryBy*` | `null` | `null` | **só** asserir ausência (`.not.toBeInTheDocument()`) |
| `findBy*` | Promise rejeitada | espera ~1s e lança | elemento que aparece após async |
| `getAllBy*` / `queryAllBy*` / `findAllBy*` | — | lista | múltiplos (itens de lista) |

Regras:
- Esperando algo aparecer? `await screen.findByText(...)` — não `waitFor(() => getBy...)`.
- Provando que sumiu? `expect(screen.queryByRole('alert')).not.toBeInTheDocument()`.
- `expect(queryBy...).toBeInTheDocument()` é **sempre** um erro de uso — use `getBy`.

## `getByRole` na prática (papéis e nome acessível)

```tsx
screen.getByRole('button', { name: /salvar/i });      // <button>Salvar</button>
screen.getByRole('textbox', { name: /quantidade/i }); // input + <label>Quantidade</label>
screen.getByRole('heading', { level: 1, name: /carteira/i });
screen.getByRole('alert');                             // erro de validação / aviso
screen.getByRole('status');                            // região de status/loading polido
screen.getByRole('table');                             // tabela de operações
```

O *nome acessível* vem de: conteúdo de texto, `aria-label`, `aria-labelledby`, ou
`<label>` associado. Se `getByRole(..., { name })` não acha, quase sempre falta
semântica — corrija no componente, não troque por `getByTestId`.

Dica: `screen.logTestingPlaygroundURL()` ou `screen.debug()` mostram os papéis
disponíveis quando estiver em dúvida.

## Lista ❌→✅ expandida (Kent C. Dodds)

```tsx
// ❌ desestruturar queries do render
const { getByRole } = render(<Form />);
// ✅ usar screen (independe do container; menos acoplado)
render(<Form />);
screen.getByRole('button', { name: /salvar/i });

// ❌ envolver em act() para silenciar aviso
act(() => { render(<Async />); });
// ✅ aguardar o async real
render(<Async />);
expect(await screen.findByText(/pronto/i)).toBeInTheDocument();

// ❌ várias asserções / efeitos dentro de waitFor
await waitFor(() => {
  fireEvent.click(button);
  expect(a).toBeInTheDocument();
  expect(b).toBeInTheDocument();
});
// ✅ ação fora; uma asserção dentro; ou findBy
await user.click(button);
expect(await screen.findByText(/sucesso/i)).toBeInTheDocument();

// ❌ query para presença
expect(screen.queryByRole('alert')).toBeInTheDocument();
// ✅ get para presença, query para ausência
expect(screen.getByRole('alert')).toBeInTheDocument();
expect(screen.queryByRole('alert')).not.toBeInTheDocument();

// ❌ fireEvent para interação do usuário
fireEvent.change(input, { target: { value: '100' } });
// ✅ user-event (sequência realista)
await user.type(input, '100');
```

Fontes: <https://kentcdodds.com/blog/common-mistakes-with-react-testing-library>,
<https://testing-library.com/docs/queries/about/>.

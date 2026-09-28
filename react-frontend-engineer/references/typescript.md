# TypeScript em React

Convenções de tipagem que mantêm componentes legíveis e seguros. Baseado no
React TypeScript Cheatsheet (typescript-cheatsheets/react).

## Índice
1. Props
2. Children
3. Estender props nativas de HTML
4. Hooks
5. Eventos
6. Componentes genéricos
7. Discriminated unions (estados ilegais irrepresentáveis)

## 1. Props

- Prefira **`type`** a `interface` para props/estado de componente (mais restrito e
  consistente). Reserve `interface` para APIs públicas/extensíveis de lib.
- **Não use `React.FC` / `React.FunctionComponent`.** Tipe as props direto e deixe o
  retorno inferir:
  ```tsx
  type ButtonProps = { variant: 'primary' | 'ghost'; onClick: () => void };
  function Button({ variant, onClick }: ButtonProps) { /* ... */ }
  ```
  (`React.FC` traz `children` implícito indesejado e atrapalha genéricos.)

## 2. Children

Tipe `children` como **`React.ReactNode`** (aceita tudo que é renderizável — string,
número, elemento, array, null). É mais amplo e correto que `JSX.Element`.
```tsx
type CardProps = { title: string; children: React.ReactNode };
```

## 3. Estender props nativas de HTML

Não liste atributos à mão. Componha com `ComponentPropsWithoutRef` (ou `…WithRef`):
```tsx
type ButtonProps = React.ComponentPropsWithoutRef<'button'> & {
  variant: 'primary' | 'ghost';
};
function Button({ variant, ...rest }: ButtonProps) {
  return <button className={variant} {...rest} />;
}
```
Assim o componente aceita `onClick`, `disabled`, `aria-*`, `type` etc. de graça e
type-safe. No React 19, `ref` é prop normal — use `ComponentPropsWithRef` quando expor
ref.

## 4. Hooks

- **`useState`**: deixe inferir para valores simples; anote o genérico para
  nullable/union:
  ```tsx
  const [user, setUser] = useState<User | null>(null);
  const [status, setStatus] = useState<'idle' | 'loading' | 'error'>('idle');
  ```
- **`useRef`**: `useRef<HTMLInputElement>(null)` para DOM; `useRef<number | null>(null)`
  para ids de timer.
- **`useReducer`**: tipe as actions como **discriminated union** e anote o retorno do
  reducer (ver §7).
- **Custom hooks**: anote o retorno (ou use `as const` para tuplas) para o consumidor ter
  tipos estáveis:
  ```tsx
  function useToggle(initial = false) {
    const [on, setOn] = useState(initial);
    const toggle = useCallback(() => setOn(o => !o), []);
    return [on, toggle] as const;   // tupla tipada [boolean, () => void]
  }
  ```

## 5. Eventos

- Handler standalone: use o tipo do handler — `React.ChangeEventHandler<HTMLInputElement>`,
  `React.MouseEventHandler<HTMLButtonElement>`, `React.FormEventHandler<HTMLFormElement>`.
- Handler inline: **confie na tipagem contextual** — o evento é inferido, não
  super-anote:
  ```tsx
  <input onChange={(e) => setName(e.target.value)} />   // e: ChangeEvent<HTMLInputElement>
  <form onSubmit={(e) => { e.preventDefault(); /* ... */ }} />
  ```

## 6. Componentes genéricos

Para componentes reutilizáveis sobre um tipo de dado (tabela, select, lista):
```tsx
type ListProps<T> = {
  items: T[];
  renderItem: (item: T) => React.ReactNode;
  getKey: (item: T) => string;
};
function List<T>({ items, renderItem, getKey }: ListProps<T>) {
  return <ul>{items.map(it => <li key={getKey(it)}>{renderItem(it)}</li>)}</ul>;
}
```

## 7. Discriminated unions — torne estados ilegais irrepresentáveis

Em vez de vários booleans soltos que permitem combinações impossíveis
(`isLoading && data && error`), modele o estado como união discriminada por uma tag:
```tsx
type RemoteData<T> =
  | { status: 'idle' }
  | { status: 'loading' }
  | { status: 'success'; data: T }
  | { status: 'error'; error: string };

function render(state: RemoteData<Position[]>) {
  switch (state.status) {
    case 'idle':
    case 'loading': return <Spinner/>;
    case 'error':   return <ErrorState message={state.error}/>;
    case 'success': return <Table rows={state.data}/>;   // data só existe aqui
  }
}
```
O compilador garante que você trate cada estado e só acessa `data` quando ele existe —
exatamente os quatro estados de UI (usability-states.md) virando tipos. (Na prática,
TanStack Query já entrega esse shape via `isLoading/isError/data`.)

## Fontes
- typescript-cheatsheets/react (props, children, hooks, events, HOC/genéricos)
- react.dev → "TypeScript" (usage with hooks/components)

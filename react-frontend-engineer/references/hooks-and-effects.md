# Hooks e Effects

Onde a maioria dos bugs e dos re-renders de React nasce. Regra-mãe: **um Effect só se
justifica para sincronizar com um sistema externo.** Quase todo outro uso é erro.

## Índice
1. Rules of Hooks (e por quê)
2. Catálogo "You Might Not Need an Effect"
3. Quando o Effect é legítimo (e como escrevê-lo)
4. Escape hatches: useRef, useLayoutEffect, useSyncExternalStore
5. Custom hooks coesos
6. Pureza no render

## 1. Rules of Hooks

- Chame hooks **só no topo** do componente/custom hook. Nunca em condições, loops,
  funções aninhadas ou depois de um `return`. (Exceção: `use()` do React 19 pode ser
  chamado condicionalmente — ver react19-and-compiler.md.)
- Chame hooks **só de funções React** (componentes ou outros hooks), nunca de funções JS
  comuns.
- **Por quê:** React identifica cada hook pela **ordem de chamada** entre renders. Mudar
  a ordem (via condição) embaralha qual estado pertence a qual hook.
- **Enforcement:** `eslint-plugin-react-hooks` (hoje já inclui as regras do React
  Compiler). Não desative `react-hooks/exhaustive-deps` para "calar" o lint — conserte a
  causa.

## 2. Catálogo "You Might Not Need an Effect"

Para cada caso: o cheiro, por que dói, e a correção.

### Estado derivado
```tsx
// ❌ duplica estado e dessincroniza
const [fullName, setFullName] = useState('');
useEffect(() => { setFullName(first + ' ' + last); }, [first, last]);

// ✅ calcule no render
const fullName = first + ' ' + last;
```
Se for um dado computável de props/state, **não é estado** — é uma expressão.

### Cálculo caro
```tsx
// ✅ memo só do cálculo, sem Effect
const visible = useMemo(() => filterExpensive(items, query), [items, query]);
```
(Com React Compiler ligado, frequentemente nem o `useMemo` é preciso — ver
react19-and-compiler.md. Mas isto é melhor que state+Effect de qualquer forma.)

### Resetar todo o estado quando um prop muda
```tsx
// ❌ Effect que zera vários estados quando userId muda
// ✅ remonte o componente com key
<Profile key={userId} userId={userId} />
```
`key` diferente = instância nova = estado fresco. Mais simples e sem bug de "um render
com estado velho".

### Ajustar parte do estado quando um prop muda
```tsx
// ✅ se der, derive. Se não, ajuste DURANTE o render com guarda de prev:
function List({ items }) {
  const [prevItems, setPrevItems] = useState(items);
  const [selection, setSelection] = useState(null);
  if (items !== prevItems) {        // roda no render, antes do paint
    setPrevItems(items);
    setSelection(null);
  }
  // ...
}
```
Isto é melhor que um Effect porque o React reinicia o render imediatamente, sem flash.

### Lógica que pertence a um evento
```tsx
// ❌ POST disparado por Effect ao ver mudança de estado
useEffect(() => { if (submitted) post(data); }, [submitted]);

// ✅ no event handler que causou a ação
function handleSubmit() { post(data); }
```
Regra: **causado por interação do usuário → handler**; causado pelo componente estar na
tela → Effect. Toast, navegação, requisição de submit, analytics de clique = handler.

### Cadeia de Effects que setam estado
Vários `useEffect` em que um seta estado que dispara o próximo é um cheiro forte.
Compute tudo de uma vez no handler ou no render. Cascatas de Effects causam múltiplos
renders e bugs de ordem.

### Inicialização da app
```tsx
// ✅ uma vez, fora do componente, ou com guarda (Effects rodam 2x no StrictMode dev)
let didInit = false;
function App() {
  useEffect(() => {
    if (!didInit) { didInit = true; loadOnce(); }
  }, []);
}
```

### Notificar o pai / passar dado pra cima
Não use Effect para "avisar o pai que algo mudou". Chame o callback do pai **no mesmo
handler** que mudou o estado; ou melhor, **levante** o estado/fetch para o pai e passe
pra baixo (fluxo unidirecional).

### Assinar uma store externa
Use `useSyncExternalStore`, não `addEventListener` num Effect com `setState`.

## 3. Quando o Effect é legítimo

Só dois casos: **sincronizar com sistema externo** (rede, subscription, timer, widget
não-React, API do browser) e **buscar dados ligados ao render** (e, mesmo assim,
prefira uma lib de query). Forma correta de um Effect:

```tsx
useEffect(() => {
  const sub = source.subscribe(handler);   // efeito
  return () => sub.unsubscribe();           // cleanup SEMPRE que houver recurso
}, [source]);                               // deps completas e honestas
```

Fetch manual num Effect (quando inevitável) precisa de guarda de corrida:
```tsx
useEffect(() => {
  let ignore = false;
  fetchX(id).then(r => { if (!ignore) setData(r); });
  return () => { ignore = true; };
}, [id]);
```
Mas o default real é **TanStack Query/SWR** — ver state-and-data.md. Eles resolvem
corrida, cache, retry, refetch e StrictMode-double-fetch por você.

## 4. Escape hatches

- **`useRef`** — valor mutável que persiste entre renders **sem** re-renderizar (nó DOM,
  id de timer, valor anterior). Não leia/escreva `ref.current` durante o render.
- **`useLayoutEffect`** — só quando precisa **medir o DOM e re-renderizar antes do
  paint** (ex.: posicionar tooltip). Bloqueia o paint; default é `useEffect`.
- **`useSyncExternalStore`** — para ler de uma store externa (ou API do browser tipo
  `navigator.onLine`) de forma consistente com concurrent rendering.
- **`useImperativeHandle`** — expor uma API imperativa via ref; use com parcimônia.

## 5. Custom hooks coesos

Extraia lógica repetida ou "barulhenta" para um custom hook com **uma responsabilidade**:

```tsx
function useDebouncedValue<T>(value: T, ms: number): T {
  const [debounced, setDebounced] = useState(value);
  useEffect(() => {
    const id = setTimeout(() => setDebounced(value), ms);
    return () => clearTimeout(id);
  }, [value, ms]);
  return debounced;
}
```
Bons custom hooks: nome `useX`, retornam dados + handlers, escondem Effects/estado,
são testáveis isoladamente. É assim que se separa lógica de view (em vez de
Container/Presentational).

## 6. Pureza no render

Durante o render, um componente **não pode**: mutar props/state/args; chamar setState
sem guarda de prev; fazer I/O, logging de efeito, `Math.random()`/`Date.now()` que
quebrem idempotência (mova para evento/Effect ou memoize). Produza valores novos
(spread/map), não mute os existentes. Pureza é pré-requisito para o React Compiler
otimizar com segurança.

## Fontes
- react.dev → "You Might Not Need an Effect", "Synchronizing with Effects",
  "Rules of Hooks", "Components and Hooks must be pure", "Reusing Logic with Custom Hooks"

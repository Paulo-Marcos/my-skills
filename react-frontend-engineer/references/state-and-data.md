# Estado e Data Fetching

A decisão de maior impacto na escalabilidade de um app React. A regra que evita 80% da
dor: **não trate estado de servidor como estado de cliente.**

## Índice
1. Server state vs client state (a distinção fundamental)
2. TanStack Query v5: modelo essencial
3. SWR: a alternativa leve
4. Escada de decisão de client state
5. Context: o que é e o que não é
6. Estado na URL
7. Forms no React 19
8. Padrão de camada de API por feature
9. Top antipadrões

## 1. Server state vs client state

- **Server state** (remoto): assíncrono, **cacheado**, compartilhado, **pode ficar
  stale** ou ser mudado por outro usuário. Ex.: lista de posições, cotações, perfil.
- **Client state** (UI): síncrono, **dono é o app**. Ex.: modal aberto, aba ativa,
  rascunho de form, tema.

Kent C. Dodds: *"Erramos quando combinamos os dois."* Jogar dados do servidor num
`useState`/Redux te obriga a reimplementar à mão cache, retry, refetch em background,
dedupe e invalidação — exatamente o que uma query lib já resolve. TanStack Query nem se
descreve como "state management": é **um cache**. Tirar o server state da store global
colapsa a maior parte do "problema de estado".

**Default:** server state → **TanStack Query** (ou SWR). Client state → escada §4.

## 2. TanStack Query v5 (React Query)

Versão atual em 2026: série **v5** (sem v6 do core). Modelo:

- **Query** = leitura declarativa identificada por uma **query key**, com cache, dedupe
  e refetch em background automáticos.
  ```tsx
  const { data, isLoading, isError, error } = useQuery({
    queryKey: ['positions', accountId],
    queryFn: () => api.getPositions(accountId),
  });
  ```
- **Mutation** = escrita; ao concluir, **invalida** as keys afetadas para refetch.
  ```tsx
  const qc = useQueryClient();
  const addTrade = useMutation({
    mutationFn: api.createTrade,
    onSuccess: () => qc.invalidateQueries({ queryKey: ['positions'] }),
  });
  ```
- **Query keys** são a identidade do cache. Mudar a key = nova busca; é por elas que
  você mira a invalidação. Use uma **factory** para não escrever strings soltas:
  ```ts
  export const positionKeys = {
    all: ['positions'] as const,
    list: (accountId: string) => [...positionKeys.all, accountId] as const,
  };
  ```
- **Staleness/cache:** dado é servido na hora e revalidado em background
  (stale-while-revalidate) após `staleTime`; entradas sem uso são coletadas após
  `gcTime` (renomeado de `cacheTime` na v5).
- **Novidades v5 úteis:** assinatura única em objeto; helper **`queryOptions`** para
  compartilhar a definição de query entre `useQuery` e métodos imperativos
  (`prefetchQuery`/`getQueryData`); **`useSuspenseQuery`** dedicado; updates otimistas
  simplificados via variáveis do `useMutation`; **`useMutationState`**.
- **Quando é o default:** qualquer app com REST/tRPC e server state — ganha em refetch,
  optimistic, paginação, infinite scroll, invalidação e devtools.

## 3. SWR (alternativa leve)

~4 KB vs ~14 KB do TanStack Query; API mínima (`useSWR(key, fetcher)`). **Escolha SWR**
em apps simples / dashboards majoritariamente de leitura, onde bundle importa e
mutação é básica. **Escolha TanStack Query** quando precisar de mutações complexas,
invalidação fina, primitivas de paginação ou devtools.

## 4. Escada de decisão de client state

Suba um degrau só quando o **gatilho** aparecer. Princípio: a coisa mais simples que
funciona; estado o mais perto possível de onde é usado (colocação reduz re-render).

1. **`useState` / `useReducer`** — default. `useReducer` quando as transições ficam
   complexas ou o próximo estado depende do anterior.
   - Gatilho p/ subir: o **mesmo** estado é necessário por outro componente.
2. **Levantar estado / composição** — mova ao ancestral comum; prefira passar **JSX por
   `children`** para eliminar camadas de prop-drilling. react.dev: *"só porque você
   passa props por vários níveis não significa que deva pôr no Context"* — tente props +
   composição primeiro.
   - Gatilho: prop-drilling por muitas camadas que não usam o dado, e composição já não
     resolve.
3. **React Context** — valores de **baixa frequência** e amplo alcance: tema, usuário/
   auth, locale, idioma. Para estado compartilhado complexo, combine Context +
   `useReducer` (contexto de state + contexto de dispatch, com Provider e custom hooks).
   - Gatilho p/ sair: o valor muda **com frequência**, ou você se pega criando vários
     contextos/memoizando demais para evitar re-render.
4. **Zustand / Jotai** — store leve com seletores; só re-renderiza quem assina aquela
   fatia. **Zustand:** store de módulo, seletores manuais — bom para estado global de
   app. **Jotai:** atômico, bottom-up — bom como substituto de `useState`+`useContext` e
   para UIs com estado fino que muda rápido.
   - Gatilho: estado de cliente compartilhado + re-renders sensíveis a performance, mas
     sem precisar da estrutura do Redux.
5. **Redux Toolkit** — só quando os degraus abaixo **comprovadamente** falharam.
   Critérios oficiais: muito estado usado em muitos lugares, atualizado com frequência,
   com lógica de update complexa, codebase média/grande com time grande, e necessidade
   de **rastrear mudanças no tempo** (devtools/time-travel, persistência, undo/redo).
   Abramov: *"não use Redux até ter problemas com React puro."*

⚠️ No app de investimentos (single-user, MVP), espere ficar nos degraus 1–3 + TanStack
Query para quase tudo. Subir para 4/5 exige gatilho medido (regra do projeto: evitar
overengineering).

## 5. Context: o que é e o que não é

Context resolve **prop-drilling de valores estáveis**, não performance de estado que
muda. Pitfall central: **todo consumidor re-renderiza a qualquer mudança do value**,
independentemente de qual fatia ele usa.

- ✅ Bom: tema, auth/usuário, locale, configuração — mudam raramente.
- ❌ Ruim: posição do cursor, digitação de form, dados em tempo real, qualquer coisa que
  atualiza sub-segundo. Isso causa cascata de re-renders. Use store/atoms (degrau 4).
- Mitigação quando precisa: separe **state context** de **dispatch context**; ou memoize
  o `value`. Mas se você está fazendo malabarismo de memo para segurar Context, é sinal
  de subir para Zustand/Jotai.

## 6. Estado na URL

Pertence à URL tudo que deve **sobreviver a reload, ser compartilhável/linkável e
navegável por voltar/avançar**: filtros, paginação, busca, aba ativa, ordenação.
`useState` perde isso no reload; Redux/Zustand é overkill e não sincroniza com a URL.

- Baseline: `useSearchParams` (React Router).
- Tipado: **`nuqs`** — `useQueryState` é como `useState` mas persiste na query string
  com parsers tipados (`parseAsInteger` etc.), sem `URLSearchParams`/Effect manual.

## 7. Forms no React 19

- **Baseline nativa:** `<form action={fn}>` + **`useActionState`** — passa uma Action
  async; o hook retorna `[state, formAction, isPending]`, gerenciando pending e
  resultado/erro sem `useState` de submit. **`useFormStatus`** dá o pending do form a
  qualquer filho (ex.: botão de submit do design system) sem prop/context. **`useOptimistic`**
  para UI otimista.
- **Forms complexos:** **React Hook Form** continua o padrão para validação rica, field
  arrays e performance (inputs não controlados). Não é construído nativamente sobre
  Actions; o padrão prático é RHF para validação/UX no cliente + Actions do React 19
  para submissão/validação no servidor. Validação de schema: **Zod**.

## 8. Camada de API por feature (padrão bulletproof)

- **Um cliente HTTP pré-configurado**, reutilizado em todo lugar, em `services/` ou
  `lib/api-client.ts` (base URL, headers, interceptors num lugar só).
- **Declarações de request colocadas por feature** em `features/<x>/api/`: cada arquivo
  junta tipos/schema da resposta, o fetcher que chama o cliente, e o **hook** de
  query/mutation que o embrulha. Componentes consomem o hook, declarativo, com cache
  resolvido.
- Tipe as respostas e **infira pra baixo** para type-safety ponta a ponta.

No projeto, lembre-se: **dinheiro vem formatado/preciso do backend**; o front nunca faz
aritmética de ponto flutuante com valores monetários — exibe via `Intl.NumberFormat` ou
a string já formatada.

## 9. Top antipadrões (com a correção)

1. **Fetch manual em `useEffect`** → corrida, leak, double-fetch no StrictMode, sem
   cache. Fix: TanStack Query/SWR.
2. **Server data em Redux/`useState`** → reinventa cache/retry/invalidação. Fix: query
   lib para server state; store só para UI state.
3. **Valor que muda rápido em um Context** → cascata de re-render. Fix: split de contexts
   ou store/atoms.
4. **Store global prematura** → boilerplate para estado que era local. Fix: comece local,
   colocalize, levante só quando compartilhado.
5. **Estado de URL em `useState`** → quebra reload/deep-link/voltar. Fix: `useSearchParams`/
   `nuqs`.
6. **Waterfalls** (fetches sequenciais que podiam ser paralelos) → Fix: `useQueries`,
   prefetch, ou paralelizar no loader.

## Fontes
- react.dev → "Passing Data Deeply with Context", "Scaling Up with Reducer and Context",
  "useActionState", blog React 19
- TanStack Query v5 docs; SWR docs; Zustand & Jotai comparison docs
- Redux FAQ "when should I use Redux"; Kent C. Dodds "Application State Management with React"
- nuqs.dev; React Hook Form docs

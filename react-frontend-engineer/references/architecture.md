# Arquitetura React escalável

Como estruturar um app React que cresce sem virar bola de lama. Baseado em
**bulletproof-react** (default para apps pequenos/médios) e **Feature-Sliced Design**
(rigor para apps grandes), reconciliados para um app Vite SPA médio.

## Índice
1. Princípio central: feature-first + unidirecional
2. Estrutura de pastas alvo
3. Layout interno de uma feature
4. Fronteiras e enforcement (ESLint)
5. Barrels (`index.ts`): quando sim, quando não
6. Container/Presentational vs custom hooks
7. Quando escalar para conceitos de FSD (entities/widgets)

## 1. Princípio central

Duas decisões resolvem a maior parte da escalabilidade estrutural:

1. **Agrupe por feature/domínio, não por tipo técnico.** Pastas como
   `components/ hooks/ utils/` no topo, com tudo dentro, não escalam: para mexer numa
   feature você caça arquivos em 5 pastas. Agrupe o que muda junto.
2. **Dependências fluem numa direção só:** `shared → features → pages → app`.
   - `shared` (components, hooks, lib, utils, types) não conhece ninguém acima.
   - Uma **feature nunca importa de outra feature**. Se duas features precisam do mesmo
     código, ele sobe para `shared` (ou `entities`, ver §7). Composição de features
     acontece em `pages`/`app`.
   - `pages` compõem features; `app` monta tudo (router, providers).

Isso torna o grafo de dependências previsível, o código deletável (remover uma feature
não quebra outra) e o onboarding rápido.

**Colocação (colocation):** mantenha cada coisa o mais perto possível de onde é usada.
Um componente usado só por uma feature mora na feature. Só promova para `shared` quando
surgir o **segundo** consumidor ("regra do três" para abstrair).

## 2. Estrutura de pastas alvo

Estrutura sugerida: `src/{app,pages,features,components,services,hooks,lib}` (se o
projeto já tem uma, mapeie-a nestes papéis). Isso é essencialmente bulletproof-react
já feature-first. Use assim:

```
src
├── app/            # composição raiz: router, providers, App.tsx, estilos globais
├── pages/          # shells de rota finos que COMPÕEM features (sem regra de negócio)
├── features/       # módulos por capacidade de negócio (o coração)
│   └── <feature>/  # ver layout interno em §3
├── components/     # UI compartilhada / design-system local (botão, card, table…)
├── services/       # camada de API: cliente HTTP único + módulos transversais
├── hooks/          # hooks compartilhados (não específicos de uma feature)
└── lib/            # wrappers de libs e utilitários de baixo nível compartilhados
```

Pastas a **adicionar quando crescer** (não crie vazias por antecipação):
- `config/` — env vars validadas e exportadas de um único lugar.
- `types/` — tipos compartilhados entre features.
- `entities/` — modelos de domínio compartilhados por várias features (ver §7). Para
  um app financeiro, por exemplo, isso é valioso: `Ticker`, `Money`, `Position`, `Asset` são
  conceitos que aparecem em várias features e não devem "pertencer" a uma só.

**Regra de ouro do `pages/`:** páginas são fininhas — só fiação (qual feature vai onde,
layout, params de rota). Nenhuma lógica de negócio. Lógica vive em features.

## 3. Layout interno de uma feature

Uma feature espelha a estrutura compartilhada, só com o que precisa:

```
features/portfolio/
├── api/            # declarações de request + hooks de query/mutation (TanStack Query)
│   ├── get-positions.ts
│   └── query-keys.ts
├── components/     # componentes só desta feature
├── hooks/          # hooks só desta feature
├── model/          # (ou stores/) estado e lógica de negócio da feature
├── types/          # tipos da feature
└── index.ts        # API pública opcional (ver §5)
```

Pegue só as pastas necessárias — uma feature simples pode ter só `components/` e `api/`.

## 4. Fronteiras e enforcement

Convenção que não é checada vira convenção que não existe. Imponha a direcionalidade
com ESLint `import/no-restricted-paths`. Regras a configurar:

- `features/*` **não** importa de `features/*` (sibling) — exceto o próprio.
- `features/*` e `components|hooks|lib` **não** importam de `app/` nem `pages/`.
- `components|hooks|lib|services` (shared) **não** importam de `features/`.

Esboço (`eslint.config.js`):

```js
// import/no-restricted-paths zones
zones: [
  { target: './src/features', from: './src/app' },
  { target: './src/features', from: './src/pages' },
  // bloquear cross-feature exige um zone por feature ou a regra "boundaries" plugin
  { target: './src/components', from: './src/features' },
  { target: './src/lib', from: './src/features' },
]
```

Para cross-feature de verdade, o plugin `eslint-plugin-boundaries` (ou
`@feature-sliced/eslint-config` se adotar FSD) é mais ergonômico que listar zonas à mão.

## 5. Barrels (`index.ts`): quando sim, quando não

Um barrel re-exporta o conteúdo público de um módulo (`export * from './x'`). Útil como
**fronteira/API pública** de uma feature, mas perigoso em excesso:

- **Custos reais:** quebra tree-shaking (bundle maior), cria ciclos de import, e degrada
  o HMR do Vite e o go-to-definition quando há muitos arquivos.
- **Guia 2026:**
  - ✅ **Um** `index.ts` fino por feature/slice, expondo só o que é público, **sem**
    `export *` (liste nomes).
  - ❌ Não crie barrels internos por toda pasta; dentro da feature, importe direto.
  - Em libs muito grandes, prefira imports diretos a barrels gigantes.

## 6. Container/Presentational vs custom hooks

**Não** use mais o padrão Container/Presentational como default — Dan Abramov o
retratou, e o React Compiler otimiza melhor componentes funcionais com hooks. Em vez de
quebrar em "esperto + burro":

- Extraia a **lógica** (estado, efeitos, data fetching) para um **custom hook coeso**
  (`usePortfolioFilters`, `usePositions`) que retorna `{ data, isLoading, handlers }`.
- O componente fica focado em **renderizar** o resultado do hook.

Isso dá a mesma separação (lógica testável isolada, view simples) sem a camada extra de
wrapper. Container/Presentational ainda é aceitável quando "soa natural", mas não o
imponha.

## 7. Quando escalar para conceitos de FSD

Comece simples (bulletproof). Adote ideias de Feature-Sliced Design **quando a dor
aparecer**, não antes:

- **`entities/`** (modelos de domínio compartilhados) — adote quando um conceito de
  negócio (ex.: `Asset`, `Ticker`) é usado por 2+ features e você não sabe em qual
  feature ele "deveria" morar. É o sinal mais comum num app de domínio rico (finanças).
- **`widgets/`** (blocos compostos grandes que juntam várias features) — só quando
  páginas começam a repetir composições grandes.
- **Camadas + slices + segments completos do FSD** — só para apps grandes com vários
  domínios e time grande, onde o rigor de fronteiras paga o custo de cerimônia.

FSD canônico (ordem de cima p/ baixo; cada camada só importa das de baixo):
`app → pages → widgets → features → entities → shared`. Slices na mesma camada **não**
se importam (exceto via API pública explícita). Para um app médio, o middle-ground é:
estrutura bulletproof + `entities/` + a disciplina de direção do FSD imposta por ESLint.

## Antipadrões de arquitetura

1. **Pastas por tipo no topo** (`/components` com 200 arquivos) → feature-first.
2. **Import entre features** → suba o compartilhado para `shared`/`entities`, componha
   em `pages`.
3. **Lógica de negócio em `pages/`** → páginas são fiação; lógica em features.
4. **Barrel em tudo** → barrel só na fronteira pública da feature, sem `export *`.
5. **God components** (300 linhas, várias responsabilidades) → extraia custom hooks e
   subcomponentes. Revisão estrutural profunda → delegue a `clean-architecture-guardian`.

## Fontes
- bulletproof-react: github.com/alan2207/bulletproof-react (`docs/project-structure.md`,
  `state-management.md`, `api-layer.md`, `components-and-styling.md`)
- Feature-Sliced Design: feature-sliced.design (overview, reference/layers)
- patterns.dev → Presentational/Container; matan.io "stop using container/presentational"

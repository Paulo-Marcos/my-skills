# React 19 e o React Compiler

O que mudou na prática com React 19 (estável) e com o React Compiler (GA desde
out/2025). A maior mudança de hábito: **memoize por exceção, não por padrão.**

## Índice
1. React Compiler: o que é e o que significa para memoização
2. Como ligar (Vite)
3. APIs estáveis do React 19 que mudam a prática
4. O que é território de framework (cuidado em Vite SPA)

## 1. React Compiler: memoize por exceção

- **Status:** React Compiler **1.0 GA** (out/2025), testado em produção no Meta. É um
  plugin de build que, em tempo de compilação, **memoiza automaticamente** componentes e
  cálculos caros — insere o equivalente a `React.memo`/`useMemo`/`useCallback` por você,
  com frequência de forma mais precisa que a manual.
- **Consequência prática:**
  - **Código novo:** confie no compilador. **Não** encha de `useMemo`/`useCallback`/
    `React.memo`. Use-os só quando houver razão precisa e medida: igualdade referencial
    exigida por uma dependência de Effect, integração com lib externa que compara por
    referência, ou um hotspot que você mediu.
  - **Código legado:** **não remova** memoização existente sem testar — removê-la pode
    mudar a saída do compilador.
- **Pré-requisito não-negociável:** o compilador só é seguro em código que respeita as
  **Rules of React** (pureza, Rules of Hooks). Componente impuro pode ser **miscompilado**.
  Por isso as regras de pureza em hooks-and-effects.md não são estética — são o que
  habilita a otimização automática.
- **Sem o compilador:** se o projeto ainda não o ligou, a memoização manual volta a ser
  uma ferramenta legítima de performance — mas ainda guiada por medição (ver
  performance.md), não por hábito.

## 2. Como ligar (Vite)

O caminho de instalação está em fluxo (o `@vitejs/plugin-react` v6 removeu o Babel).
**Verifique os passos atuais em react.dev → "React Compiler / Installation"** antes de
configurar. Em linhas gerais:

- A regra de lint do compilador hoje vem **dentro de `eslint-plugin-react-hooks`**
  (preset recomendado). O standalone `eslint-plugin-react-compiler` está deprecado —
  use `eslint-plugin-react-hooks@latest`.
- Garanta que o ESLint do compilador esteja verde (ele aponta violações de Rules of
  React que impediriam a otimização) antes de confiar no compilador.

## 3. APIs estáveis do React 19

Todas estáveis salvo nota. Use quando couber:

- **Actions** — transições async com pending/erro/otimista automáticos. Base do novo
  modelo de forms.
- **`useActionState(action, initialState)`** → `[state, formAction, isPending]`.
  Substitui a maior parte do estado manual de form/submit. (Ver state-and-data.md §7.)
- **`useFormStatus()`** — lê o pending do `<form>` pai sem prop-drilling; ideal para o
  botão de submit de um design system.
- **`useOptimistic(state, updateFn)`** — UI otimista durante submit async.
- **`use(promise | context)`** — lê uma promise (suspende) **ou** um context **no
  render**, e — único entre os "hooks" — **pode ser chamado condicionalmente**. Habilita
  Suspense para dados quando combinado com `<Suspense>`. (Ainda assim, prefira buscar via
  query lib/loader para evitar waterfalls; não dispare fetch direto no render.)
- **`ref` como prop** — funções recebem `ref` direto. **`forwardRef` está deprecado**
  (há codemod). Refs também podem **retornar uma função de cleanup**.
- **`<Context value={…}>`** — atalho de provider; dispensa `<Context.Provider>`.
- **Document metadata** — `<title>`/`<meta>`/`<link>` renderizados em qualquer componente
  sobem sozinhos para o `<head>`. Também estáveis: suporte a `<link rel="stylesheet">`
  com `precedence`, `<script async>` deduplicado, e APIs de preload (`preload`,
  `preinit`, `preconnect`, `prefetchDNS` de `react-dom`).

## 4. Território de framework (cuidado em Vite SPA)

- **Server Components / Server Actions (`"use server"`)** — recurso estável, mas as APIs
  de RSC voltadas a bundler **não seguem semver**; frameworks fixam uma versão do React.
  Em um **Vite SPA** (o default deste projeto), **RSC não é o caminho** — não introduza
  Server Components sem migrar para um framework que os suporte (Next.js etc.) e sem
  decisão arquitetural explícita. Mantenha o data fetching no cliente com TanStack Query.
- **Suspense para dados** funciona com `use()` + `<Suspense>`, mas a recomendação oficial
  segue: busque numa lib/loader, não direto no render, para evitar cascatas.

## Resumo operacional
- Ligue o Compiler + lint; trate violações de Rules of React como bugs.
- Pare de memoizar por reflexo; memoize só com razão medida.
- Adote `useActionState`/`useFormStatus` para forms simples; `ref` como prop; remova
  `forwardRef` ao tocar o código.
- Não traga RSC para o Vite SPA sem decisão de arquitetura.

## Fontes
- react.dev → blog "React 19" (2024-12), "React Compiler 1.0" (2025-10),
  "React Compiler / Introduction" e "/Installation", refs de `useActionState`,
  `useFormStatus`, `useOptimistic`, `use`.

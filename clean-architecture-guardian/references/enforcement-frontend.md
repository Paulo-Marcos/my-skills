# Provar a fronteira no frontend React/TypeScript

No frontend a "camada" vira **direção de import entre pastas**. O fluxo saudável é
unidirecional (ex.: `shared → features → app`, ou domínio/lógica não importa UI).
TypeScript sozinho **não** garante isso — `paths`/aliases são só apelido de
import, não muro. Garanta com um linter de fronteira. Status confirmado 2025/2026.

## Escolha da ferramenta

| Ferramenta | Use quando | Status |
|---|---|---|
| **dependency-cruiser** | Validar e **visualizar** o grafo do repo todo; pegar ciclos e direção entre pastas; roda no CI | Ativo, muito usado. CLI próprio (`depcruise`) |
| **eslint-plugin-boundaries** | Fronteira por "elemento/camada" **em tempo real no editor**, com matriz allow/deny | Ativo (v6.x, flat config ESLint 9). Regra canônica: `boundaries/element-types` |
| **eslint-plugin-import(-x)** → `no-restricted-paths` | Poucos muros simples por diretório, sem taxonomia de camadas | `import-x` é o fork ativo p/ ESLint 9 + TS |
| **Steiger** (`@feature-sliced/steiger-plugin`) | Só se você **adotou Feature-Sliced Design**; valida ordem de camadas FSD e public API | Beta, em desenvolvimento. Fora de FSD, prefira boundaries/depcruise |
| **TS project references** | Isolar compilação em monorepo (não substitui linter de camada) | First-party, atual |

Recomendação geral: **eslint-plugin-boundaries** (real-time, por camada) **+
dependency-cruiser** (grafo + ciclos no CI). Se o projeto for FSD, **Steiger**
soma. `paths` **não** enforce nada — deixe claro ao usuário.

## Configs mínimas — "fluxo shared → features → app" e "lógica não importa UI"

**eslint-plugin-boundaries** (flat config; regra é `boundaries/element-types`):
```js
import boundaries from "eslint-plugin-boundaries";
export default [{
  plugins: { boundaries },
  settings: {
    "boundaries/elements": [
      { type: "shared",   pattern: "src/shared/*" },
      { type: "features", pattern: "src/features/*" },
      { type: "app",      pattern: "src/app/*" },
    ],
  },
  rules: {
    "boundaries/element-types": [2, {
      default: "disallow",
      rules: [
        { from: "app",      allow: ["features", "shared"] },
        { from: "features", allow: ["shared"] },
        { from: "shared",   allow: ["shared"] },
      ],
    }],
  },
}];
```

**dependency-cruiser** (`.dependency-cruiser.cjs`) — domínio não importa UI + sem ciclos:
```js
module.exports = {
  forbidden: [
    { name: "domain-not-to-ui", severity: "error",
      comment: "Lógica de domínio não importa componentes de UI/React",
      from: { path: "^src/(domain|entities)" },
      to:   { path: "^src/(components|pages|app)" } },
    { name: "no-circular", severity: "error", from: {}, to: { circular: true } },
  ],
};
// rodar: npx depcruise src --config .dependency-cruiser.cjs
```

**eslint-plugin-import(-x)** — muros pontuais por zona:
```js
rules: {
  "import-x/no-restricted-paths": ["error", { zones: [
    { target: "./src/domain", from: "./src/components",
      message: "Domínio não importa UI." },
    { target: "./src/domain", from: "./src/infrastructure" },
  ]}],
}
```

## Gotchas (avise o usuário)

- **`paths`/aliases não são fronteira.** TS trata o repo como uma unidade; o
  alias é só um apelido. Para muro real, use linter; para isolar compilação, use
  *project references* (granularidade de projeto, pesado — não substitui o linter).
- **boundaries é "first match wins".** Um `pattern` largo cedo na lista captura
  arquivos que seriam de outro tipo → regra avalia a categoria errada. Cada
  arquivo deve mapear para exatamente um elemento; ligue `boundaries/no-unknown`
  para pegar arquivos sem categoria.
- **dependency-cruiser precisa dos aliases.** Configure `options.tsConfig` ou
  imports com alias não resolvem e a regra passa em falso. É passo de CI, não
  aparece inline no editor.
- **import/no-restricted-paths é por string de diretório.** Mover pastas quebra os
  muros silenciosamente; N×N regras ficam verbosas (boundaries escala melhor).
  Precisa do resolver TS (`eslint-import-resolver-typescript`).
- **Steiger é beta e opinativo de FSD.** Layout não-FSD gera ruído; config mudou
  entre minors (0.5.x).

## Onde colocar

ESLint roda no editor e no CI (lint gate). dependency-cruiser roda como script de
CI e gera também o diagrama do grafo (`depcruise ... --output-type dot | dot`),
útil para mostrar ao usuário onde está o ciclo/violação.

Fontes: dependency-cruiser (sverweij/dependency-cruiser), eslint-plugin-boundaries
(javierbrea, jsboundaries.dev), eslint-plugin-import(-x) no-restricted-paths,
feature-sliced/steiger, TypeScript handbook (Project References).

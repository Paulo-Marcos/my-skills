# Exemplo ponta-a-ponta

Projeto fictício porém realista: **app .NET 9 + React/TS com Clean Architecture + DDD**, com
um portfólio de skills de domínio. Mostra o nível de detalhe esperado dos dois artefatos. Os
nomes de skill aqui são ilustrativos.

## Levantamento (fundação)

**Inventário (resumo):**
| Skill | Estado | description (resumo) | paths |
|---|---|---|---|
| proposal-architect | on | decide stack/arquitetura, ADR | — |
| ddd-implementation | on | posiciona building blocks de DDD nas camadas | — |
| clean-architecture-guardian | on | audita camadas/SOLID/acoplamento | — |
| ef-core-data-architect | on | schema, EF Core, migrations, índices | — |
| csharp-craft | on | tipos, performance, segurança e testes em C# | — |
| frontend-design | on | UI distinta e polida na web | — |
| guia:* | on | fluxo de tarefas D-NNN | — |

**Escopos detectados:**
- Arquitetura/ADR — `docs/adr/`
- Domínio (DDD) — `backend/src/Domain/`, `Application/`
- Qualidade estrutural — código existente + pedido de revisão
- Dados/EF — `backend/src/Infrastructure/`, `*DbContext.cs`, `migrations/`
- Craft C# — `**/*.cs`
- Frontend/UX — `frontend/src/components/`, `package.json`
- Fluxo de trabalho — `.guia/`

## Artefato 1 — Mapa de roteamento

| Escopo | Sinais | ATIVAR | EVITAR | Alavanca | Justificativa |
|---|---|---|---|---|---|
| Arquitetura/ADR | `docs/adr/` | proposal-architect | ddd-implementation, csharp-craft | description | decisão de stack precede modelagem/código |
| Domínio (DDD) | `Domain/`,`Application/` | ddd-implementation | frontend-design | `paths: backend/src/Domain/**` | building blocks só no backend |
| Qualidade estrutural | revisão de código | clean-architecture-guardian | — | description | recorte de camadas/SOLID |
| Dados/EF | `Infrastructure/`,`*DbContext.cs` | ef-core-data-architect | csharp-craft (p/ schema) | `paths: **/*DbContext.cs, **/migrations/**` | modelagem relacional ≠ craft de app |
| Craft C# | `**/*.cs` | csharp-craft | — | description | profundidade idiomática que as outras não cobrem |
| Frontend/UX | `frontend/`,`package.json` | frontend-design | backend skills | `paths: frontend/**` | isola o front das skills .NET |
| Fluxo | `.guia/` | guia:* | — | já roteado pelos próprios shims | respeitar pipeline existente |

**Regra sugerida para o CLAUDE.md (diff proposto):**
```diff
+ ## Roteamento de skills
+ - Em `backend/src/Domain` e `Application`: prefira `ddd-implementation`; para revisão
+   estrutural use `clean-architecture-guardian`; evite skills de frontend.
+ - Em `Infrastructure`/`*DbContext.cs`/`migrations`: `ef-core-data-architect` decide o
+   schema; `csharp-craft` cuida do código de app, não do modelo relacional.
+ - Em `frontend/`: `frontend-design`; nenhuma skill de backend.
```
*(Apresentar como proposta — aplicar só com confirmação.)*

## Artefato 2 — Auditoria

**Resumo:** 3 achados — 1 sobreposto (alta), 1 largo (média), 1 lacuna (baixa). Portfólio
saudável; o principal risco é disputa entre as skills de C# no escopo de dados.

| # | Sev | Classe | Skill/Escopo | Evidência | Ação | Verificação |
|---|---|---|---|---|---|---|
| 1 | alta | sobreposto | csharp-craft × ef-core-data-architect em Dados | ambas casam "C# / .NET" sobre `Infrastructure` | reforçar fronteira na description de csharp-craft ("NÃO use para schema/EF — use ef-core-data-architect") + regra no CLAUDE.md | should: "otimiza esse LINQ que roda em memória" → csharp-craft; should-not p/ csharp: "preciso de índice e migration pra essa tabela" → ef-core |
| 2 | média | largo | frontend-design | "build web components, pages, applications" dispara em qualquer menção a "app" | estreitar para web/UI e amarrar `paths: frontend/**` | should-not: "estruture meu app .NET" não deve disparar |
| 3 | baixa | lacuna | escopo "testes E2E" | nenhuma skill cobre testes de ponta a ponta | sinalizar possível nova skill (→ skill-creator) ou mapear para csharp-craft (unit) + nota | — |

**Diff proposto (achado 1):**
```diff
# frontend/.../csharp-craft/SKILL.md (na description)
- ... NÃO use para decidir stack (use proposal-architect) ...
+ ... NÃO use para decidir stack (use proposal-architect), nem para modelar banco/EF Core,
+ migrations, índices ou performance de consulta (use ef-core-data-architect) ...
```

**Encaminhamentos:** achado 1, se a fronteira textual não estabilizar a seleção nos testes,
mandar a `description` de `csharp-craft` para o otimizador do `skill-creator` (loop should/
should-not, 3× por query, seleção pela nota de teste).

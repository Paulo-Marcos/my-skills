<!--
Template de ADR (Architecture Decision Record). Preencha todas as seções.
Convenção de arquivo: docs/adr/NNNN-slug-no-imperativo.md  (ex.: 0001-escolher-stack-do-mvp.md)
Numeração sequencial de 4 dígitos, nunca reutilizada. ADR aceito é IMUTÁVEL:
mudou a decisão depois? Crie um novo ADR que substitui este (status "substituído por ADR-XXXX").
Remova estes comentários ao gerar a versão final.
-->
---
status: proposto        # proposto | aceito | rejeitado | obsoleto | substituído por ADR-XXXX
date: AAAA-MM-DD
decisores: []
---

# ADR-NNNN: {decisão em uma frase nominal — nomeia a decisão, não o problema}

## Status
proposto

## Contexto e problema
{Fatos e forças em tensão — técnicas, de negócio, de prazo — em linguagem neutra, sem
advogar solução. Termine com a pergunta de decisão.}

## Suposições
{Defaults assumidos para drivers não informados pelo usuário. Marque os incertos com ⚠️.}
- Escala: {…}
- Volume de dados: {…}
- Time: {…}
- Orçamento / prazo: {…}
- Outras: {…}

## Critérios de decisão
{Os drivers que pesam nesta decisão, derivados do contexto.}
- {critério 1}
- {critério 2}
- {critério 3}

## Opções consideradas
1. {Opção 1 — nome curto}
2. {Opção 2 — nome curto}
3. {Opção 3 — nome curto}

## Matriz de decisão
| Critério (peso) | Opção 1 | Opção 2 | Opção 3 |
|---|---|---|---|
| {critério} (p={n}) | {nota} | {nota} | {nota} |
| {critério} (p={n}) | {nota} | {nota} | {nota} |
| **Score ponderado** | **{soma}** | **{soma}** | **{soma}** |

## Decisão
**Escolhida: {Opção X}.** {Justificativa em voz ativa, ligada aos critérios.}

**Right-sizing:** {Por que este degrau de complexidade — e não acima nem abaixo. Nomeie
o que seria over-engineering e o que seria under-engineering para este caso.}

**Design de código recomendado:** {estilo — script / monólito em camadas / hexagonal /
DDD / event-driven / microsserviços / serverless — e por quê.}

```
{estrutura de pastas de alto nível recomendada}
```

## Postura por tecnologia (para ESTE projeto)
| Tecnologia | Postura | Observação |
|---|---|---|
| {tech} | Adopt / Trial / Assess / Hold | {por quê neste contexto} |

## Diagrama (arquitetura recomendada)
```mermaid
flowchart TD
    {nó} --> {nó}
```

## Consequências
- **Bom:** {o que fica mais fácil}
- **Ruim:** {o que fica mais difícil / dívida assumida}
- **Neutro:** {efeitos colaterais}

## Prós e contras das opções
### Opção 1 — {nome}
- Bom, porque {…}
- Neutro, porque {…}
- Ruim, porque {…}

### Opção 2 — {nome}  ← (escolhida, se for o caso)
- Bom, porque {…}
- Ruim, porque {…}

### Opção 3 — {nome}
- Bom, porque {…}
- Ruim, porque {…}

## Gatilho de revisão
{Condição objetiva e mensurável para reabrir esta decisão. Ex.: "reavaliar se DAU > 50k,
volume > 100 GB, ou time > 5 devs".}

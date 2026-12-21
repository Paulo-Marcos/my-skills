# Exemplo de ADR preenchido (calibração)

Este é um ADR completo, gerado a partir de uma proposta simples, para calibrar o nível
de detalhe esperado. Note o right-sizing **para baixo**: o caso não pede DDD nem
microsserviços, e o ADR diz isso explicitamente.

> **Proposta original do usuário:** "Quero um app web pra eu e minha esposa controlarmos
> nossos gastos do mês: lançar despesas por categoria, ver um resumo e um gráfico. Talvez
> no futuro vire um produtinho pra outras pessoas. Que stack e arquitetura uso?"

---
status: proposto
date: 2026-06-21
decisores: [autor da proposta]
---

# ADR-0001: Stack e arquitetura para o MVP de controle de gastos

## Status
proposto

## Contexto e problema
Aplicativo web para um casal registrar despesas por categoria e visualizar resumo e
gráfico mensal. Há intenção vaga de, no futuro, virar um produto multiusuário. O foco
imediato é validar o uso pessoal rápido, com baixíssimo custo. Qual stack, banco e
desenho de código atendem o MVP sem hipotecar uma evolução futura?

## Suposições
- Escala: 2 usuários hoje; ⚠️ "produto futuro" é incerto e não dimensionado — **não**
  vou arquitetar para escala que talvez nunca venha.
- Volume de dados: dezenas a centenas de lançamentos/mês → alguns MB/ano.
- Time: 1 desenvolvedor (o próprio).
- Orçamento: mínimo (free tier).
- Prazo: validar em dias, não meses.
- Consistência: forte (é dinheiro), mas volume trivial — qualquer banco transacional resolve.

## Critérios de decisão
- Time-to-market (validar rápido) — peso alto.
- Custo de infra/ops — peso alto.
- Familiaridade/produtividade para 1 dev — peso alto.
- Caminho de evolução para multiusuário sem reescrita total — peso médio.

## Opções consideradas
1. **Monólito full-stack** (framework único: Next.js ou Rails/Laravel) + PostgreSQL gerenciado.
2. **SPA + API separada** (React + API Node/FastAPI) + PostgreSQL.
3. **Planilha/no-code** (Google Sheets + Looker Studio).

## Matriz de decisão
| Critério (peso) | Opção 1 | Opção 2 | Opção 3 |
|---|---|---|---|
| Time-to-market (3) | 9 | 6 | 8 |
| Custo (3) | 8 | 7 | 10 |
| Produtividade 1 dev (3) | 9 | 6 | 7 |
| Evolução p/ produto (2) | 8 | 8 | 2 |
| **Score ponderado** | **86** | **63** | **77** |

## Decisão
**Escolhida: Opção 1 — monólito full-stack + PostgreSQL gerenciado.** Maximiza
time-to-market e produtividade de um único dev, com custo mínimo (free tier), e ainda
oferece o melhor caminho de evolução para um produto real (autenticação, multi-tenant)
sem reescrever do zero. A planilha (Opção 3) validaria a ideia ainda mais rápido, mas
fecha a porta para virar produto; vale citá-la como atalho se o objetivo for *só*
organização pessoal.

**Right-sizing:** este é um problema de **Degrau 1 (monólito em camadas)**. Estruturar
em controller → service → repository já basta e mantém a regra testável.
- *Over-engineering aqui seria:* DDD, hexagonal com ports/adapters, microsserviços,
  Kafka, ou um banco NoSQL "para escalar" — nada disso se paga com 2 usuários e dados
  triviais; só atrasaria o MVP.
- *Under-engineering seria:* jogar SQL e regras de cálculo direto nas rotas/handlers,
  sem nenhuma camada de serviço — incomodaria assim que entrasse a segunda tela.

**Design de código recomendado:** monólito em camadas, um único deploy.
```
app/
  routes/        # entrada HTTP (controllers)
  services/      # regras (cálculo de resumo, validação de lançamento)
  repositories/  # acesso ao Postgres
  models/        # entidades
  ui/            # páginas/visões
```

## Postura por tecnologia (para ESTE projeto)
| Tecnologia | Postura | Observação |
|---|---|---|
| PostgreSQL (gerenciado, free tier) | Adopt | Default seguro; cresce junto com o produto |
| Framework full-stack (Next.js/Rails/Laravel) | Adopt | Um único artefato, máxima produtividade solo |
| Multi-tenant / auth | Assess | Só quando a evolução para produto for confirmada |
| Microsserviços / mensageria | Hold | Sem complexidade que justifique; reabrir só com gatilho |

## Diagrama (arquitetura recomendada)
```mermaid
flowchart TD
    U[Navegador do casal] --> A[App full-stack monolítico]
    A --> DB[(PostgreSQL gerenciado)]
    A --> CH[Lib de gráfico no front]
```

## Consequências
- **Bom:** um repositório, um deploy, um banco; valida em dias; custo ~zero.
- **Ruim:** se virar produto de alto tráfego, partes precisarão ser extraídas — mas isso
  é um problema bom de se ter, e o monólito modular facilita a extração.
- **Neutro:** lock-in leve no framework escolhido, aceitável nesta fase.

## Prós e contras das opções
### Opção 1 — Monólito full-stack (escolhida)
- Bom, porque um só dev entrega tudo num artefato e num deploy.
- Bom, porque evolui para multi-tenant sem reescrita estrutural.
- Ruim, porque concentra tudo num processo (irrelevante nesta escala).

### Opção 2 — SPA + API separada
- Bom, porque separa front e back desde cedo.
- Neutro, porque dá flexibilidade de cliente (mobile futuro).
- Ruim, porque dobra o trabalho de setup/deploy para 1 dev sem necessidade agora.

### Opção 3 — Planilha / no-code
- Bom, porque valida a ideia em horas, custo zero.
- Ruim, porque não vira produto; teto baixo de evolução.

## Gatilho de revisão
Reabrir esta decisão se: a intenção de "virar produto" se confirmar **e** surgir
qualquer um de — mais de ~1k usuários, necessidade de papéis/permissões complexos, ou um
segundo desenvolvedor entrar no projeto.

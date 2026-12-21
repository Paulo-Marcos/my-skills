# Templates de relatório e de refactor

Use para padronizar a saída. O relatório deve ser **escaneável** (resumo
ordenado por severidade primeiro) e **acionável** (cada achado com local +
correção). Não devolva só "está ok" — sempre inclua ao menos a próxima melhoria
de maior valor.

## Template de relatório de auditoria

```markdown
## Revisão de arquitetura — <alvo: arquivo/diff/módulo>

**Veredito:** <1-2 linhas: o estado geral e o risco principal.>

| # | Sev | Princípio/regra | Local | Problema (resumo) |
|---|-----|-----------------|-------|-------------------|
| 1 | 🔴  | DIP / camada    | `Domain/PriceUpdater.cs:14` | Domínio dá `new HttpClient()` |
| 2 | 🟠  | OCP             | `Application/FeeCalc.cs:22`  | `switch` por tipo cresce a cada caso |
| 3 | 🟡  | SRP             | `Api/OrderController.cs:40`  | Controller calcula total |

### 1. [🔴] Domínio acoplado a detalhe de infraestrutura
- **Local:** `Domain/PriceUpdater.cs:14`
- **Princípio/regra:** DIP / direção de camada
- **Problema:** o domínio instancia `HttpClient` e conhece a URL da API de cotações. A seta
  aponta para fora; o domínio deixa de ser testável e fica preso ao detalhe.
- **Correção:** definir a porta `IQuoteProvider` no domínio, injetá-la, e mover o
  `HttpClient`/URL da API para um adaptador na Infrastructure.
  ```csharp
  // Domain
  public interface IQuoteProvider { Task<Money> Latest(Ticker t); }
  public sealed class PriceUpdater(IQuoteProvider quotes) { /* ... */ }
  ```
- **Esforço:** médio
- **Automatizar:** um teste de arquitetura impede a regressão — ver
  enforcement-backend.md.

### 2. ...

---

**Melhorias propostas (além das correções):**
- <melhoria de maior valor, com o ganho concreto>
- <próxima>

**Delegações sugeridas:**
- <achado> → <skill especialista> (ddd-implementation / ef-core-data-architect /
  csharp-craft / react-frontend-engineer / proposal-architect)
```

## Template de achado em modo proativo (durante a escrita)

Quando você mesmo está gerando/editando código e a régua pega algo na sua
proposta, conserte antes de entregar e registre em uma linha:

```markdown
> Ajuste de arquitetura: extraí `IClock` em vez de usar `DateTime.Now` no
> domínio (DIP — mantém o cálculo testável e determinístico).
```

## Template de apresentação de trade-offs (ponto crítico)

Quando pesquisar antes de decidir, apresente assim — opções comparáveis, não um
parágrafo solto:

```markdown
### Decisão: <ex.: concorrência ao registrar duas vendas na mesma posição>

Pesquei a prática atual ([fonte](url)). Opções:

| Opção | Prós | Contras | Quando vence |
|-------|------|---------|--------------|
| Otimista (rowversion) | simples, sem lock | precisa tratar conflito | poucos conflitos esperados |
| Pessimista (lock) | sem retrabalho | locks, contenção | conflito frequente |

**Recomendação:** <a opção + por quê, dado o contexto>. Confirma?
```

## Diff de refactor (quando for aplicar)

Para correções de baixo risco que você vai aplicar, mostre antes → depois enxuto
e explique o porquê em uma linha. Não reescreva o arquivo inteiro se a mudança é
localizada; faça a edição mínima que resolve o achado.

## Princípios de redação dos achados

- **Local sempre.** `arquivo:linha` quando tiver o trecho; senão `arquivo`+símbolo
  e peça o trecho. Nunca invente número de linha.
- **Explique o porquê**, não só a regra — o custo concreto de manter o smell.
- **Correção concreta**, não "considere melhorar": diga o quê e mostre o esqueleto.
- **Severidade honesta.** Não infle 🟡 em 🔴; não enterre um 🔴 no meio da lista.
- **Reconheça o que está bom** antes de propor a próxima melhoria — crítica útil,
  não demolição.

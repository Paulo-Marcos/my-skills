# Rubrica de generalização — os 4 testes

Um candidato a convenção só vai para a tabela de propostas se passar nos **quatro**
testes. A intenção é proteger contra o erro mais comum de skills self-improving:
promover ao status de "regra" algo que era específico de uma conversa. Falhou um
teste → é local; descarte (ou rebaixe a "talvez", fora da proposta).

## Os testes

### 1. Exemplo-agnóstica
A regra continua fazendo sentido sem citar nenhum arquivo, ticket, valor ou nome
desta conversa? Se você precisa do contexto desta sessão para entendê-la, é local.

- ✅ "Sempre mostre um diff antes de gravar em arquivo de configuração."
- ❌ "Em `Position.cs`, troque o `decimal(18,2)` por `(18,6)`." — só vale aqui.

### 2. Recorrente
Você repetiria essa orientação em tarefas futuras quaisquer? Pistas de recorrência:
o usuário disse algo parecido mais de uma vez, ou é o tipo de coisa que ele
corrigiria de novo amanhã, em outro contexto.

- ✅ "Confirme antes de qualquer ação destrutiva." — vale toda sessão.
- ❌ "Para este relatório, agrupe por trimestre." — pedido pontual.

### 3. Acionável / verificável
A regra é concreta o bastante para que dê para checar se foi seguida? Regras vagas
não mudam comportamento e não se verificam.

- ✅ "Cite a origem de cada regra (RN-xx / aba!célula)."
- ❌ "Seja minucioso." / "Capriche." — não dá para verificar.

**Reescreva vago → concreto.** Se a intenção é boa mas a fala foi vaga, traduza-a
para uma forma verificável **antes** de propor (e mostre a tradução na coluna de
diff). Exemplos:

| Fala vaga do usuário | Reescrita concreta proposta |
|---|---|
| "explica melhor as coisas" | "Ao recomendar uma mudança, explique o *porquê* em 1 linha." |
| "não enche de coisa" | "Mantenha o corpo do SKILL.md < 500 linhas; profundidade vai em references/." |
| "me avisa o que falta" | "Ao fechar, liste feito × faltando e o próximo passo." |

### 4. Não-derivável
A regra ainda **não** é óbvia a partir do código existente nem de uma regra já
escrita (no CLAUDE.md, no skill-prompt-builder, no ai-memory). Se já está implícita
ou explícita, não é convenção nova — é dedup (vira `SKIP`, ver idempotência).

- ✅ algo que o usuário teve de dizer porque o agente não fez por padrão.
- ❌ "use nomes claros" quando o CLAUDE.md já diz "nomes claros e em inglês".

## Borderline — como decidir

- **Passou em 3, falhou em 1 por ser vaga (teste 3):** tente a reescrita concreta.
  Conseguiu? Promova. Não conseguiu sem inventar intenção? Descarte.
- **"Talvez recorrente" (teste 2):** se há só uma menção e nenhum sinal de que se
  repetiria, trate como local. Não force.
- **Genérica mas trivial:** se é genérica mas não agrega (já é comportamento padrão
  do agente), descarte — não é não-derivável.

Na dúvida entre propor e não propor, **não proponha**. O custo de um falso positivo
(reg-bloat, regra que atrapalha) é maior que o de um falso negativo (você diz a
regra de novo num próximo chat e aí ela é colhida).

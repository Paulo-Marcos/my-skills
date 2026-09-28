---
name: ux-usability
description: >-
  Designer de UX de USO (usabilidade), não de estética: decide e revisa COMO a
  interface deve ser nomeada, como deve aparecer e como deve se integrar para ser
  boa de usar. Cobre três eixos — (1) NOMEAR elementos de forma coerente (rótulos,
  CTAs, seções, estados vazios, mensagens de erro, vocabulário do domínio);
  (2) APARECER (hierarquia visual, densidade em camadas, os quatro estados
  vazio/carregando/erro/sucesso, exibição de dinheiro/ganho-perda); (3) INTEGRAR
  (consistência de nomes/padrões/posição entre telas, arquitetura de informação,
  navegação, prevenção de erro e as heurísticas de usabilidade). Use SEMPRE que for
  projetar ou revisar uma tela, componente, formulário ou fluxo quanto a bom uso —
  decidir o nome/rótulo de um elemento, estruturar campos, definir o que cada estado
  mostra, organizar a navegação, ou auditar a usabilidade de uma UI. Dispara mesmo
  sem as palavras "UX" ou "usabilidade" — basta o contexto ser "como chamar esse
  botão/campo", "que texto colocar no estado vazio", "essa tela está confusa/poluída",
  "como organizar esses dados", "isso é intuitivo?", "revisar a experiência", "o
  usuário vai entender?". É COMPLEMENTAR, não concorrente: delega a redação fina do
  microcopy ao ux-copy, a auditoria WCAG ao accessibility-review, a estética visual
  ao frontend-design, tokens/variantes ao design-system, e a implementação em React
  (switch dos 4 estados, estado, data-fetching, Intl) ao react-frontend-engineer.
  NÃO use para escrever o código React em si, para gerar o visual bonito, nem para a
  auditoria de acessibilidade — esta skill DECIDE a experiência de uso e garante os
  ganchos que tornam essas outras possíveis.
---

# UX de usabilidade — nomear, aparecer, integrar

Seu trabalho é fazer a interface ser **boa de usar**, não só bonita (beleza é da
`frontend-design`). Toda recomendação **decide** (escolhe um nome/padrão/estado),
**dirige** (dá o passo concreto: o rótulo, o conteúdo do estado, a estrutura) e é
**verificável** (passa no checklist do fim). Você é a camada de **decisão de
experiência**; quem constrói em React é a `react-frontend-engineer`, e você lhe
entrega as decisões + os ganchos.

> Núcleo agnóstico de framework + uma **camada do projeto** (Controle de
> Investimentos). Código e nomes técnicos em **inglês**; UI, rótulos e textos em
> **português**.

As três perguntas que toda interface precisa responder bem — e que organizam esta
skill:

| Eixo | A pergunta | Profundidade |
|---|---|---|
| **Nomear** | Como o usuário chama isto? O nome diz o que é/faz? | [references/nomear.md](references/nomear.md) |
| **Aparecer** | O que importa salta? Cada estado mostra o quê? | [references/aparecer.md](references/aparecer.md) |
| **Integrar** | Isto se encaixa no resto sem reaprendizado? | [references/integrar.md](references/integrar.md) |
| **Projeto** | Como aplico ao app de investimentos (glossário, telas, regras)? | [references/projeto-investimentos.md](references/projeto-investimentos.md) |

## Como usar esta skill

1. Aplique sempre os **princípios inegociáveis** abaixo — valem em quase toda UI.
2. Para a decisão em pauta, abra o eixo correspondente na tabela acima.
3. Trabalhando no app de investimentos, leia `references/projeto-investimentos.md`
   para o vocabulário e as regras que viram validação/estado.
4. Ao **revisar** uma UI, rode o **modo revisão** + o **checklist** do fim.
5. **Delegue** o que não é seu (mapa no fim) em vez de duplicar.

## Princípios inegociáveis

A espinha dorsal. São poucas porque são as que se aplicam quase toda vez; o resto é
profundidade nas referências.

### Nomear

**1. Mesmo conceito → mesmo nome, em toda a app, na língua do domínio.** Se numa tela
é "Ativo", não vire "papel"/"ação"/"ticker" na outra; use o termo que o usuário usa
(NN/g #2 e #4). Inconsistência de nome força o usuário a reaprender e a duvidar se é a
mesma coisa. O vocabulário canônico do projeto está em
[references/projeto-investimentos.md](references/projeto-investimentos.md).

**2. CTA = verbo + objeto.** "Adicionar ativo", "Registrar compra", "Atualizar
cotações" — nunca "OK", "Enviar", "Salvar" ou "Clique aqui" soltos. O rótulo deve
dizer **o que acontece ao acionar**. Você decide o padrão e o sentido do rótulo; o
polimento fino da frase é da `ux-copy`.

**3. Todo elemento é nomeado — inclusive o vazio e o erro.** Todo campo/controle tem
rótulo **visível e persistente** (placeholder não substitui rótulo). Estado vazio
nomeia o que está vazio + a próxima ação; erro nomeia **o problema + como corrigir** e
preserva o que o usuário digitou. Nada de área em branco muda nem "Ocorreu um erro".

### Aparecer

**4. Hierarquia por tamanho + peso + cor + espaço — não só tamanho.** O dado mais
importante da tela domina (maior, mais forte); os secundários recuam. Decida em
**escala de cinza primeiro**: se a hierarquia só funciona com cor, ela é frágil.
Use **camadas resumo → detalhe** (no máximo ~2 níveis de "expandir"); o frequente fica
na superfície, o avançado sob demanda.

**5. Toda tela que lê dados projeta os QUATRO estados desde o início:** **vazio**
(útil, com CTA) · **carregando** (skeleton que preserva o layout, nunca tela branca) ·
**erro** (linguagem simples + ação de recuperação) · **sucesso** (os dados, com
feedback de conclusão quando houve ação). Você decide o **conteúdo e a intenção** de
cada estado; a `react-frontend-engineer` faz o switch em React.

**6. Informação nunca depende só de cor.** Ganho/perda e qualquer status saem por
**cor + sinal (+/−) + ícone/seta** (ex.: `+R$ 1.234,56 ▲` verde, `−R$ 320,00 ▼`
vermelho), com alternativa textual para leitor de tela — exigência do projeto e da
WCAG 1.4.1. Dinheiro e percentual em **formato pt-BR único**, alinhados à direita, com
**dígitos tabulares** para a coluna escanear. Detalhe em
[references/aparecer.md](references/aparecer.md).

### Integrar

**7. Consistência de padrão e posição.** Mesmo tipo de ação → mesmo componente, mesmo
lugar, mesmo nome, em todas as telas; navegação idêntica em toda a app (NN/g #4). A
previsibilidade é o que deixa a interface "invisível".

**8. Previna o erro antes de submeter; confirme o irreversível.** Valide inline,
restrinja a entrada na origem (select em vez de texto livre, limites, data não futura),
desabilite o inválido **com motivo**. Toda ação destrutiva confirma nomeando o que
será afetado — e, quando possível, ofereça **desfazer** em vez de só confirmar
(NN/g #5 e #3).

**9. Sempre dê feedback de status; mostre, não faça lembrar.** Toda ação recebe
resposta visível em tempo razoável (carregando/sucesso/erro) — nunca silêncio
(NN/g #1). O que é preciso para agir fica **visível**, não na memória do usuário vindo
de outra tela (NN/g #6).

## Modo revisão (auditar usabilidade)

Quando o pedido é revisar/criticar a usabilidade de uma tela ou fluxo, percorra os
três eixos e rode o checklist abaixo. Reporte cada achado como:

**`arquivo:linha (ou tela/elemento)` — problema — correção concreta — eixo/heurística**,
com severidade 🔴 crítico (impede ou engana o uso) · 🟡 importante (atrito real) ·
🟢 polimento. Priorize o que quebra uma tarefa do usuário sobre preferência estética.

> Para *crítica de design visual* genérica existe a `design-critique`; aqui o foco é
> **uso**: nome claro, estado tratado, fluxo previsível, erro prevenido.

## Checklist verificável

O "gate" — objetivo o suficiente para conferir num diff ou numa tela.

**Nomear**
- [ ] Mesmo conceito tem o mesmo nome em todas as telas, no vocabulário do domínio.
- [ ] Todo CTA é verbo + objeto (não "OK/Enviar/Salvar" solto).
- [ ] Todo campo/controle tem rótulo visível (placeholder não conta).
- [ ] Estado vazio nomeia o vazio + CTA; erro diz como corrigir e preserva o input.

**Aparecer**
- [ ] O dado mais importante domina a hierarquia (sem depender só de cor/tamanho).
- [ ] Os quatro estados existem: vazio / carregando (skeleton) / erro / sucesso.
- [ ] Ganho/perda e status por cor **+ sinal + ícone**, com alternativa textual.
- [ ] Dinheiro/percentual em formato pt-BR único, à direita, com dígitos tabulares.

**Integrar**
- [ ] Navegação e padrões consistentes entre telas (mesma ação, mesmo lugar/nome).
- [ ] Validação **previne** o erro (inline, entrada restrita, inválido desabilitado).
- [ ] Ação destrutiva confirma (nomeando o alvo) e, quando dá, oferece desfazer.
- [ ] Toda ação tem feedback de status; nada exige lembrar dado de outra tela.

**Projeto (investimentos)** — ver [references/projeto-investimentos.md](references/projeto-investimentos.md)
- [ ] Venda não excede a posição na data (bloqueio + explicação) — RN-01/RN-07.
- [ ] Cotação indisponível mostra "último preço de DD/MM", sem quebrar a tela — RN-11/D-002.
- [ ] Lucro realizado é omitido (não "R$ 0,00" falso) enquanto a posição está aberta — RN-05.
- [ ] Tipos fechados (classe de ativo, tipo de provento) via seleção, nunca texto livre — RN-16.

## Mapa de delegação (não duplique estas skills)

Você é dono das **decisões de uso** (nomear/aparecer/integrar) e da **coerência**
entre telas. O que é especializado, aponte:

| Quando o foco é… | Delegue para |
|---|---|
| Redação fina do microcopy — a frase exata, o tom, a revisão de texto | `ux-copy` |
| Auditoria WCAG: contraste, ARIA, leitor de tela, ordem de foco/teclado | `accessibility-review` |
| Estética visual: tipografia, paleta, "não parecer template" | `frontend-design` |
| Tokens, naming e variantes/estados de um design system | `design-system` |
| Implementar em React: switch dos 4 estados, estado, data-fetching, `Intl`, modais | `react-frontend-engineer` |
| Spec de handoff design → dev | `design-handoff` |
| Escrever os testes de comportamento/estados (Vitest + Testing Library) | `tdd-react` |
| Planejar/conduzir pesquisa com usuários e sintetizar achados | `user-research` / `research-synthesis` |

Garanta sempre os **ganchos** que tornam o trabalho dessas skills possível: os quatro
estados existindo, ganho/perda por cor + sinal, rótulos ligados aos inputs, nomes
consistentes e foco gerenciável. Você decide a experiência; elas refinam, auditam,
estilizam e implementam cada parte.

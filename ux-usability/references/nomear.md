# Nomear — rótulos, CTAs, seções, estados, vocabulário

Como nomear elementos para que o usuário **entenda sem pensar**. Aqui está a decisão
(o padrão, o nome, a estrutura do texto). A **redação fina** — a frase exata, o tom,
a revisão final — é da `ux-copy`; aponte-a quando o trabalho virar copywriting.

## Índice
1. Vocabulário consistente (o nome do conceito)
2. CTAs e botões
3. Rótulos de campos
4. Títulos e seções
5. Estados vazios
6. Mensagens de erro
7. Tom e capitalização

## 1. Vocabulário consistente

A regra de maior alavancagem em nomeação: **um conceito = um nome, em toda a app**, e
esse nome é o que o usuário usa no mundo real (NN/g heurística #2 e #4). "Ativo" não
pode virar "papel" numa tela e "ação" noutra — o usuário passa a duvidar se é a mesma
coisa. Mantenha um glossário canônico (no projeto: `projeto-investimentos.md`) e nomeie
tudo a partir dele: telas, colunas, rótulos, mensagens.

Sinais de problema: a mesma entidade com dois nomes; jargão técnico que o negócio nunca
diz ("transação" no lugar de "operação", "stock" no lugar de "ativo"); sigla sem
expansão na primeira aparição.

## 2. CTAs e botões

- **Verbo + objeto.** "Adicionar ativo", "Registrar compra", "Excluir operação". O
  rótulo diz o resultado da ação. Evite "OK", "Enviar", "Submeter", "Salvar" e "Clique
  aqui" isolados — não dizem o que vai acontecer (NN/g — *3 I's of Microcopy*; *Better
  Link Labels*; Apple HIG → Writing: "quase sempre comece com um verbo").
- **Um botão = uma ação primária por contexto.** A ação principal em destaque; as
  secundárias visualmente mais leves.
- **Reduza incerteza quando o passo assusta.** Em ações de peso, um texto de apoio curto
  ("Você poderá revisar antes de confirmar") ou um rótulo que antecipa o próximo passo
  baixa a ansiedade (NN/g).

**Exemplos**
Input: botão que abre o formulário de nova compra → Output: **Registrar compra** (não "Novo" / "+").
Input: confirmar exclusão de um provento → Output: **Excluir provento** (não "OK" / "Sim").

## 3. Rótulos de campos

- **Rótulo visível e persistente** acima/ao lado do campo. Não use placeholder como
  rótulo: ele some ao digitar, prejudica memória e acessibilidade (Material Design →
  Text fields).
- **Placeholder complementa**, mostrando formato/exemplo ("dd/mm/aaaa", "PETR4").
- **Nomeie pelo dado, não pelo widget:** "Data da operação", não "Selecione". Em
  acessibilidade, o rótulo não inclui o tipo ("campo", "checkbox") nem o estado
  ("marcado") — isso o leitor de tela já anuncia (Apple HIG; Material).
- **Unidade no rótulo ou adorno** quando ajuda: "Quantidade", "Preço (R$)".

## 4. Títulos e seções

- O título de tela responde "onde estou"; o de seção agrupa dados relacionados com um
  nome do domínio ("Posições abertas", "Proventos recebidos").
- Agrupe pelo modelo mental do usuário, não pela tabela do banco.
- Evite títulos genéricos ("Informações", "Dados") — diga **quais** dados.

## 5. Estados vazios

Um bom empty state tem três partes (NN/g — *Empty States*; Refactoring UI):
1. **O que é / por que está vazio** — "Você ainda não cadastrou ativos."
2. **A próxima ação** — um CTA verbo+objeto: "Adicionar ativo".
3. (Opcional) uma dica de aprendizado ou link "Saiba mais".

Nunca deixe uma tabela vazia muda ou uma área em branco; e não escreva o vazio como se
fosse erro ("Nenhum dado encontrado" soa a falha).

**Exemplo** — carteira sem posições:
> **Sua carteira está vazia.** Registre sua primeira compra para acompanhar posição,
> preço médio e variação. → botão **Registrar compra**

## 6. Mensagens de erro

Regras testáveis (NN/g — *Error-Message Guidelines*; Material → Errors):
- **Diga o problema com precisão** — nunca "Ocorreu um erro" nem códigos crus.
- **Diga como corrigir** — a ação que resolve.
- **Linguagem simples**, tom respeitoso, sem culpar o usuário; ~7ª–8ª série de leitura.
- **Ancore ao campo** (inline) e marque com **ícone + cor** (não só cor).
- **Preserve o que foi digitado** — jamais limpe o formulário no erro.
- Quando há poucas saídas, **ofereça-as** ("Use uma data até hoje").

**Exemplos** (do domínio)
- Quantidade zero → "A quantidade deve ser maior que zero."
- Venda acima da posição → "Você tem 100 ações; não é possível vender 150 em 10/06."
- Cotação offline → "Cotação indisponível agora — exibindo o último preço de 12/04."

## 7. Tom e capitalização

- **Uma voz, tom que varia por contexto** (IBM Carbon → Voice & Tone): erros econômicos
  e diretos; vazios/sucesso amigáveis e completos.
- **Capitalização consistente** — adote *sentence case* (só a primeira maiúscula) em
  títulos, rótulos, menus e botões, conforme Material; aplique igual em toda a app.
- Sem jargão técnico na UI; escreva pensando que pode ser traduzido.

## Fontes
- NN/g — [3 I's of Microcopy](https://www.nngroup.com/articles/3-is-of-microcopy/) ·
  [Better Link Labels](https://www.nngroup.com/articles/better-link-labels/) ·
  [Error-Message Guidelines](https://www.nngroup.com/articles/error-message-guidelines/) ·
  [Empty States](https://www.nngroup.com/articles/empty-state-interface-design/)
- [Material Design — Style guide](https://m3.material.io/foundations/content-design/style-guide) ·
  [Text fields](https://m3.material.io/components/text-fields/guidelines)
- [Apple HIG — Writing](https://developer.apple.com/design/human-interface-guidelines/writing)
- [IBM Carbon — Content](https://carbondesignsystem.com/guidelines/content/overview/)
- Redação final do texto → skill `ux-copy`.

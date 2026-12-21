# Transcrição sintética — sessão de implementação (fixture de teste)

> Conversa fictícia para validar a convention-harvester. Mistura propositalmente:
> convenções genéricas (ADD), uma já codificada no CLAUDE.md do projeto (SKIP),
> uma vaga que precisa de reescrita, e feedback one-off que deve ser descartado.

---

**Usuário:** vamos implementar o cálculo de juros da fatura. mas antes — toda vez que
você for mexer num cálculo financeiro, escreve o teste que falha primeiro, não
quero código sem teste.

**Assistente:** Entendido. Vou começar pelo teste...

*(implementa)*

**Usuário:** boa. ah, e nessa função `CalculateInterest` aqui usa `decimal` não
`double`, dinheiro nunca em float.

**Assistente:** Corrigido para `decimal`.

**Usuário:** outra coisa, no geral: quando você terminar qualquer tarefa, sempre me
diz o que ficou faltando e qual o próximo passo. odeio achar que acabou e não
acabou.

**Assistente:** Combinado.

**Usuário:** e usa nomes em inglês no código, já falei isso antes né

**Assistente:** Sim, sigo isso.

**Usuário:** mais uma: você podia explicar melhor as coisas. tipo, quando sugere
uma mudança, fala por que.

**Assistente:** Vou justificar as recomendações.

**Usuário:** e antes de rodar qualquer migration que apaga coluna, para e me
pergunta. isso vale sempre, pra qualquer banco.

**Assistente:** Certo, confirmo antes de migrations destrutivas.

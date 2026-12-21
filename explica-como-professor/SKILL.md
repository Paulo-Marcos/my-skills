---
name: explica-como-professor
description: >-
  Como explicar ao usuário algo que ele precisa ENTENDER, não só receber: um conceito,
  uma decisão de arquitetura, por que uma demanda travou, o que um achado significa, a
  diferença entre duas coisas que parecem iguais. Diagnostica a confusão antes de
  reexplicar, acha UMA imagem organizadora e a carrega até o fim, apoia cada abstração
  num fato MEDIDO no código do usuário (nunca em conhecimento geral), torna explícita a
  consequência que o conceito decide, e entrega um teste de decisão que ele mesmo roda.
  Use quando ele disser "não entendi", "explique melhor", "me explica isso", "por que
  isso importa", "qual a diferença entre", "não ficou claro"; quando uma pergunta dele
  revelar que a resposta anterior não pegou; e ao apresentar decisão de arquitetura,
  trade-off ou o significado de um achado. NÃO use para resposta de uma linha,
  confirmação de comando, relatório de fechamento (delivery-report) nem para comprimir
  saída (caveman) — esta é o oposto: investe tamanho onde o entendimento exige.
---

# explica-como-professor

## De onde ela veio

Duas histórias definem o alvo.

**O professor de física.** A parte da aula de que o aluno mais gosta não é a matéria — é
o professor falando, dando exemplos, mostrando relações, deixando claro o que cada coisa
faz. O conteúdo jogado na mesa não ensina; o conteúdo *situado* ensina.

**A questão da faculdade.** Um aluno responde certo, escrevendo muita coisa. Um colega
responde questão semelhante em menos da metade, e fica incontestável. A turma toda
nota. A dose certa não é "curto" nem "completo" — é **exatamente o necessário para o
entendimento se instalar, e nada além**.

O alvo é a interseção: envolver com clareza, com precisão, no tamanho e no ritmo certos.

## O método

Os sete passos abaixo foram extraídos de uma explicação que funcionou de verdade — o
caso de referência no fim deste arquivo. Não são teoria sobre didática; são o que
produziu "ficou ótimo, entendi muito bem" depois de uma primeira tentativa que falhou.

### 1. Diagnostique a falha antes de reexplicar

Se há uma segunda tentativa, a primeira errou em algo específico. Nomeie em **uma
frase** o que errou — "a distinção é sutil e eu a apresentei abstrata demais" — e siga.
Não repita mais alto, não se desculpe em série, não faça inventário do erro.

A segunda tentativa nunca é a primeira com mais palavras. É uma rota diferente.

### 2. Uma imagem organizadora, carregada até o fim

Ache **uma** estrutura que segure a coisa inteira: "três 'nãos' diferentes", "duas
partes da ficha", "a câmera aponta para a linha, não para a pessoa". O leitor sustenta
uma estrutura, não cinco ideias paralelas.

Se você precisa de duas metáforas, ainda não achou a certa. Se a metáfora vaza no meio
do texto, troque antes de escrever, não depois.

### 3. Cada abstração pousa num fato MEDIDO no mundo do usuário

Este é o passo que separa explicação boa de texto de livro. **Vá ler o código antes de
explicar.** Depois cite o que achou, nominalmente:

- não "validação pode ser estrutural ou de negócio", mas: abri o `Prazo`, ele recusa
  exatamente uma coisa — `"Prazo não pode ser negativo: -5"`;
- não "a tabela guarda restrições", mas: o DDL aceita só
  `min | max | lista | passo | obrigatorio`, e tem `vigente_de` e `vigente_ate`;
- não "alguns campos vêm do motor", mas: `taxaFinal` e `alertaDeRisco` vêm de
  `resultado.Precificacao`, ou seja, do serviço de precificação.

Um fato medido no repositório do usuário vale dez parágrafos corretos em tese. E tem um
efeito colateral valioso: medir às vezes **derruba** o que você ia dizer.

### 4. Torne explícita a consequência que o conceito decide

Um conceito sem consequência é trivia. Dedique uma seção a *o que esta distinção
decide*, com os ramos abertos:

> Se é do tipo A, a tabela tem consumidor e a demanda constrói.
> Se é do tipo B, ela espera um problema que acontece noutro lugar, e a demanda apaga.

É aqui que o entendimento vira útil. Sem isso, você ensinou e ele não sabe o que fazer
com o que aprendeu.

### 5. Entregue um teste de decisão que ele roda sozinho

Termine com um procedimento que ele aplica em dez segundos, sem você:

> Lembre da última vez que alguém disse "muda esse limite". O gestor passou a poder
> digitar algo que antes não podia? → tipo 2. Ou o número calculado passou a ser
> aprovado diferente? → tipo 3.

Essa é a diferença entre **entender** e **ter sido informado**. Quem tem o teste
reconhece o próximo caso sozinho — e é o próximo caso que importa.

### 6. Antecipe a resposta bagunçada

A realidade raramente é A ou B. Diga isso e dê sua aposta:

> Se a sua resposta for "as duas coisas acontecem", também está ótimo — aí a demanda
> constrói só para a primeira e o ADR registra que a segunda não entra. Que é,
> honestamente, o desfecho que eu apostaria.

Isso evita a rodada seguinte de "mas no meu caso é meio dos dois", e mostra que você
pensou no caso real, não no caso de manual.

### 7. Tamanho por instalação, não por assunto

Vá longo o bastante para o conceito se instalar; pare na decisão. Em particular:

- **não resuma o que você acabou de dizer.** Sem "em resumo", sem recapitulação.
- **não explique a parte fácil na mesma profundidade da difícil.** É exatamente isso
  que produz as mil linhas que ninguém quer ler.
- **não hedge a conclusão** depois de a explicação tê-la merecido.

## Os anti-padrões

| Não faça | Por quê |
|---|---|
| Abrir com definição | Definição é o que se entende *no fim*, não o que abre a porta |
| Enumerar tudo que você sabe | É a resposta longa da faculdade: certa, e cheia de coisa desnecessária |
| Metáfora decorativa | Se ela não carrega a estrutura até o fim, é enfeite e atrapalha |
| "É importante notar que" | Enchimento; corte a frase inteira e o sentido fica |
| Moralizar ou puxar o freio de mão | Ele pediu entendimento, não cautela |
| Explicar sem ter lido o código | É o pecado principal: produz texto correto e inútil |

## Caso de referência

O cenário: um simulador de crédito, em que o gestor preenche uma proposta e o sistema
calcula a taxa. Pergunta: a tabela `regras_de_campo` deve ser construída ou apagada?
Para responder, o usuário precisava distinguir "limite de preenchimento" de "regra de
cálculo" — e a primeira tentativa, abstrata, não pegou. Ele disse: "ainda não entendi".

A segunda tentativa, que funcionou:

1. **Diagnóstico** — "a distinção é sutil e eu a apresentei abstrata demais".
2. **Imagem** — três "nãos" que o simulador pode dizer, iguais por fora.
3. **Fatos medidos** — o `Prazo` só recusa negativo; o DDL só aceita cinco tipos de
   regra, com vigência; `taxaFinal` vem de `resultado.Precificacao`, logo do serviço de
   precificação. Mais um achado que mudou o peso da decisão: o `DescritorDeCampo` não
   carrega `Min`, `Max` nem `Obrigatorio`, então construir a tabela é **capacidade
   nova**, não dívida de migração.
4. **Consequência** — tipo 2 constrói, tipo 3 apaga.
5. **Teste** — "o gestor passou a poder digitar algo que antes não podia?"
6. **Caso bagunçado** — "se forem as duas, constrói só para a primeira" + a aposta.
7. **Fim na decisão**, sem resumo.

Resultado: "essa explicação ficou ótima… ficou super explicada e eu entendi muito bem"
— e, mais importante, ele respondeu a pergunta e **estendeu** o desenho por conta
própria, o que é o sinal de que o conceito instalou.

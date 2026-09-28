# Integrar — consistência, navegação, prevenção de erro, heurísticas

Como os elementos se **encaixam no todo** para que a app seja previsível e o usuário
não precise reaprender a cada tela. Este eixo é ancorado nas **10 heurísticas de
usabilidade de Nielsen** — o checklist de usabilidade mais citável que existe.

## Índice
1. As 10 heurísticas (e como aplicar aqui)
2. Consistência e padrões
3. Arquitetura de informação e navegação
4. Prevenção de erro e ações destrutivas
5. Nomeação de componentes/tokens (ponte p/ design-system)

## 1. As 10 heurísticas de Nielsen

Use como lente ao projetar e como pauta ao revisar:

1. **Visibilidade do status do sistema** — toda ação tem feedback visível em tempo
   razoável (carregando/sucesso/erro). Nunca silêncio.
2. **Correspondência com o mundo real** — termos e ordem do domínio do usuário
   ("preço médio", "proventos"), não jargão de sistema.
3. **Controle e liberdade do usuário** — saídas claras: cancelar, voltar, **desfazer**;
   nunca prenda o usuário num beco.
4. **Consistência e padrões** — interno (mesmo conceito → mesmo nome/forma/lugar) e
   externo (convenções que o usuário já conhece).
5. **Prevenção de erro** — elimine a condição de erro na origem; melhor que uma boa
   mensagem é o erro que não acontece.
6. **Reconhecer em vez de lembrar** — deixe opções, dados e ações **visíveis**; não
   force lembrar informação de outra tela.
7. **Flexibilidade e eficiência** — aceleradores e bons defaults para o usuário
   recorrente, sem atrapalhar o novato.
8. **Estética e design minimalista** — remova o irrelevante que compete com o essencial
   (casa com a hierarquia em `aparecer.md`).
9. **Ajudar a reconhecer, diagnosticar e recuperar de erros** — mensagens em linguagem
   simples, com a saída (ver `nomear.md` §6).
10. **Ajuda e documentação** — quando necessária, buscável, focada na tarefa, no momento
    do uso.

## 2. Consistência e padrões

- **Mapa de consistência**: o mesmo conceito tem, em toda a app, o mesmo **nome**
  (eixo Nomear), a mesma **forma** (componente), a mesma **posição** e o mesmo
  **comportamento**. Um "Excluir" que às vezes confirma e às vezes não quebra a
  confiança.
- Siga convenções de plataforma/indústria (ícones, posição de ações, atalhos) para o
  usuário **transferir** conhecimento, não reaprender (NN/g #4; *Design Systems 101*).
- Quando o projeto tem um design system, herde dele; novos padrões só quando há lacuna
  real (decisão de tokens/variantes → `design-system`).

## 3. Arquitetura de informação e navegação

- **Navegação idêntica em todas as telas** — mesma barra, mesma posição, rótulos
  claros e do domínio. O usuário sabe sempre "onde estou" e "como volto".
- Agrupe a informação pelo **modelo mental** do usuário (tarefas e entidades do
  negócio), não pela estrutura do banco.
- Mostre **localização** (item ativo no menu, breadcrumb quando há profundidade).
- Itens frequentes ao alcance; raros, um nível abaixo (casa com camadas em `aparecer.md`).

## 4. Prevenção de erro e ações destrutivas

A heurística #5 em prática (e a regra de UX do projeto):

- **Valide na origem**: select em vez de texto livre para domínios fechados; máscara e
  tipo de input adequados; limites (qtd > 0, data não futura); maiúsculas automáticas
  onde o dado exige (ticker).
- **Desabilite o impossível com motivo** acessível (botão de enviar inativo enquanto o
  formulário é inválido, dizendo o que falta).
- **Valide inline** (no blur/submit), com mensagem ancorada ao campo; foque o primeiro
  campo inválido.
- **Ação destrutiva confirma**, nomeando o que será afetado e a consequência; o botão de
  confirmação é distinto e não é o foco inicial em casos graves. Quando possível,
  **desfazer** (undo via toast) é mais humano que um diálogo a cada vez (NN/g #3).
- O comportamento acessível do diálogo (foco preso, `Esc`, retorno de foco) é gancho de
  implementação → `react-frontend-engineer`; a auditoria → `accessibility-review`.

## 5. Nomeação de componentes/tokens

Para coerência de código junto da de UI: nomes previsíveis e por função
(`EmptyState`, `ErrorBanner`, `MoneyCell`), padrão único de tokens
(`[categoria]-[modificador]`). Profundidade e governança de design system → `design-system`;
aqui só garanta que o **nome reflete a função** e segue um padrão único.

## Fontes
- NN/g — [10 Usability Heuristics](https://www.nngroup.com/articles/ten-usability-heuristics/) ·
  [Design Systems 101](https://www.nngroup.com/articles/design-systems-101/)
- [UXPin — Design System Naming Conventions](https://www.uxpin.com/studio/blog/design-system-naming-conventions/)
- Implementação de modais/foco/validação em React → `react-frontend-engineer`;
  auditoria WCAG → `accessibility-review`.

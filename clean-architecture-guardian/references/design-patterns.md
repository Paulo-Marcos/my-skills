# Design patterns — escolher pelo problema, rejeitar pelo exagero

Um padrão é resposta a uma **dor demonstrada**, não a uma previsão. Use este mapa
para (a) sugerir o padrão certo quando a dor existe e (b) **rejeitar** o padrão
quando é cerimônia sem ganho. Em achados, sempre nomeie a dor concreta que
justifica o padrão; sem dor, a recomendação é overengineering.

## Mapa: problema → padrão → quando NÃO usar

| Dor recorrente no código | Padrão | Quando NÃO usar (alerta de overengineering) |
|---|---|---|
| Algoritmos intercambiáveis escolhidos em runtime; `switch` por tipo que cresce | **Strategy** | 1-2 variantes fixas que nunca mudam → `if`/lambda basta |
| Comportamento muda conforme o estado interno (workflow/ciclo de vida) | **State** | Um booleano não vira hierarquia de classes |
| Criar objeto sem fixar a classe concreta; escolher subtipo por entrada | **Factory Method / Abstract Factory** | Tipo único e estável → `new` é suficiente |
| Integrar API externa/legada (ex.: provedor de cotações) atrás da sua interface | **Adapter** (porta + adaptador) | API que você controla e já encaixa → indireção inútil |
| Acrescentar responsabilidade (log, cache, retry) sem explosão de subclasses | **Decorator** | Só um comportamento extra → inline ou middleware |
| Uma mudança precisa notificar muitos dependentes (eventos, UI) | **Observer / pub-sub** | Chamada direta simples → indireção atrapalha o debug |
| Abstrair persistência; acesso a agregados como coleção | **Repository** | Envolver um ORM que já é repositório → passthrough vazio |
| Regras de negócio/consulta combináveis e reutilizáveis | **Specification** | Um `Where` simples → cerimônia; use quando regras compõem |
| Esconder um subsistema complexo atrás de uma entrada única | **Facade** | Facade de uma classe só → um hop a mais |
| Construir objeto complexo passo a passo / muitos opcionais | **Builder** | 2-3 params → construtor/initializer é mais claro |
| Trocar recurso pesado/remoto transparentemente (lazy, cache, acesso) | **Proxy** | Decorator ou DI já resolve → não proxie |
| Tratar item e composição de itens de forma uniforme (árvores) | **Composite** | Dados que não são recursivos → não force |
| Operação sobre tipos variados sem poluir os tipos | **Visitor** | Conjunto de tipos que muda muito → rígido; costuma ser smell |
| Desacoplar pedido de execução / fila / undo | **Command** | Embrulhar todo método "por via das dúvidas" |

## Heurística de decisão (use antes de sugerir)

1. **Qual é a dor exata?** Duplicação, rigidez (toda mudança edita o mesmo
   ponto), ou um segundo/terceiro variante real? Se não há dor, não há padrão.
2. **Regra do três.** Um caso: escreva direto. Dois: aceite a leve duplicação.
   Três: agora o padrão paga — refatore *para* ele. Antecipar antes disso é
   *speculative generality* (o smell oposto).
3. **O mais simples que passa nos testes.** Função, lambda, injeção de uma
   interface pequena — muitas vezes resolvem o que pareceria pedir um padrão GoF.
4. **O padrão melhora a testabilidade?** Strategy/Adapter/Repository costumam
   melhorar (isolam o variável/externo). Se o padrão só adiciona indireção sem
   ganho de teste ou clareza, rejeite.
5. **Custa o quê?** Toda indireção cobra leitura e navegação. O ganho (extensão,
   teste, troca de detalhe) precisa superar esse custo.

## Padrões que merecem cautela extra

Estes resolvem problemas reais, mas são os campeões de adoção prematura. Antes de
recomendá-los, **pare e pesquise / apresente trade-offs** (ver a seção "pontos
críticos" do SKILL.md), e respeite regras de projeto que os restrinjam:

- **CQRS** — separar leitura/escrita só compensa com assimetria real de carga ou
  de modelo. Em CRUD simples, dobra o código sem ganho.
- **Event Sourcing** — poderoso e caro; exige necessidade de auditoria/replay
  comprovada. Raramente certo no MVP.
- **Repositório genérico** (`IRepository<T>` para tudo) — vaza capacidade que nem
  todo agregado quer e tende a virar um ORM dentro do ORM. Prefira repositórios
  específicos por agregado raiz.
- **Mediator/bus interno** num app pequeno — indireção que esconde o fluxo.
  Chamada direta de handler é mais legível até a complexidade pedir o contrário.

## Como apresentar uma recomendação de padrão

Em um achado, escreva:
- **Dor:** o sintoma concreto (ex.: "`switch` por `PaymentType` editado 3× no
  último mês").
- **Padrão:** o nome e por que encaixa.
- **Antes → depois:** o esqueleto mínimo (não o catálogo inteiro).
- **Custo/alternativa mais simples:** o que se perde e quando *não* valeria.

Se o padrão for de outro domínio (ex.: Repository/Specification como bloco
tático de DDD), detecte aqui e **delegue a modelagem** a `ddd-implementation`.

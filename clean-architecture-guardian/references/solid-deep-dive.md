# SOLID — detecção e correção (com antes → depois)

Use quando precisar justificar um achado SOLID ou mostrar a refatoração. Cada
princípio traz: os smells observáveis, o fix canônico e um par antes/depois (C#
no backend, TypeScript/React no frontend). Os exemplos são mínimos de propósito —
adapte ao código real, não copie literalmente.

Índice:
1. SRP — Responsabilidade Única
2. OCP — Aberto/Fechado
3. LSP — Substituição de Liskov
4. ISP — Segregação de Interface
5. DIP — Inversão de Dependência
6. Coesão, tamanho e acoplamento (corolários)

---

## 1. SRP — Single Responsibility Principle

**Definição operacional:** uma classe/módulo deve ter **um motivo para mudar** —
um eixo de variação, um stakeholder. Não é "faz uma coisa", é "muda por uma razão".

**Smells:**
- O mesmo método mistura I/O (DB/HTTP/arquivo/console) com regra de negócio.
- Nome coletor vago: `Manager`, `Helper`, `Util`, `Processor`, `*Service` que cresce sem fim.
- Métodos não relacionados convivem; dois motivos distintos editam a classe.
- Função longa com seções comentadas ("// valida", "// calcula", "// salva").

**Fix:** Extrair Classe / Extrair Método; mover o efeito colateral para trás de
uma porta; deixar a regra pura.

**Antes (C#) — cálculo + persistência + e-mail no mesmo método:**
```csharp
public class OrderService {
    public void Place(Order order) {
        if (order.Items.Count == 0) throw new Exception("empty");
        var total = order.Items.Sum(i => i.Price * i.Qty);   // regra
        order.Total = total;
        _db.Orders.Add(order); _db.SaveChanges();            // I/O
        _smtp.Send(order.CustomerEmail, "Pedido criado");    // I/O
    }
}
```
**Depois — domínio puro + orquestração fina + portas:**
```csharp
// Domain: a regra mora no agregado
public sealed class Order {
    public Money CalculateTotal() => Items.Aggregate(Money.Zero, (a, i) => a + i.Subtotal());
    public void EnsurePlaceable() { if (Items.Count == 0) throw new DomainException("empty"); }
}
// Application: só orquestra (load → 1 método de domínio → save → evento)
public sealed class PlaceOrderHandler(IOrderRepository repo, INotifier notifier) {
    public async Task Handle(PlaceOrder cmd) {
        var order = cmd.ToOrder();
        order.EnsurePlaceable();
        order.SetTotal(order.CalculateTotal());
        await repo.Add(order);
        await notifier.OrderPlaced(order.Id);   // porta; impl. na Infra
    }
}
```

**Antes (React/TS) — componente que busca, formata e renderiza:**
```tsx
function UserCard({ id }: { id: string }) {
  const [u, setU] = useState<User>();
  useEffect(() => { fetch(`/api/users/${id}`).then(r => r.json()).then(setU); }, [id]);
  const fullName = u ? `${u.first} ${u.last}`.toUpperCase() : "";
  return <div>{fullName}</div>;
}
```
**Depois — dado, lógica e view separados:**
```tsx
// hook: fetch (efeito)            // pura: formatação            // view: só renderiza
const useUser = (id: string) => useQuery(["user", id], () => api.getUser(id));
const formatName = (u: User) => `${u.first} ${u.last}`.toUpperCase();
function UserCard({ id }: { id: string }) {
  const { data: u } = useUser(id);
  return <div>{u ? formatName(u) : ""}</div>;
}
```

---

## 2. OCP — Open/Closed Principle

**Definição operacional:** aberto para extensão, fechado para modificação — você
adiciona comportamento criando código novo, sem editar (e arriscar quebrar) o já
testado.

**Smells:**
- `switch`/`if-else` sobre um `enum`/`type` que cresce a cada novo caso.
- Toda nova variação obriga a abrir a mesma classe.

**Fix:** Substituir Condicional por Polimorfismo (Strategy/State); mapear
tipo → implementação por injeção.

**Antes (C#):**
```csharp
public decimal Fee(PaymentType t, decimal amt) => t switch {
    PaymentType.Pix   => 0,
    PaymentType.Card  => amt * 0.03m,
    PaymentType.Boleto=> 2.50m,
    _ => throw new ArgumentOutOfRangeException()   // novo tipo = editar aqui
};
```
**Depois — Strategy resolvida por DI:**
```csharp
public interface IFeePolicy { PaymentType Type { get; } Money Fee(Money amount); }
public sealed class CardFee : IFeePolicy { /* ... */ }   // novo tipo = nova classe
public sealed class FeeCalculator(IEnumerable<IFeePolicy> policies) {
    public Money Fee(PaymentType t, Money amt) =>
        policies.Single(p => p.Type == t).Fee(amt);
}
```

> Cuidado para não cair no extremo oposto: 2 casos fixos que nunca mudam não
> justificam a maquinaria de Strategy. OCP rende quando a variação é real e
> recorrente.

---

## 3. LSP — Liskov Substitution Principle

**Definição operacional:** todo lugar que usa o tipo base deve funcionar com
qualquer subtipo, sem saber qual é.

**Smells:**
- Override que lança `NotSupportedException` (`ReadOnlyList.Add`).
- Subtipo rejeita entradas que a base aceitava (pré-condição mais forte) ou
  devolve menos garantia (pós-condição mais fraca).
- Chamadores fazem `if (x is SubtipoEspecífico)` para tratar um caso à parte.

**Fix:** trocar herança por composição/delegação; segregar a interface para que
cada implementação honre o contrato inteiro; modelar o que é realmente comum.

**Antes (C#) — o clássico Quadrado/Retângulo:**
```csharp
public class Rectangle { public virtual int Width set; public virtual int Height set; }
public class Square : Rectangle {                 // quebra LSP
    public override int Width { set { base.Width = base.Height = value; } }
}
// código que esperava ajustar só a largura agora muda a altura também → surpresa
```
**Depois — sem herança forçada; cada forma honra `Area`:**
```csharp
public interface IShape { int Area(); }
public sealed class Rectangle(int w, int h) : IShape { public int Area() => w * h; }
public sealed class Square(int side) : IShape   { public int Area() => side * side; }
```

---

## 4. ISP — Interface Segregation Principle

**Definição operacional:** ninguém deve ser obrigado a depender de métodos que
não usa. Interfaces pequenas, por papel.

**Smells:**
- Interface "gorda" cujos implementadores deixam métodos vazios/`NotImplemented`.
- Um cliente importa a interface mas chama só 1-2 membros.

**Fix:** Extrair Interface por papel.

**Antes (C#):**
```csharp
public interface IRepository<T> {
    T Get(int id); void Add(T e); void Update(T e); void Delete(int id);
    IEnumerable<T> Query(string sql);   // relatório só-leitura não quer escrita
}
```
**Depois:**
```csharp
public interface IReader<T> { T Get(int id); }
public interface IWriter<T> { void Add(T e); void Update(T e); void Delete(int id); }
// um read model depende só de IReader<T>; ninguém implementa o que não precisa
```

**Frontend (TS):** um componente que recebe um objeto enorme de props mas usa três
campos viola ISP do ponto de vista do consumidor — passe só o que ele usa, ou
modele props por papel.

---

## 5. DIP — Dependency Inversion Principle

**Definição operacional:** módulos de alto nível (política/negócio) não dependem
de módulos de baixo nível (detalhe/infra); ambos dependem de abstrações, e a
**abstração pertence ao alto nível**. É a regra-mãe da arquitetura.

**Smells:**
- Domínio/serviço dá `new` em classe concreta de infra (`new SqlConnection`,
  `new HttpClient`, `new SmtpClient`).
- Camada de domínio tem `using`/`import` do namespace de Infrastructure/UI.
- A interface está definida junto da implementação concreta (infra "dona" da
  abstração), não no domínio.

**Fix:** definir a **porta no domínio**, injetar via construtor, implementar o
**adaptador na infra**.

**Antes (C#):**
```csharp
public class PriceUpdater {                         // alto nível
    private readonly HttpClient _http = new();       // depende do detalhe concreto
    public async Task<decimal> Latest(string ticker) =>
        decimal.Parse(await _http.GetStringAsync($"https://quotes.example.com/...{ticker}"));
}
```
**Depois — porta no domínio, adaptador na infra:**
```csharp
// Domain (porta): o domínio diz o que precisa, não como
public interface IQuoteProvider { Task<Money> Latest(Ticker ticker); }
// Application/Domain usa a abstração
public sealed class PriceUpdater(IQuoteProvider quotes) { /* ... */ }
// Infrastructure (adaptador): o detalhe concreto vive aqui
public sealed class HttpQuoteProvider(HttpClient http) : IQuoteProvider { /* ... */ }
```

**Frontend (TS):** a lógica de feature não deve importar `axios`/`fetch`
diretamente; dependa de uma interface de cliente (`QuoteApi`) e injete a
implementação. Isso mantém a feature testável com um fake.

Para **provar** que essa fronteira não é violada por engano, automatize com um
teste de arquitetura — veja [enforcement-backend.md](enforcement-backend.md) e
[enforcement-frontend.md](enforcement-frontend.md).

---

## 6. Coesão, tamanho e acoplamento (corolários práticos)

Não são letras do SOLID, mas é o que você mede ao avaliar "classe pequena, uma
responsabilidade, fácil de expandir":

- **Construtor com muitas dependências (>~4):** sinal de que a classe faz coisas
  demais → quebrar por responsabilidade (corolário de SRP).
- **Função longa / muitos níveis de indentação:** extrair métodos com nome de
  intenção; cada um deve caber na cabeça.
- **Parâmetro booleano de controle de fluxo** (`doX(true)`): geralmente a função
  faz duas coisas → separe em duas.
- **Feature envy:** método usa mais dados de outra classe que da própria → mova-o
  para onde os dados estão.
- **Acoplamento por tipo concreto** em vez de abstração → injete a interface.
- **Dependência circular entre módulos/camadas** → quebra a direção; extraia uma
  abstração comum ou reposicione o código. Detecte com os linters dos
  `enforcement-*`.

A meta é sempre a mesma: **pequeno, com um motivo para mudar, e estendível por
adição**. Quando o código já está assim, diga — e aponte a próxima melhoria de
maior valor.

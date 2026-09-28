# Anti-Patterns Reference

Use this when reviewing or refactoring code. Each entry: the smell, why it hurts,
and the concrete fix. These are the failure modes DDD exists to prevent — catching
them is most of the value of applying DDD at all.

---

## 1. Anemic Domain Model (the cardinal sin)

**Smell:** entities are bags of public getters/setters with no behavior; all the
logic lives in "service" classes that read an object, mutate its fields, and save
it.

**Why it hurts:** the rules that define the concept are scattered across services,
so the same invariant gets re-checked (or forgotten) in many places, and you can
put an object into an invalid state from anywhere. The "object model" is really a
relational schema wearing a costume.

**Fix:** move each mutation behind a method on the entity/aggregate that enforces
the rule. Instead of `order.status = "Shipped"` from a service, write
`order.ship()` which checks the order is paid first and raises `OrderShipped`.
Make setters private; expose intent-named methods.

```
// before (anemic)                          // after (rich)
order.status = Status.Shipped;              order.ship();   // validates "paid", raises event
orderRepo.save(order);                      orderRepo.update(order);
```

---

## 2. Primitive Obsession

**Smell:** domain concepts travel as `string`, `int`, `bool`; the same validation
(email format, non-negative amount) is duplicated wherever the primitive is used.

**Fix:** wrap the concept in a self-validating value object (`Email`, `Money`,
`Quantity`). Validate once, in the constructor; an invalid instance becomes
unrepresentable. See [code-templates.md](code-templates.md) §3.

---

## 3. Fat / God Aggregate

**Smell:** one aggregate root owns large collections of other entities and loads
a huge object graph; concurrent updates constantly conflict.

**Why it hurts:** violates Vernon's "small aggregates" rule — performance and
locking suffer, and the boundary no longer reflects a real consistency need.

**Fix:** split it. Keep in the aggregate only what must be transactionally
consistent together. Move the rest into separate aggregates referenced by id, and
coordinate changes across them with domain events.

---

## 4. Cross-Aggregate Transaction

**Smell:** one handler loads two different aggregate roots, mutates both, and
saves both in a single transaction.

**Why it hurts:** couples two consistency boundaries, enlarges locks, and breaks
the "one aggregate per transaction" rule that keeps aggregates independent.

**Fix:** mutate one aggregate, commit, and raise a domain event; a handler then
updates the second aggregate in its own transaction (eventual consistency). If two
things truly must change atomically, that's a signal they belong in the *same*
aggregate — reconsider the boundary.

---

## 5. Object Reference Between Aggregates

**Smell:** `class Order { Customer customer; }` — an aggregate holds a direct
object reference to another aggregate.

**Fix:** store the id: `class Order { CustomerId customerId; }`. Load the other
aggregate through its own repository when you actually need it. This keeps each
aggregate loadable and savable in isolation.

---

## 6. Repository for a Non-Root

**Smell:** a repository exists for a child entity (`OrderLineRepository`) that
lives inside an aggregate.

**Why it hurts:** it lets outside code reach into the aggregate and mutate a child
directly, bypassing the root's invariants.

**Fix:** delete it. Load the aggregate root via its repository and navigate to the
child through the root, which keeps the invariants enforced.

---

## 7. Business Logic in the Application/Controller Layer

**Smell:** a handler or controller contains an `if` about a *business* condition
("if the user is premium and the cart total exceeds…").

**Why it hurts:** the rule now lives outside the model, so it's invisible to
anyone reading the domain and easy to contradict elsewhere.

**Fix:** push the decision into the entity/aggregate as a method that returns a
`Result`. The handler should read as: load → call one domain method → save. The
controller should read as: map request → dispatch → map response. (Input-shape
validation — required fields, string length — is *not* business logic and
correctly lives in the validator.)

---

## 8. Framework / ORM Leaking into the Domain

**Smell:** the Domain imports an ORM base class, a persistence annotation, an HTTP
request type, or a DI framework attribute.

**Why it hurts:** the domain can no longer be tested or reasoned about in
isolation, and it's now welded to a technology choice.

**Fix:** keep the domain plain. Map between domain objects and persistence rows in
a mapper inside Infrastructure. Define ports (interfaces) in the inner layer and
implement adapters outside. If the ORM needs a parameterless constructor, give it
a private one rather than reshaping the model around the tool.

---

## 9. Single Canonical Model (ignoring bounded contexts)

**Smell:** one giant `User` (or `Product`) class tries to serve every part of the
system; it has dozens of fields, half irrelevant to any given use.

**Why it hurts:** the same word means different things in billing, shipping, and
support; forcing one model creates a perpetually-contested mega-class.

**Fix:** let each bounded context have its own model with the same name meaning
what *that* context needs (`billing.Customer` vs `support.Customer`). Translate
between them at the boundary with an anti-corruption layer when they integrate.

---

## 10. Over-Applying DDD (ceremony for CRUD)

**Smell:** a simple lookup table or a generic subdomain (e.g. basic config) gets
the full treatment — aggregates, domain events, repositories, value objects for
every field.

**Why it hurts:** DDD's tactical patterns cost code and cognition; spent where
there's no real invariant or competitive value, they're pure overhead.

**Fix:** reserve the rich tactical modeling for the **core domain** — the part
that's genuinely complex and differentiating. For plain CRUD and generic
subdomains, a thin service over the data is fine. Matching the ceremony to the
problem is itself good DDD.

---

## Quick review pass

When handed a diff or a file to review, scan in this order — it surfaces the
highest-impact problems first:

1. Does the Domain import any framework/ORM/HTTP type? (→ #8)
2. Are there entities with no methods, only getters/setters? (→ #1)
3. Are domain `if`s sitting in handlers/controllers? (→ #7)
4. Do primitives carry validated domain meaning? (→ #2)
5. Does any transaction touch two aggregates, or any aggregate hold another by
   object reference? (→ #4, #5)
6. Are there repositories for non-roots? (→ #6)
7. Is the tactical machinery proportionate to the problem? (→ #3 over-large, #10
   over-applied)

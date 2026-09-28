---
name: ddd-implementation
description: >-
  Implements features using Domain-Driven Design tactical patterns on a
  Clean/Hexagonal layered architecture. Trigger ONLY in a DDD context: when the
  project adopts DDD / Clean Architecture / Hexagonal / Ports & Adapters / Onion,
  or the task explicitly involves DDD building blocks — aggregate, aggregate root,
  entity, value object, domain event, domain service, repository as a domain port,
  bounded context, ubiquitous language, or CQRS use cases (command/query handlers).
  Use it to scaffold a DDD project, add a feature to a DDD codebase, model an
  invariant, decide which building block fits, place files in the layers, or
  refactor anemic code into a rich domain model. Do NOT trigger for plain CRUD,
  generic scripting, or ordinary "clean up this code" / "structure my project"
  requests that do not adopt DDD. Language-agnostic (C#/.NET, TypeScript, Java,
  Python, Go); full code and structure live in the reference files.
---

# DDD Implementation

Turn business requirements into a **well-layered, behavior-rich domain model** —
not data classes with logic smeared across controllers and services. Decide which
building block fits, where the file goes, and what shape the code takes, then
write it. Be opinionated; when the project already has conventions, follow them
and let this skill fill the gaps.

The references hold the depth — keep this file as the decision map and reach for
them when acting:

- **Scaffolding a project / unsure where a file goes** →
  [references/folder-structure.md](references/folder-structure.md)
- **Writing an entity / VO / aggregate / repository / handler** →
  [references/code-templates.md](references/code-templates.md)
- **Reviewing or refactoring existing code** →
  [references/anti-patterns.md](references/anti-patterns.md)
- **Where the structure comes from** →
  [references/inspiration.md](references/inspiration.md)

## The rule everything hangs on: dependencies point inward

Four layers; each may depend only on the ones inside it. **The Domain depends on
nothing** — no framework, ORM, HTTP, or DB driver. That purity is what makes the
model testable and durable; everything else is a swappable detail.

```
Presentation (controllers, thin)  ─┐
  Application (use cases, orchestration only)  ─┐
    Domain (model + rules, depends on NOTHING)   │
  Infrastructure (DB, repo impls, email, JWT) ──┘  implements ports defined inward
```

If a framework/ORM/HTTP type ever appears in the Domain, the dependency is
pointing the wrong way: define an **interface (port)** in the inner layer and
**implement it (adapter)** in Infrastructure. Wiring details:
[folder-structure.md](references/folder-structure.md) §5.

## Folder structure: two organizing patterns

Full trees and per-language mapping are in
[folder-structure.md](references/folder-structure.md). The whole layout follows
from two rules:

- **Domain = aggregate-per-folder.** One folder per aggregate root, holding the
  root, its child entities, its value objects, its errors, and an `events/`
  subfolder. Shared base types in `common/`.
- **Application = use-case-per-folder** (CQRS). One folder per use case under
  `feature/commands|queries/`, holding the command/query + handler + validator
  colocated. Ports (repository interfaces, clock, etc.) in `common/interfaces/`.

Putting everything for one concept in one place keeps boundaries physically
visible and stops aggregates from quietly growing into each other.

## Building blocks: decision rules

Reach for each based on its *when*; copy the exact shape from
[code-templates.md](references/code-templates.md).

- **Value Object** — *default for any concept defined by its attributes, not an
  identity* (Money, Email, DateRange). Immutable, equality by value, validates
  itself in the constructor so an invalid instance can't exist, behavior returns
  new instances. This is the highest-leverage habit: it kills primitive obsession
  and gives every small rule a home.
- **Entity** — *when identity matters and the thing has a lifecycle* (two objects
  with equal fields are still distinct). Equality by id; **behavior lives on the
  entity** as intent-named methods (`reminder.dismiss()`), not in a service.
- **Aggregate & Aggregate Root** — *the consistency boundary.* A cluster treated
  as one unit, with the root as the only outside entry point. Apply Vernon's four
  rules: (1) keep only true invariants inside one boundary; (2) keep aggregates
  small (root + value objects); (3) reference other aggregates **by id**, never by
  object; (4) update one aggregate per transaction and coordinate the rest with
  domain events. The root enforces the invariant before mutating and raising.
- **Domain Event** — *a past-tense fact other parts must react to*
  (`SubscriptionCanceled`). The aggregate raises it; a handler in
  `application/.../events/` reacts (read model, email, or another aggregate in its
  own transaction). This is how rule 4 works without cross-aggregate transactions.
- **Repository** — *load/persist whole aggregate roots only* (never child
  entities). Interface is a **port** inward; implementation is an **adapter** in
  Infrastructure; it returns full aggregates and never leaks ORM types inward. One
  per aggregate root.
- **Application Service / Use-Case Handler** — *thin orchestration:* load the
  aggregate, call the **one** domain method, save, let events dispatch. **No
  business rules here** — a business `if` in a handler belongs on the aggregate.
- **Result / Error** — domain methods and handlers that can *legitimately fail*
  return a `Result<T>` with a typed error; exceptions are for the genuinely
  unexpected. Failure belongs in the signature so callers can't ignore it.
- **Domain Service / Factory / Specification** — situational; reach for them only
  when earned (logic spanning two aggregates; complex construction; a reused
  predicate). If unsure, start with the entity/aggregate and extract later.

## Triggers: smells that should make you act

- A controller/handler holds a **business** `if` → move the decision onto the
  entity/aggregate.
- An entity is **all getters/setters, no methods** (anemic) → push behavior onto
  it.
- A **primitive** carries domain meaning and gets validated in many places → make
  a value object.
- One transaction **saves two aggregates** → split: one write + a domain event.
- An aggregate holds another **by object reference** → replace with an id.
- A **repository for a non-root** exists → remove it; load the root and navigate.
- A **framework/ORM import** sits in the Domain → invert into port + adapter.
- Names use **technical jargon** the business never says → rename to the
  ubiquitous language.

Details and fixes: [anti-patterns.md](references/anti-patterns.md).

## Workflow: scaffolding a feature

1. **Clarify the language and the invariant** — the concept, the rule that must
   always hold, the past-tense event, in the words the business uses.
2. **Locate the aggregate** — existing or new? Apply "true invariant in one
   boundary".
3. **Domain first** — value objects, the root method enforcing the invariant, the
   errors holder, the event.
4. **Port** — add/extend the repository interface for the root.
5. **Application** — the use-case folder: command/query, handler (orchestration
   only), input validator.
6. **Infrastructure** — repository adapter and event handler.
7. **Presentation** — a thin controller mapping request → command and `Result` →
   response.
8. **Tests** — unit-test the invariant directly (the domain has no dependencies);
   test the handler with a fake repository.

Don't generate placeholder files for blocks the feature doesn't need, and don't
apply tactical machinery to plain CRUD or a generic subdomain — over-application
is itself an anti-pattern. Match the ceremony to the problem.

## Final checklist

- [ ] Domain imports zero frameworks/ORM/HTTP types.
- [ ] Every business rule lives on an entity/aggregate/value object.
- [ ] No primitive carries domain meaning where a value object belongs.
- [ ] Aggregates are small; cross-aggregate links by id; one transaction per
      aggregate.
- [ ] Repositories exist only for roots; interfaces point inward.
- [ ] Handlers only orchestrate; expected failures flow through `Result`.
- [ ] Names match the ubiquitous language.
- [ ] Layout follows aggregate-per-folder and use-case-per-folder.

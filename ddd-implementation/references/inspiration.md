# Inspiration & Credits

The folder structure and the cross-cutting conventions in this skill —
aggregate-per-folder in the Domain, use-case-per-folder (CQRS) in the Application
layer, the dependency rule with ports defined inward and adapters in
Infrastructure, the Result/Error pattern over exceptions, domain events dispatched
after persistence, and a thin Presentation layer with a shared Error → HTTP
mapping — are derived from the reference implementation:

**amantinband/clean-architecture** — https://github.com/amantinband/clean-architecture
A .NET 8 reference template for Clean Architecture + DDD by Amichai Mantinband.

What was adapted from it:

- **Project/layer split:** Domain ← Application ← Infrastructure, plus a
  dependency-free Contracts unit and a Presentation (Api) composition root.
- **Aggregate-per-folder** in the Domain (root + child entities + value objects +
  errors holder + `events/`).
- **Use-case-per-folder** in the Application layer, splitting `commands/` from
  `queries/`, with command/query + handler + validator colocated.
- **Per-feature `persistence/`** folders in Infrastructure (repository + ORM
  mapping).
- The cross-cutting pillars: a mediator for use-case dispatch + pipeline
  behaviors, a Result/Error type instead of throwing, declarative input
  validation, and domain events raised by aggregates and handled in Application.

The original is .NET-specific (MediatR, ErrorOr, FluentValidation,
Ardalis.SmartEnum, EF Core). This skill keeps the *structure and conventions* but
expresses them in a language-agnostic way, with equivalent library mappings for
TypeScript, Java, Python, and Go in
[code-templates.md](code-templates.md) and
[folder-structure.md](folder-structure.md).

Tactical guidance (aggregate design rules, anti-patterns) follows the established
DDD canon — Eric Evans (the blue book), Vaughn Vernon (*Implementing DDD* and
"Effective Aggregate Design"), and the modeling canvases published by the DDD Crew
(https://github.com/ddd-crew).

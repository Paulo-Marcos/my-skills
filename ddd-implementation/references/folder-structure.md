# Folder Structure Reference

This is the structure to adopt, derived from a Clean Architecture + DDD reference
implementation (see [inspiration.md](inspiration.md)) and made language-neutral.
The two organizing principles are **aggregate-per-folder** (Domain) and
**use-case-per-folder** (Application). Everything else follows from the dependency
rule: dependencies point inward, the Domain depends on nothing.

## Table of contents

1. The four projects/modules and their dependency direction
2. Full directory tree (language-neutral)
3. Inside each layer, in detail
4. Per-language mapping (.NET, TypeScript/NestJS, Java/Spring, Python)
5. Wiring: ports, adapters, composition root

---

## 1. The four projects/modules and dependency direction

Split the codebase into separately-buildable units (projects in .NET, packages
or modules elsewhere) so the dependency rule is enforced by the build, not just
by discipline.

| Unit | Role | May depend on |
|---|---|---|
| **Domain** | Entities, aggregates, value objects, domain events, domain errors, port interfaces that are pure-domain | nothing internal |
| **Application** | Use cases (commands/queries + handlers), pipeline behaviors, port interfaces (repositories, clock, etc.) | Domain |
| **Infrastructure** | Adapters: repository implementations, DB context/migrations, email, auth/JWT, clock, background jobs | Application (to implement its ports) |
| **Presentation** (Api/Cli/Web) | Controllers/endpoints, request mapping, composition root | Application + Infrastructure + Contracts |
| **Contracts** *(optional)* | Public request/response DTOs, dependency-free, shared with clients | nothing |

```
Presentation ──► Application ──► Domain
     ├────────► Infrastructure ──► Application ──► Domain
     └────────► Contracts
```

The single most important consequence: **Infrastructure depends on Application,
not the other way around.** Application declares an interface (port); Infrastructure
implements it (adapter). The composition root in Presentation wires the concrete
adapter to the interface at startup. This is the "Dependency Inversion" that lets
the domain stay pure.

The optional **Contracts** unit keeps your public API shape decoupled from
internal use-case models, so you can evolve handlers without breaking clients.
Skip it for small projects; the request/response types can live in Presentation.

---

## 2. Full directory tree (language-neutral)

```
src/
├── Domain/
│   ├── common/
│   │   ├── entity                 base type: identity + domain-event list
│   │   ├── aggregate-root         base type: marks the boundary entry point
│   │   └── domain-event           marker interface for events
│   ├── users/                     ← one folder per AGGREGATE ROOT
│   │   ├── user                   the aggregate root
│   │   ├── subscription           a child entity in the User aggregate
│   │   ├── email                  a value object
│   │   ├── subscription-type      a value object (enum-like)
│   │   ├── user-errors            reusable domain errors for this aggregate
│   │   └── events/
│   │       ├── reminder-set.event
│   │       └── subscription-canceled.event
│   └── reminders/                 ← another aggregate
│       ├── reminder
│       └── reminder-errors
│
├── Application/
│   ├── common/
│   │   ├── behaviors/             validation, authorization, logging pipeline
│   │   ├── interfaces/            ← PORTS: repositories, clock, token gen, email
│   │   │   ├── users-repository
│   │   │   ├── reminders-repository
│   │   │   └── date-time-provider
│   │   └── security/              permissions, policies, roles (if applicable)
│   ├── reminders/                 ← one folder per FEATURE
│   │   ├── commands/
│   │   │   ├── set-reminder/      ← one folder per USE CASE
│   │   │   │   ├── set-reminder.command
│   │   │   │   ├── set-reminder.handler
│   │   │   │   └── set-reminder.validator
│   │   │   └── dismiss-reminder/
│   │   ├── queries/
│   │   │   ├── get-reminder/
│   │   │   └── list-reminders/
│   │   └── events/                ← domain-event handlers
│   │       └── reminder-set.handler
│   └── dependency-injection       AddApplication() registration
│
├── Infrastructure/
│   ├── common/
│   │   └── persistence/           db context, value converters, base config
│   ├── users/
│   │   └── persistence/           user-configuration (ORM mapping), users-repository
│   ├── reminders/
│   │   ├── persistence/           reminders-repository
│   │   └── background-services/   (e.g. reminder email sender)
│   ├── security/                  token generator, current-user provider, auth
│   ├── services/                  system clock, etc.
│   └── dependency-injection       AddInfrastructure() registration
│
├── Presentation/ (Api)
│   ├── controllers/
│   │   ├── api-controller         base: maps Result/Error → HTTP status
│   │   └── reminders-controller
│   ├── dependency-injection       AddPresentation()
│   └── program / main             composition root: wires all three AddX()
│
└── Contracts/ (optional)
    ├── reminders/                 create-reminder.request, reminder.response
    └── common/

tests/
├── Domain.UnitTests/             pure invariant tests, no mocks
├── Application.UnitTests/        handlers with fake repositories
├── Application.IntegrationTests/ through the use-case pipeline with a real test DB
└── Api.IntegrationTests/         full HTTP via a test host
```

---

## 3. Inside each layer, in detail

### Domain — aggregate-per-folder
- One folder named after each **aggregate root** (`users/`, `orders/`).
- Inside: the root, its child entities, its value objects, an errors holder
  (`user-errors`), and an `events/` subfolder for that aggregate's events.
- `common/` holds the base `Entity`, `AggregateRoot`, and `DomainEvent` types.
- A child entity that conceptually belongs to an aggregate lives in that
  aggregate's folder even if it has its own type name.
- No repository implementations, no ORM mappings, no framework imports here.

### Application — use-case-per-folder (CQRS)
- One folder per **feature** (`reminders/`), split into `commands/` (writes) and
  `queries/` (reads).
- One folder per **use case** (`set-reminder/`) containing the command/query, its
  handler, and its input validator — colocated so the whole use case is one unit.
- `common/interfaces/` holds the **ports**: repository interfaces, clock, token
  generator, email sender — everything Infrastructure will implement.
- `common/behaviors/` holds cross-cutting pipeline steps (validation,
  authorization) applied around every handler.
- `events/` holds handlers that react to domain events.

### Infrastructure — by concern, persistence per feature
- `common/persistence/` for the DB context and shared mapping helpers.
- Per-feature `persistence/` folders for each repository implementation and its
  ORM mapping/configuration.
- Separate folders for security (auth, tokens), services (clock), background jobs.
- A `dependency-injection` registration that composes everything via small
  private extension functions.

### Presentation — thin
- Controllers/endpoints map an incoming request to a command/query, send it
  through the use-case dispatcher, and map the returned `Result` to a response.
- A shared base controller centralizes the `Error → HTTP status` mapping
  (validation → 400, not-found → 404, conflict → 409, unauthorized → 403).
- The composition root (`program`/`main`) wires Application + Infrastructure +
  Presentation registrations together.

---

## 4. Per-language mapping

The structure is identical; only file extensions, casing, and the
dispatch/DI mechanisms differ.

### C# / .NET (the source structure)
- One **project** per layer: `Solution.Domain`, `Solution.Application`,
  `Solution.Infrastructure`, `Solution.Api`, `Solution.Contracts`. Project
  references enforce the dependency rule at compile time.
- `PascalCase` files (`User.cs`, `SetReminderCommandHandler.cs`).
- Use-case dispatch via **MediatR** (`IRequest`/`IRequestHandler` +
  `INotification`/`INotificationHandler` for events) with pipeline behaviors.
- Result pattern via **ErrorOr** (`ErrorOr<T>`); validation via
  **FluentValidation**; enum-like value objects via **Ardalis.SmartEnum**.
- DI via `IServiceCollection` extension methods (`AddApplication`,
  `AddInfrastructure`, `AddPresentation`).

### TypeScript / NestJS
- One **module** (or package in a monorepo) per layer; enforce boundaries with
  ESLint `no-restricted-imports` / project references or Nx tags.
- `kebab-case` files (`user.ts`, `set-reminder.handler.ts`).
- Use-case dispatch via Nest's **CQRS module** (`@nestjs/cqrs`: `ICommand`,
  `CommandHandler`, `IEvent`, `EventsHandler`) or a hand-rolled mediator.
- Result pattern with a custom `Result<T>` / `neverthrow`; validation with
  `class-validator` or `zod`; ORM via Prisma/TypeORM in Infrastructure only.
- DI via Nest providers and module `providers`/`exports`.

### Java / Spring
- One **module** (Maven/Gradle) per layer; the build enforces dependencies.
- `PascalCase` classes in package-per-aggregate / package-per-feature.
- Use-case dispatch via Spring `@Service` handlers or an in-process command bus
  (e.g. Axon for full CQRS); events via `ApplicationEventPublisher`.
- Result pattern with `Either` (Vavr) or a custom sealed `Result`; validation with
  Bean Validation; persistence via Spring Data repositories in Infrastructure.

### Python
- One **package** per layer (`domain/`, `application/`, `infrastructure/`,
  `presentation/`); enforce with `import-linter` contracts.
- `snake_case` modules (`user.py`, `set_reminder_handler.py`).
- Value objects via frozen `@dataclass(frozen=True)` with validation in
  `__post_init__`; aggregates as regular classes with behavior methods.
- Result pattern with a `returns`-style `Result` or a small custom type;
  use-case handlers as plain classes; DI via a container (e.g. `dependency-injector`)
  or constructor wiring in the composition root.

---

## 5. Wiring: ports, adapters, composition root

The flow that keeps the domain pure, in three steps:

1. **Define the port inward.** In Application (or Domain), declare an interface:
   `UsersRepository`, `DateTimeProvider`, `EmailSender`.
2. **Implement the adapter outward.** In Infrastructure, write the concrete class
   that talks to the ORM/SMTP/clock and implements the interface.
3. **Bind them in the composition root.** In Presentation startup, register the
   adapter against the interface so handlers receive the concrete implementation
   by constructor injection, while only ever referencing the interface.

This is what makes "Infrastructure depends on Application" work: the arrow of
*source-code dependency* points inward (Infra → App interface), even though the
*runtime call* flows outward (handler → repository → database).

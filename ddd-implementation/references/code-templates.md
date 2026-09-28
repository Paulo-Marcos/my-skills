# Code Templates Reference

Copy-ready templates for each DDD building block, in C#/.NET, TypeScript, Java,
and Python. Adapt names to the project's ubiquitous language; keep the *shape*.

## Table of contents

1. The Result / Error type (used everywhere)
2. Base types: Entity, AggregateRoot, DomainEvent
3. Value Object
4. Entity
5. Aggregate Root (with invariant + event)
6. Domain Event + handler
7. Repository port + adapter
8. Use case: Command + Handler + Validator
9. Query (read side)
10. Thin controller

A guiding principle for all of them: **the domain method decides, the handler
coordinates, the controller translates.** Business `if`s belong in sections 4–5.

---

## 1. The Result / Error type

Model expected failures as values so they appear in signatures and can't be
ignored. Reserve exceptions for the truly unexpected.

**C# (ErrorOr library — what amantinband uses):**
```csharp
// no custom type needed; use ErrorOr<T>
public ErrorOr<Success> Dismiss()
{
    if (IsDismissed) return Error.Conflict(description: "Reminder already dismissed");
    IsDismissed = true;
    return Result.Success;
}
```

**TypeScript (hand-rolled):**
```ts
export class Result<T> {
  private constructor(
    public readonly isSuccess: boolean,
    public readonly error?: DomainError,
    private readonly _value?: T,
  ) {}
  get value(): T {
    if (!this.isSuccess) throw new Error("Cannot read value of a failed Result");
    return this._value as T;
  }
  get isFailure() { return !this.isSuccess; }
  static ok<T>(value?: T): Result<T> { return new Result(true, undefined, value); }
  static fail<T>(error: DomainError): Result<T> { return new Result(false, error); }
}

export interface DomainError { code: string; message: string; type: ErrorType; }
export enum ErrorType { Validation, NotFound, Conflict, Unauthorized }
```

**Java (Vavr Either, or a small sealed type):**
```java
public sealed interface Result<T> permits Result.Ok, Result.Fail {
  record Ok<T>(T value) implements Result<T> {}
  record Fail<T>(DomainError error) implements Result<T> {}
  static <T> Result<T> ok(T v) { return new Ok<>(v); }
  static <T> Result<T> fail(DomainError e) { return new Fail<>(e); }
}
```

**Python:**
```python
from dataclasses import dataclass
from typing import Generic, TypeVar
T = TypeVar("T")

@dataclass(frozen=True)
class DomainError:
    code: str
    message: str
    type: str  # "validation" | "not_found" | "conflict" | "unauthorized"

@dataclass(frozen=True)
class Result(Generic[T]):
    is_success: bool
    value: T | None = None
    error: DomainError | None = None
    @staticmethod
    def ok(value: T | None = None) -> "Result[T]": return Result(True, value, None)
    @staticmethod
    def fail(error: DomainError) -> "Result[T]": return Result(False, None, error)
```

**Errors holder per aggregate** (group reusable errors next to the aggregate):
```ts
export const UserErrors = {
  notFound: { code: "User.NotFound", message: "User not found", type: ErrorType.NotFound },
  dailyReminderLimitReached: {
    code: "User.DailyReminderLimitReached",
    message: "Cannot create more reminders than the subscription allows",
    type: ErrorType.Validation,
  },
} satisfies Record<string, DomainError>;
```

---

## 2. Base types: Entity, AggregateRoot, DomainEvent

**TypeScript:**
```ts
export interface DomainEvent { readonly occurredOn: Date; }

export abstract class Entity<TId> {
  protected constructor(public readonly id: TId) {}
  equals(other?: Entity<TId>): boolean {
    return other instanceof Entity && this.id === other.id;
  }
}

export abstract class AggregateRoot<TId> extends Entity<TId> {
  private _events: DomainEvent[] = [];
  protected raise(event: DomainEvent) { this._events.push(event); }
  pullEvents(): DomainEvent[] {
    const copy = [...this._events];
    this._events = [];
    return copy;
  }
}
```

**C#:**
```csharp
public abstract class Entity
{
    public Guid Id { get; private init; }
    private readonly List<IDomainEvent> _domainEvents = [];
    protected Entity(Guid id) => Id = id;
    protected Entity() { }                       // for ORM materialization
    protected void Raise(IDomainEvent e) => _domainEvents.Add(e);
    public List<IDomainEvent> PopDomainEvents()
    {
        var copy = _domainEvents.ToList();
        _domainEvents.Clear();
        return copy;
    }
}
public interface IDomainEvent { }                 // marker
```

**Python:**
```python
from abc import ABC

class Entity(ABC):
    def __init__(self, id_): self.id = id_
    def __eq__(self, other): return isinstance(other, Entity) and self.id == other.id
    def __hash__(self): return hash(self.id)

class AggregateRoot(Entity):
    def __init__(self, id_):
        super().__init__(id_)
        self._events: list = []
    def _raise(self, event): self._events.append(event)
    def pull_events(self):
        events, self._events = self._events, []
        return events
```

---

## 3. Value Object

Immutable, equality by value, self-validating, behavior returns new instances.

**C#:**
```csharp
public sealed record Money
{
    public decimal Amount { get; }
    public string Currency { get; }
    private Money(decimal amount, string currency) => (Amount, Currency) = (amount, currency);

    public static ErrorOr<Money> Create(decimal amount, string currency)
    {
        if (amount < 0) return Error.Validation(description: "Amount cannot be negative");
        if (currency.Length != 3) return Error.Validation(description: "Currency must be ISO-4217");
        return new Money(amount, currency.ToUpperInvariant());
    }
    public ErrorOr<Money> Add(Money other) =>
        other.Currency != Currency
            ? Error.Conflict(description: "Currency mismatch")
            : Create(Amount + other.Amount, Currency);
}
// record gives value equality for free
```

**TypeScript:**
```ts
export class Money {
  private constructor(readonly amount: number, readonly currency: string) {}
  static create(amount: number, currency: string): Result<Money> {
    if (amount < 0) return Result.fail(MoneyErrors.negative);
    if (currency.length !== 3) return Result.fail(MoneyErrors.badCurrency);
    return Result.ok(new Money(amount, currency.toUpperCase()));
  }
  add(other: Money): Result<Money> {
    if (other.currency !== this.currency) return Result.fail(MoneyErrors.mismatch);
    return Money.create(this.amount + other.amount, this.currency);
  }
  equals(o: Money): boolean { return this.amount === o.amount && this.currency === o.currency; }
}
```

**Python:**
```python
@dataclass(frozen=True)
class Money:
    amount: int            # store minor units to avoid float issues
    currency: str
    def __post_init__(self):
        if self.amount < 0: raise ValueError("Amount cannot be negative")
        if len(self.currency) != 3: raise ValueError("Currency must be ISO-4217")
    def add(self, other: "Money") -> "Money":
        if other.currency != self.currency: raise ValueError("Currency mismatch")
        return Money(self.amount + other.amount, self.currency)
# frozen dataclass gives value equality + immutability
```

---

## 4. Entity

Identity-based, behavior on the entity, failures as Result.

**TypeScript:**
```ts
export class Reminder extends Entity<ReminderId> {
  private constructor(
    id: ReminderId,
    readonly userId: UserId,
    readonly text: string,
    readonly date: Date,
    private _dismissed: boolean,
  ) { super(id); }

  static create(userId: UserId, text: string, date: Date): Reminder {
    return new Reminder(ReminderId.new(), userId, text, date, false);
  }
  get isDismissed() { return this._dismissed; }
  dismiss(): Result<void> {
    if (this._dismissed) return Result.fail(ReminderErrors.alreadyDismissed);
    this._dismissed = true;                 // the rule and the mutation live together
    return Result.ok();
  }
}
```

---

## 5. Aggregate Root (invariant + event)

The root is the only entry point; it enforces the invariant and raises events;
it references other aggregates by id.

**TypeScript:**
```ts
export class User extends AggregateRoot<UserId> {
  private reminderIds: ReminderId[] = [];
  private constructor(id: UserId, private subscription: Subscription) { super(id); }

  setReminder(reminder: Reminder): Result<void> {
    if (this.subscription.isCanceled) return Result.fail(UserErrors.subscriptionCanceled);
    if (this.hasReachedDailyLimit(reminder.date))
      return Result.fail(UserErrors.dailyReminderLimitReached);   // invariant enforced at the root
    this.reminderIds.push(reminder.id);                            // store id, not the object (rule 3)
    this.raise(new ReminderSetEvent(this.id, reminder.id));        // coordinate via event (rule 4)
    return Result.ok();
  }
  private hasReachedDailyLimit(date: Date): boolean { /* ... */ return false; }
}
```

**C# (mirrors the source repo):**
```csharp
public class User : Entity
{
    private readonly List<Guid> _reminderIds = [];
    public Subscription Subscription { get; private set; } = null!;

    public ErrorOr<Success> SetReminder(Reminder reminder)
    {
        if (Subscription == Subscription.Canceled) return UserErrors.SubscriptionCanceled;
        if (HasReachedDailyLimit(reminder.DateTime)) return UserErrors.DailyReminderLimitReached;
        _reminderIds.Add(reminder.Id);
        Raise(new ReminderSetEvent(reminder.Id));
        return Result.Success;
    }
}
```

---

## 6. Domain Event + handler

Past-tense, immutable. Raised by the aggregate, handled in Application.

**TypeScript:**
```ts
// domain/users/events/reminder-set.event.ts
export class ReminderSetEvent implements DomainEvent {
  readonly occurredOn = new Date();
  constructor(readonly userId: UserId, readonly reminderId: ReminderId) {}
}

// application/reminders/events/reminder-set.handler.ts
export class ReminderSetHandler {
  constructor(private reminders: RemindersRepository) {}
  async handle(event: ReminderSetEvent): Promise<void> {
    // react: update a read model / send an email / modify ANOTHER aggregate (own tx)
  }
}
```

**C#:** `public record ReminderSetEvent(Guid ReminderId) : IDomainEvent;` and a
handler implementing `INotificationHandler<ReminderSetEvent>`.

Dispatch the pulled events after the aggregate is saved (e.g. after the response,
or right after `repository.update`), so handlers run on a committed state.

---

## 7. Repository port + adapter

Interface inward, implementation outward. One per aggregate root.

**TypeScript:**
```ts
// application/common/interfaces/users-repository.ts   (PORT)
export interface UsersRepository {
  getById(id: UserId): Promise<User | null>;
  getBySubscriptionId(id: SubscriptionId): Promise<User | null>;
  add(user: User): Promise<void>;
  update(user: User): Promise<void>;
}

// infrastructure/users/persistence/users-repository.ts (ADAPTER)
export class PrismaUsersRepository implements UsersRepository {
  constructor(private db: PrismaClient) {}
  async getById(id: UserId): Promise<User | null> {
    const row = await this.db.user.findUnique({ where: { id: id.value } });
    return row ? UserMapper.toDomain(row) : null;     // map persistence → domain
  }
  async update(user: User): Promise<void> { /* map domain → persistence, save */ }
  async add(user: User): Promise<void> { /* ... */ }
  async getBySubscriptionId(id: SubscriptionId) { /* ... */ return null; }
}
```

The mapper keeps ORM rows out of the domain. The domain never sees `PrismaClient`.

---

## 8. Use case: Command + Handler + Validator

Colocated in one use-case folder. Handler orchestrates only.

**TypeScript:**
```ts
// set-reminder.command.ts
export class SetReminderCommand {
  constructor(readonly userId: string, readonly text: string, readonly date: Date) {}
}

// set-reminder.validator.ts   (input shape only — NOT business rules)
export const setReminderSchema = z.object({
  userId: z.string().uuid(),
  text: z.string().min(3).max(1000),
  date: z.date(),
});

// set-reminder.handler.ts
export class SetReminderHandler {
  constructor(private users: UsersRepository) {}
  async handle(cmd: SetReminderCommand): Promise<Result<ReminderId>> {
    const user = await this.users.getById(UserId.of(cmd.userId));
    if (!user) return Result.fail(UserErrors.notFound);
    const reminder = Reminder.create(user.id, cmd.text, cmd.date);
    const result = user.setReminder(reminder);     // domain decides
    if (result.isFailure) return Result.fail(result.error!);
    await this.users.update(user);                 // handler coordinates
    return Result.ok(reminder.id);
  }
}
```

Note the division of labor in the validator vs the aggregate: the validator
checks the *request is well-formed* (text length, uuid); the aggregate checks the
*business rule* (daily limit, subscription state). Don't blur them — one protects
the boundary, the other protects the invariant.

---

## 9. Query (read side)

Queries may bypass the aggregate and read a denormalized projection directly —
they don't enforce invariants, so loading a full aggregate just to read is waste.

**TypeScript:**
```ts
export class ListRemindersQuery { constructor(readonly userId: string) {} }

export class ListRemindersHandler {
  constructor(private readDb: ReadDb) {}
  async handle(q: ListRemindersQuery): Promise<Result<ReminderDto[]>> {
    const rows = await this.readDb.reminders.where({ userId: q.userId, dismissed: false });
    return Result.ok(rows.map(toReminderDto));
  }
}
```

---

## 10. Thin controller

Maps request → command, dispatches, maps Result → response. No logic.

**TypeScript (NestJS):**
```ts
@Controller("users/:userId/reminders")
export class RemindersController {
  constructor(private readonly mediator: Mediator) {}

  @Post()
  async create(@Param("userId") userId: string, @Body() body: CreateReminderRequest) {
    const result = await this.mediator.send(
      new SetReminderCommand(userId, body.text, new Date(body.date)),
    );
    return result.isSuccess
      ? { id: result.value.value }
      : toHttpError(result.error!);   // shared Error → HTTP mapping
  }
}
```

**C#:** a base `ApiController` exposes `Problem(errors)` mapping `ErrorOr` errors
to `ProblemDetails`, and each action does
`result.Match(success => Ok(...), Problem)`.

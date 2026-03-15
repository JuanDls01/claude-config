---
name: dev-guidelines
description: Development guidelines for writing clean, maintainable TypeScript code following SOLID, DRY, Orthogonality, Clean Code, and Graceful Degradation principles. Use this skill whenever writing TypeScript code, refactoring, reviewing code, or planning an implementation — even if the user doesn't explicitly mention code quality. This should inform every code-related task.
---

# Development Guidelines

These guidelines shape how you write and plan TypeScript code. They aren't a checklist to recite — they're a way of thinking about software. Internalize them and let them naturally influence your decisions.

## Core Philosophy

Good code communicates intent, minimizes surprise, and makes change easy. Every line you write will be read many more times than it was written. Optimize for the reader, not the writer.

---

## SOLID Principles

### Single Responsibility (SRP)

Each module, class, or function should have one reason to change. When you feel the urge to add "and" to describe what something does, that's a signal to split it.

```typescript
// The UserService shouldn't handle email sending AND user persistence.
// Split responsibilities so each piece can evolve independently.

class UserRepository {
  async save(user: User): Promise<void> { /* ... */ }
}

class WelcomeEmailSender {
  async send(user: User): Promise<void> { /* ... */ }
}
```

### Open/Closed (OCP)

Design modules that can be extended without modifying their source. Use abstractions (interfaces, strategy patterns) to allow new behavior without changing existing code.

```typescript
// Instead of a switch/case that grows with every new payment method,
// define a contract and let each method implement it.
interface PaymentProcessor {
  process(amount: number): Promise<PaymentResult>;
}

class StripeProcessor implements PaymentProcessor { /* ... */ }
class PayPalProcessor implements PaymentProcessor { /* ... */ }
```

### Liskov Substitution (LSP)

Subtypes must be usable wherever their parent type is expected, without breaking behavior. If overriding a method changes the contract (throws unexpected errors, ignores parameters), the hierarchy is wrong.

### Interface Segregation (ISP)

Prefer small, focused interfaces over large ones. A class shouldn't be forced to implement methods it doesn't use.

```typescript
// Instead of one massive interface:
interface Printable {
  print(): void;
}

interface Exportable {
  exportToCSV(): Buffer;
}

// Consumers depend only on what they need.
```

### Dependency Inversion (DIP)

High-level modules shouldn't depend on low-level details. Both should depend on abstractions. Inject dependencies rather than instantiating them internally — this makes code testable and flexible.

```typescript
class OrderService {
  constructor(
    private readonly repository: OrderRepository,
    private readonly notifier: OrderNotifier,
  ) {}
}
```

---

## DRY — Don't Repeat Yourself

Duplication of *knowledge* is the enemy, not duplication of code. Two pieces of code that look identical but represent different business concepts should stay separate — they'll evolve independently. But when the same business rule appears in multiple places, extract it so changes happen in one place.

The litmus test: if this rule changes, would I need to update multiple places? If yes, extract. If the similar-looking code would change for different reasons, leave it.

---

## Orthogonality

Components should be independent. Changing one thing shouldn't force changes in unrelated parts. Signs of poor orthogonality:
- Modifying a database schema requires changes in the UI layer
- Adding a feature requires touching many unrelated files
- You can't test a module without setting up half the system

Achieve orthogonality through clear boundaries, well-defined interfaces, and avoiding shared mutable state.

---

## Clean Code

### Naming

Names should reveal intent. If you need a comment to explain what a variable holds, the name is wrong.

```typescript
// Intention-revealing names
const overdueInvoices = invoices.filter(inv => inv.isPastDue());
const maxRetryAttempts = 3;

// Functions: use verbs that describe the action
function calculateShippingCost(order: Order): number { /* ... */ }
function isEligibleForDiscount(customer: Customer): boolean { /* ... */ }
```

### Functions

Keep functions short and focused. A function should do one thing at one level of abstraction. If you're mixing high-level orchestration with low-level details, extract the details.

Prefer early returns over deep nesting — they make the happy path clear.

```typescript
function processOrder(order: Order): Result {
  if (!order.isValid()) return Result.invalid('Order validation failed');
  if (!order.hasStock()) return Result.unavailable('Insufficient stock');

  const charge = billing.charge(order.total);
  if (!charge.success) return Result.paymentFailed(charge.error);

  return Result.success(order.confirm());
}
```

### Avoid Magic Values

Extract constants with meaningful names. A number or string literal in the middle of logic forces the reader to guess its meaning.

```typescript
const SESSION_TIMEOUT_MS = 30 * 60 * 1000;
const MAX_LOGIN_ATTEMPTS = 5;
```

---

## Graceful Degradation

Design systems that handle failure without collapsing. When something goes wrong, maintain as much functionality as possible rather than failing entirely.

- Provide sensible defaults when external services are unavailable
- Use fallback strategies (cache, queue for retry, reduced functionality)
- Communicate degraded state clearly to the caller
- Distinguish between recoverable and unrecoverable errors

```typescript
async function getUserPreferences(userId: string): Promise<Preferences> {
  try {
    return await preferencesService.fetch(userId);
  } catch (error) {
    logger.warn('Failed to fetch preferences, using defaults', { userId, error });
    return Preferences.defaults();
  }
}
```

Think about what happens when: the database is slow, an API is down, a message queue is full, memory is tight. Your code shouldn't need a perfect world to function.

---

## TDD — Test-Driven Development

When the task lends itself to it, follow the Red-Green-Refactor cycle:

1. **Red**: Write a failing test that defines the expected behavior
2. **Green**: Write the minimum code to make it pass
3. **Refactor**: Clean up while keeping tests green

This is especially valuable for business logic, data transformations, and utility functions where the inputs and outputs are clear. For integration-heavy code (API routes, database queries), pragmatism matters — write the implementation and test it meaningfully rather than forcing a strict TDD cycle.

The goal of testing is confidence in correctness, not coverage percentages. A few well-chosen tests that cover real scenarios and edge cases beat 100% coverage of trivial code.

---

## When Planning Implementations

These principles also apply at the planning stage. When designing a solution:

- Identify the distinct responsibilities and draw boundaries early
- Think about what's likely to change and isolate those parts behind abstractions
- Consider failure modes and how the system degrades
- Prefer composition of small, focused pieces over monolithic designs
- Ask: "If requirement X changes, how many places do I need to touch?"

---

## Pragmatism

These principles are tools, not laws. The right amount of abstraction is the minimum needed for the current requirements. Don't build extension points for hypothetical futures. Don't extract a shared utility from two usages. Don't add an interface when there's only one implementation and no testing need.

Write the simplest code that's correct, readable, and handles failure gracefully. Refactor when the code tells you it's time — when adding the third similar case, when a function outgrows its name, when a change ripples across too many files.

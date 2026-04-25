# Coding Standards

This document outlines the coding standards and patterns used throughout the `bots-email` codebase. All contributors must follow these guidelines to maintain consistency and quality.

## Core Principles

### 1. Functional Programming First

**NO CLASSES** - Use functions and modules exclusively. The only acceptable use of classes is when the platform/framework requires it (rare).

```typescript
// ✅ Good - Pure function with explicit dependencies
export async function createRun(
  db: Database,
  input: CreateRunInput,
): Promise<Result<Run>> {
  // Implementation
}

// ❌ Bad - Service class for stateless operations
export class RunService {
  constructor(private db: Database) {}

  async createRun(input: CreateRunInput): Promise<Run> {
    // This should be a function, not a class method
  }
}
```

### 2. Explicit Error Handling with Result Types

Use `Result<T>` for all operations that can fail. Never throw exceptions for expected errors.

```typescript
// Result type definition (in types.ts)
export type Result<T, E = Error> = { success: true; data: T } | { success: false; error: E };

// ✅ Good - Using Result type
export async function findAgent(
  db: Database,
  tenantId: string,
  agentEmail: string,
): Promise<Result<Agent>> {
  try {
    const agents = await executeSelect(
      db,
      schema,
      (q, p) =>
        q
          .from("agent")
          .where((a) => a.tenant_id === p.tenantId && a.agent_email === p.agentEmail)
          .select((a) => ({ ...a }))
          .take(1),
      { tenantId, agentEmail }
    );

    if (agents.length === 0) {
      return { success: false, error: new Error("Agent not found") };
    }

    return { success: true, data: agents[0] };
  } catch (error) {
    return { success: false, error: error instanceof Error ? error : new Error(String(error)) };
  }
}
```

### 3. Database Patterns with Tinqer

#### All SQL MUST use Tinqer

**CRITICAL**: Never write raw SQL. Always use Tinqer for type-safe queries.

```typescript
import { executeSelect } from "@tinqerjs/tinqer";

export async function listTenants(db: Database): Promise<Result<Tenant[]>> {
  try {
    const rows = await executeSelect(
      db,
      schema,
      (q) => q.from("tenant").select((t) => ({ ...t })),
      {}
    );

    return { success: true, data: rows };
  } catch (error) {
    return { success: false, error: error instanceof Error ? error : new Error(String(error)) };
  }
}
```

#### Raw SQL exception

In rare cases where Tinqer cannot support a feature, raw SQL is permitted with these rules:

1. Must use named parameters (`:paramName`)
2. Keep raw SQL isolated in a dedicated module
3. Document why Tinqer cannot be used

### 4. Module Structure

#### Imports

All imports MUST include the `.js` extension:

```typescript
// ✅ Good
import { createRun } from "./create-run.js";
import type { Result } from "./types.js";

// ❌ Bad
import { createRun } from "./create-run";
```

#### Exports

Use named exports exclusively (no default exports):

```typescript
// ✅ Good
export function enqueueRun() { /* ... */ }
export type Run = { /* ... */ };

// ❌ Bad
export default function enqueueRun() { /* ... */ }
```

## Naming Conventions

### General Rules

- **Functions**: camelCase (`createRun`, `parseMessage`, `enqueueJob`)
- **Types**: PascalCase (`Run`, `Message`, `Attachment`)
- **Constants**: UPPER_SNAKE_CASE (`MAX_MESSAGE_BYTES`)
- **Files**: kebab-case (`parse-message.ts`, `run-repository.ts`)
- **Database**: snake_case tables and columns (`run`, `created_at`, `tenant_id`)

## TypeScript Guidelines

### Strict mode

TypeScript strict mode is required.

### Explicit function return types

All exported functions must have explicit return types. (This is enforced by ESLint.)

### Prefer `type` over `interface`

Use `type` unless declaration merging is required.

### Consistent type imports

Prefer `import type { ... }` for type-only imports.

### Strict equality only

Always use `===` and `!==`.

### No dynamic imports

Do not use `import()` or `await import()`. Always use static imports.

## Logging

- No `console.log`. Use a logger module (and allow only `console.warn`/`console.error`/`console.info` when unavoidable).
- Never log raw attachment bytes; log sizes and hashes only.

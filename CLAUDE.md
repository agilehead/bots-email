# CLAUDE.md

This file provides guidance to AI coding assistants when working with the `bots-email` codebase.

**NO QUICK FIXES**: Quick fixes and workarounds are banned. Fix root causes properly.

**NEVER SSH INTO PRODUCTION**: Do not SSH into production servers unless the user explicitly asks.

**NEVER USE FORCE PUSH OR DESTRUCTIVE GIT OPERATIONS**: `git push --force`, `git push --force-with-lease`, `git reset --hard`, `git clean -fd`, or any other destructive git operations are forbidden. Use `git revert` to undo changes instead.

## Critical Guidelines

### NEVER COMMIT OR PUSH WITHOUT EXPLICIT USER AUTHORIZATION

- Do not create commits unless the user explicitly asks.
- Do not push to any remote unless the user explicitly asks.
- Prefer feature branches for changes; avoid committing directly to `main`.

### NEVER ACT WITHOUT EXPLICIT USER APPROVAL

You MUST ask for permission before:

- Making architectural decisions or changes
- Implementing new features or functionality
- Modifying APIs, interfaces, or data structures
- Changing expected behavior or test expectations
- Adding new dependencies or patterns

Only make changes after the user explicitly approves.

### FINISH DISCUSSIONS BEFORE WRITING CODE

When the user is discussing requirements, do not jump to implementation. Always:

1. Complete the discussion
2. Summarize understanding and constraints
3. Get confirmation
4. Only then implement

### NEVER USE MULTIEDIT

Never use “MultiEdit”-style bulk edit tools. Prefer small, explicit edits.

## Session Startup & Task Management

### First steps when starting a session

1. Read this entire `CLAUDE.md`
2. Check `.todos/` for in-progress tasks
3. Read (in order):
   - `README.md`
   - `CODING-STANDARDS.md`
   - `docs/architecture.md`
   - Relevant specs in `docs/specs/`

### Task tracking

For multi-step work spanning sessions, create/update a task file in `.todos/`:

- Filename format: `YYYY-MM-DD-task-name.md`
- Capture decisions, progress, and remaining work so the task is resumable
- Mark complete by renaming to `YYYY-MM-DD-task-name-COMPLETED.md`

## Project Overview

`bots-email` is an inbound message gateway + agent runner:

- Inputs: SMTP email and authenticated REST
- Routing: `tenant_id` + `agent_email` (agent’s inbound email address is the bot id)
- Execution: run an agent OCI image per message (ephemeral) or reuse a persistent runtime, configurable per agent
- Isolation: supports Docker and Firecracker-backed OCI execution
- Outputs: webhooks and/or result emails (configurable defaults and per-message overrides)
- Retention: raw messages + artifacts retained for ≤ 7 days by default

## Documentation & Code Principles

### Documentation rules

- Be concise and technical; use active voice
- Keep `README.md` as a high-level entry point
- Put system behavior and invariants in `docs/` and `docs/specs/`

### Code rules

- **NO CLASSES**: Export functions from modules. Only allow classes if the platform forces it (rare).
- **NO DYNAMIC IMPORTS**: Always use static imports.
- **PREFER `type` OVER `interface`** unless declaration merging is required.
- **USE RESULT TYPES** for expected errors; do not throw for control flow.
- **ESM ONLY**: `"type": "module"` and TS `"module": "NodeNext"`.
- **IMPORTS MUST INCLUDE `.js` EXTENSIONS**: `import { x } from "./x.js"`.
- **NO EMOJIS** in code, logs, comments, or docs.

### Environment variables

Never provide silent fallback defaults for required env vars using `||`.

Use a helper like:

```ts
export function requiredEnv(name: string): string {
  const value = process.env[name];
  if (!value) {
    console.error(`ERROR: Required env var ${name} is not set`);
    process.exit(1);
  }
  return value;
}
```

### Linting and quality gates

Never weaken linting/testing/type-checking:

- No `eslint-disable`
- No `@ts-ignore` / `@ts-expect-error`
- No relaxing TypeScript strict mode
- No `test.only` / `test.skip` in committed code

If you encounter pre-existing errors, fix them (or get explicit user approval to defer).

### Security: never use `npx`

- Never use `npx` for commands.
- Use local `node_modules/.bin/*` binaries or npm scripts instead.

## Working directories for artifacts

- Use `.analysis/` for analysis outputs (reports, diagrams, investigations).
- Use `.tests/` to store captured test output when needed.

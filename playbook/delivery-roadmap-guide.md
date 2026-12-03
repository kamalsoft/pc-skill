# Tasks Guide

How to write DELIVERY-ROADMAP.md — ordered, actionable work items that a developer or a **coding agent**
(Claude Code, Cursor, …) can execute sequentially to build the entire project.

## Principles

0. **Header and gates.** Start the document with the header in playbook/gates.md. Run both gates before presenting it.

1. **Each task is one agent session.** A task should be completable in a single focused
   session. Self-contained context, clear deliverables, verifiable outcome.
2. **Dependency order is the build order.** No task references work from a later task.
3. **2-8 hours per task.** Smaller → merge. Larger → split.
4. **Every task names its files.** List exactly which files to create or modify.
5. **Acceptance criteria are tests.** Each criterion should be machine-verifiable where possible.
6. **Front-load foundation.** Setup, types, data layer first. Features after.

---

## Template

```markdown
# [Project Name] — Tasks

> Ordered work breakdown derived from SOLUTION-ARCHITECTURE.md.
> Execute sequentially. Each task is completable in a single session.

## Summary

| Metric | Value |
|--------|-------|
| Total Tasks | [N] |
| Phases | [N] |
| Estimated Effort | [X-Y hours/days] |
| Foundation Complete | After Task [N] |
| MVP Complete | After Task [N] |
| Full Release | After Task [N] |

---

## Phase 1: Project Foundation

> Establishes project structure, core types, and infrastructure.
> After this phase: project compiles/runs, nothing functional yet.

> **Existing repository:** replace this task with **Task 1: Baseline check**. Run the existing build, lint and test commands, record their current results, and list the files later tasks will modify. Do not recreate files that already exist.

### Task 1: Project Scaffolding (new projects)

**Create the project skeleton with all config files and directory structure.**

**Files to create:**
- [dependency manifest for the chosen stack] — with all dependencies from SOLUTION-ARCHITECTURE.md §1.3
- `.gitignore` — appropriate for the stack
- [compiler or type-checker config] — strict mode, if the stack has one
- [linter config]
- [formatter config]
- [task runner or scripts] — dev, build, test, lint commands
- [dev-environment file, if needed] — database, cache, or containers the stack uses
- `README.md` — minimal with project name and setup instructions
- All directories from SOLUTION-ARCHITECTURE.md §3.1 (empty with `.gitkeep` if needed)

**Commands to run:**
```bash
[exact init and install commands for the chosen stack]
[exact dependency install commands]
```

**Acceptance Criteria:**
- [ ] `[build command]` completes without errors
- [ ] `[lint command]` passes
- [ ] `[test command]` runs (0 tests, 0 failures)
- [ ] All directories from SOLUTION-ARCHITECTURE.md §3.1 exist
- [ ] `.gitignore` covers build artifacts, env files, and installed dependencies

**Dependencies:** None
**Effort:** 1-2 hours
**Refs:** SOLUTION-ARCHITECTURE.md §1, §3.1

---

### Task 2: Core Domain Types

**Define all domain entities, interfaces, and shared types.**

**Files to create:**
- `[path]/[types-file-or-dir]` — all entity types from REQUIREMENTS.md §5.1
- `[path]/[errors-file-or-dir]` — custom error types from SOLUTION-ARCHITECTURE.md §7.1
- `[path]/[interfaces-file-or-dir]` — repository/service interfaces

**Code requirements:**
- Every entity from the data model must have a corresponding type
- Interfaces for all repository operations (CRUD + custom queries)
- Custom error types for each error category
- Validation schemas for API input (if using schema validation)

**Acceptance Criteria:**
- [ ] All entity types type-check with no untyped escape types
- [ ] Repository interfaces cover all operations needed by features
- [ ] Error types cover all categories from SOLUTION-ARCHITECTURE.md §7.1
- [ ] Types are exported and importable by other modules

**Dependencies:** Task 1
**Effort:** 2-3 hours
**Refs:** REQUIREMENTS.md §2, §5; SOLUTION-ARCHITECTURE.md §2, §7

---

### Task N: [Title]

**[One-sentence summary of what this task delivers.]**

**Files to create/modify:**
- `[exact/path/file.ext]` — [purpose]
- `[exact/path/file.ext]` — [purpose]

**Description:**
[Detailed instructions. What to implement, which patterns to use (reference
SOLUTION-ARCHITECTURE.md §2 patterns), what behavior to achieve.]

**Code requirements:**
- [Specific implementation detail]
- [Pattern to follow: "Use the repository pattern from SOLUTION-ARCHITECTURE.md §2.1"]
- [Error handling: "Return domain errors, not raw DB errors"]

**Test requirements:**
- [Unit tests for: ...]
- [Integration tests for: ...]

**Acceptance Criteria:**
- [ ] [Specific, verifiable criterion]
- [ ] [Specific, verifiable criterion]
- [ ] [All tests pass]

**Dependencies:** Task [N-1], Task [X]
**Effort:** [X] hours
**Refs:** REQUIREMENTS.md §[X]; SOLUTION-ARCHITECTURE.md §[X]

---

## Phase 2: [Phase Name]

> [What this phase delivers. After this phase: X is functional.]

### Task N: [Title]
...

---

## Phase N: Release Preparation

> Documentation, CI/CD, containerization, final polish.

### Task N: [Final task]
...

---

## Milestones

| Milestone | After Task | What's Achieved | Demo-able? |
|-----------|-----------|-----------------|------------|
| Foundation | Task [N] | Project builds and runs | Smoke test |
| Data Layer | Task [N] | CRUD operations work | API calls |
| Core Features | Task [N] | Primary use cases work | User workflow |
| MVP | Task [N] | Minimum viable product | Full demo |
| Release | Task [N] | Production-ready | Ship it |

---

## Dependency Graph

```
[T1] → [T2] → [T3] → [T4]
              ↘
        [T5] → [T6] → [T7]
                      ↘
                [T8] → [T9]
```
```

---

## Phase Structure Guide

Adapt phases to the project. Common patterns:

### Standard Backend
1. Foundation (scaffolding, types, config)
2. Data Layer (DB setup, migrations, repositories)
3. Core Business Logic (services, use cases)
4. API Layer (handlers, routing, middleware, validation)
5. Auth & Security (authentication, authorization, rate limiting)
6. Testing & Quality (integration tests, e2e, CI)
7. Deployment & Docs (containers, CI/CD, README, API docs)

### Full-Stack Web App
1. Foundation (scaffolding, types, config, DB)
2. Backend Core (data layer, services, API)
3. Auth & Security
4. Frontend Foundation (scaffolding, routing, state, layout)
5. Frontend Features (pages, components, API integration)
6. Integration (frontend↔backend, e2e tests)
7. Polish & Release (responsive, a11y, performance, deployment)

### CLI Tool
1. Foundation (scaffolding, types, config)
2. Core Logic (primary commands, algorithms)
3. CLI Interface (argument parsing, output formatting, help text)
4. Advanced Features (config files, plugins, shell completion)
5. Distribution (build scripts, packaging, installation docs)

### Library / SDK
1. Foundation (scaffolding, types, build system)
2. Core API (primary functions/classes, error handling)
3. Advanced Features (edge cases, performance, extensions)
4. Documentation (API docs, examples, README)
5. Distribution (publish to the stack's package registry, CI, versioning)

---

## Task Granularity

### Too Small (merge)
- "Create the users table" → merge into "Data Layer Setup"
- "Add email validation" → include in the feature's task
- "Write one test" → include tests with the feature

### Right-Sized
- "Data layer: migrations, User + Project repositories, unit tests for all CRUD operations"
- "Auth endpoints: register + login + refresh + logout, token generation, password hashing, endpoint tests"
- "Dashboard page: layout, data fetching, 3 widget components, loading/error states"

### Too Large (split)
- "Implement the entire API" → split by resource or feature group
- "Build the frontend" → split by page/feature
- "Set up infrastructure" → split: CI, containers, deployment, monitoring

---

## Acceptance Criteria Rules

Each task needs 3-6 criteria. Each must be:

**Verifiable** — can be checked true/false
**Specific** — no ambiguous language
**Machine-testable preferred** — can be automated as a test

### Strong Examples
- "`[test command]` passes with 0 failures"
- "POST /api/v1/users with valid data returns 201 with user JSON"
- "POST /api/v1/users with duplicate email returns 409 with error code `EMAIL_EXISTS`"
- "Database migration creates `users` table with all columns from schema"
- "Config loads from `./config.yaml`, overridden by env vars prefixed with `APP_`"
- "Container build completes in under 60 seconds, image under 100MB"

### Weak Examples (rewrite these)
- "It works" → what works? be specific
- "Code is clean" → subjective, not testable
- "Handles edge cases" → which ones?
- "Performance is good" → quantify it

---

## Work Packages and Gap Analysis (Phases E and F)

**Consolidated gaps (Phase E).** Gaps are identified in Phases B to D as baseline-to-target differences. Consolidate them here, per domain, against the target in SOLUTION-ARCHITECTURE.md:

| Domain | Baseline | Target | Gap | Action |
|--------|----------|--------|-----|--------|
| [Business, Data, Application, Technology] | [current] | [target] | [difference] | [work package ID] |

**Work packages (Phase E).** Group the consolidated gaps into work packages using the Consolidated Gaps, Solutions and Dependencies matrix. Each package names its building blocks and a transition architecture (an intermediate plateau between baseline and target):

| Work package | Solution building blocks | Depends on | Transition architecture | Tasks |
|--------------|--------------------------|------------|-------------------------|-------|
| WP-01 | [SBBs] | [WP-id] | [interim state it delivers] | [T-ids] |

## Migration and Transition Plan (existing repositories)

Required when the project already exists. Each step is small, reversible, and has an owner.

1. **Baseline:** record the current build, test results, and production behaviour that must not change.
2. **Coexistence:** name the old and new paths, and the flag or routing rule that selects between them.
3. **Data migration:** each step has a forward script, a rollback script, and a verification query. Never migrate without a rollback.
4. **Cutover:** the switch-over criteria, and who approves it.
5. **Rollback trigger:** the measurable condition (error rate, latency, data mismatch) that reverts the cutover.
6. **Decommission:** the criteria that remove the old path, with a date.

## Coding Agent Optimization

Tasks should be written so any coding agent (Claude Code, …) can execute them efficiently:

1. **List every file** to create or modify — agents work best with explicit targets
2. **Include the pattern** to follow — reference SOLUTION-ARCHITECTURE.md section for the code pattern
3. **State the test command** — the agent should run tests after implementation
4. **Reference dependencies** — the agent needs to know what's already built
5. **Keep context self-contained** — don't say "as discussed above", repeat key context

### Example: Agent-Optimized Task

```markdown
### Task 7: User Registration Endpoint

**Implement user registration with email/password.**

**Files to create:**
- `[handler-file]` — register handler function
- `[service-file]` — registration business logic
- `[input-validation-file]` — schema for register input (email, password, name)
- `[handler-test-file]` — handler tests
- `[service-test-file]` — service tests

**Implementation:**
1. Define the register input schema: email (valid format), password (minimum length from SOLUTION-ARCHITECTURE.md §5), name (non-empty)
2. Service register(): validate input → check email uniqueness → hash password with the algorithm in SOLUTION-ARCHITECTURE.md §7 → insert user → return user without password
3. Register handler: parse body → call service → return 201 with user data
4. Error cases: duplicate email → 409, validation failure → 400, server error → 500

**Pattern:** Service Layer pattern from SOLUTION-ARCHITECTURE.md §2.2 — handler calls service, service calls repository.

**Tests:**
- Unit: register service with valid/invalid/duplicate data (mock repository)
- Integration: register endpoint with valid/invalid/duplicate data

**Acceptance Criteria:**
- [ ] POST with valid data returns 201 + user JSON (no password field)
- [ ] POST with duplicate email returns 409 + EMAIL_EXISTS error
- [ ] POST with invalid email returns 400 + VALIDATION_ERROR
- [ ] Password stored as a hash, never plaintext
- [ ] `[test command]` passes
```

---

## RLM Leaf Tasks (Large Projects)

For large systems, the phase/task layout above is the first level. Every task that is too big for one agent session must be split into **leaf tasks** that follow the sizing rule in [rlm-workflow.md](rlm-workflow.md#leaf-task-sizing-rule). A leaf task has at most 3 files to edit, at most 3 files to create, at most 2 contract files to read, one module, and one checkable acceptance criterion.

Leaf format (use the `T-<id>` heading so `scripts/python/rlm_check_tasks.py` can check it):

```markdown
### T-7: Add user registration endpoint
- Module: auth
- Depends on: T-3, T-5
- Read: docs/schema.sql, src/types.ts
- Edit: src/routes/index.ts
- Create: src/handlers/auth.ts, tests/handlers/auth.test.ts
- Acceptance: POST /api/v1/auth/register returns 201 with no password field
```

Check a DELIVERY-ROADMAP.md file with `python3 scripts/python/rlm_check_tasks.py path/to/DELIVERY-ROADMAP.md`, or `pwsh -File scripts/powershell/Invoke-RlmCheckTasks.ps1 path/to/DELIVERY-ROADMAP.md` when Python is unavailable. It exits non-zero if any leaf breaks the rule, depends on a later task, or still has a template placeholder.

---

## Quality Checklist

- [ ] Task 1 starts from the real starting point: a blank project (new) or a baseline check of the existing repo (current build, tests and files recorded)
- [ ] Tasks are in executable order — no forward dependencies
- [ ] Every specification feature appears in at least one task
- [ ] Every implementation module is covered
- [ ] Acceptance criteria are verifiable in every task
- [ ] Files to create/modify are listed in every task
- [ ] Effort estimates total to reasonable timeline
- [ ] Milestones are demo-able (not just "phase complete")
- [ ] Final task produces a releasable artifact
- [ ] No task exceeds 8 hours without subtask breakdown

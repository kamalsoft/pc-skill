# Implementation Guide

How to write SOLUTION-ARCHITECTURE.md — the technical blueprint that translates the specification
into **how** the project will be built. This document makes all architecture decisions,
recommends design patterns, defines concrete structures, and includes code sketches.

**Before generating:** Also read `playbook/architecture-patterns-guide.md` to select patterns.

## Principles

0. **Header and gates.** Start the document with the header in playbook/gates.md. Run both gates before presenting it.

1. **Justify every choice.** "Use <option> because: <reasons tied to the requirements>" — not
   just "use <option>." Example: "Use a relational database because: the data has complex joins,
   and the team knows it well."
2. **Be concrete.** Show directory trees, file names, module boundaries, interface signatures.
3. **Recommend patterns with code sketches.** Don't just name-drop patterns — show a 5-15 line
   example of how the pattern applies to THIS project.
4. **Reference the specification.** Every decision traces to a requirement.
5. **Verify versions.** Use web search to confirm latest stable versions before recommending.
6. **Follow the architecture style.** The style is decided in ARCHITECTURE-VISION.md. Include every section that playbook/architecture-patterns-guide.md lists for that style, and apply the Single Operation Pattern to every operation.

---

## Template

```markdown
# [Project Name] — Implementation Plan

> Technical blueprint derived from REQUIREMENTS.md.

## 1. Tech Stack

**Existing project:** record the stack already in use from the manifests and lock files, with the versions they pin. Justify only the changes you propose.

### 1.1 Stack Summary

| Layer | Technology | Version | Rationale |
|-------|-----------|---------|-----------|
| Language | [lang] | [ver] | [Why — specific to this project's needs] |
| Runtime | [runtime] | [ver] | [If applicable] |
| Framework | [fw] | [ver] | [Why this over alternatives] |
| Database | [db] | [ver] | [Why — match to data model needs] |
| ORM / Data | [orm] | [ver] | [Why this approach] |
| Frontend | [fw] | [ver] | [If applicable] |
| CSS | [approach] | [ver] | [If applicable] |
| Testing | [tool] | [ver] | [Why this test framework] |
| Linting | [tool] | [ver] | [Tool + config] |
| Build | [tool] | [ver] | [If applicable] |
| CI/CD | [platform] | — | [Why this platform] |
| Container | [tool] | [ver] | [If applicable] |

### 1.2 Key Technical Decisions

[For each significant decision, use this ADR-lite format:]

#### Decision: [Title]
- **Context**: [What requirement or problem drives this decision. Reference REQUIREMENTS.md §X.]
- **Options Considered**:
  1. **[Option A]**: [Pros] / [Cons]
  2. **[Option B]**: [Pros] / [Cons]
  3. **[Option C]**: [Pros] / [Cons]
- **Choice**: [Selected option]
- **Rationale**: [Why this wins for THIS project, referencing specific requirements]
- **Consequences**: [Trade-offs accepted, future implications]

[Include 3-8 decisions depending on project complexity. Common decisions:
database choice, auth approach, API style, state management, deployment strategy,
monolith vs services, dependency philosophy.]

### 1.3 Dependency Inventory

| Package | Purpose | License | Justification |
|---------|---------|---------|---------------|
| [name] | [What it does] | [MIT/Apache/etc] | [Why not build it / why this specific package] |

[If the project has a dependency philosophy, state it:
"Stdlib-first: external deps only when stdlib alternative is significantly worse."
"Ecosystem standard: use the framework's recommended packages."
"Curated minimal: fewer than 15 direct dependencies."]

## 2. Design Patterns

[Consult playbook/architecture-patterns-guide.md. For each recommended pattern, show how it applies.]

### 2.1 Architectural Pattern: [Pattern Name]

**Why:** [Which specification requirement this addresses]

**Application:**
[Describe how this pattern structures the project's codebase]

**Code Sketch:**
```[language]
// Show the pattern applied to this project's domain
// 5-15 lines — interfaces, type signatures, structural example
```

### 2.2 [Pattern Name]

**Why:** [Reason]
**Code Sketch:**
```[language]
// Pattern applied to this project
```

[Repeat for each recommended pattern. Typically 3-8 patterns.]

## 3. Project Structure

### 3.1 Directory Layout

**Derive this section from the project. Never copy the example tree below.** Start from the case that applies:

- **Existing codebase:** rescan before writing. Run the passes in `playbook/rlm-workflow.md` (tree, then contract candidates, then targeted module reads) and record the layout already in use: layers or feature folders, where tests live, where config lives, naming conventions. Keep that structure unless the specification requires a change. Mark every new or moved path `[new]` or `[moved]`.
- **New project:** derive the tree from the stack chosen in section 1 and the patterns chosen in section 2. Use the framework's conventional layout where one exists.
- **Revision:** if the stack or patterns change, or the codebase changes during implementation, rescan and update 3.1 and 3.2 together. Do not leave a stale tree.

```
[project-name]/
├── <source-dir>/           # [Application code: one-line purpose]
│   └── <module>/           # [Module purpose]
│       └── <file>          # [File purpose]
├── <tests-dir>/            # [Test location and scope]
├── <config-dir>/           # [Configuration loading]
├── <docs-dir>/             # [Documentation]
└── <root-files>            # [Build, container and CI files the stack needs]
```

[This skeleton shows the format only. Replace every <placeholder> with real names from the rescan (existing projects) or the stack and patterns (new projects). Do not add names that the project does not use. Every file the implementation will create or change must appear or be implied, and each directory needs a one-line purpose.]

**Structural Philosophy:** [Explain the organizing principle]
- Follow the existing convention when the codebase has one; state the convention in one line
- Feature-based vs layer-based grouping
- Public vs private boundaries
- Where tests live (co-located vs separate)
- Where configs and static assets go

### 3.2 Module Breakdown

#### Module: [Name]
- **Path**: `[directory path]`
- **Responsibility**: [Single clear sentence]
- **Exports**: [What this module exposes — functions, types, interfaces]
- **Imports**: [What it depends on from other modules]
- **Key Files**:
  - `[file.ext]` — [purpose]
  - `[file.ext]` — [purpose]

[Repeat for each module. Every feature from the specification should map to a module.]

### 3.3 Module Dependency Graph

```
[handler] → [service] → [repository] → [database]
    ↓            ↓
[middleware]  [domain]  ← [shared by all layers]
```

[Show which modules depend on which. Flag any concerning coupling.]

## 4. Data Layer

### 4.1 Database Schema

[Complete schema in the project's database syntax.]

```sql
-- Users
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    display_name VARCHAR(100),
    role VARCHAR(20) NOT NULL DEFAULT 'user',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_users_email ON users(email);
```

[Include ALL tables/collections, indexes, and constraints.]

### 4.2 Migration Strategy

[Migration tool, file naming convention, rollback approach.]

### 4.3 Data Access Pattern

[ORM/query builder/raw SQL — with rationale and example.]

```[language]
// Example: How a typical query looks in this project
func (r *UserRepo) FindByEmail(ctx context.Context, email string) (*domain.User, error) {
    // Show the actual pattern, not pseudocode
}
```

### 4.4 Caching Strategy

[If applicable. What's cached, TTL, invalidation approach.]

## 5. API Implementation

### 5.1 Route Structure

[Complete route table with handler mapping.]

| Method | Path | Handler | Middleware | Description |
|--------|------|---------|-----------|-------------|
| POST | /api/v1/auth/register | authHandler.Register | rateLimit | User registration |
| POST | /api/v1/auth/login | authHandler.Login | rateLimit | User login |
| GET | /api/v1/users/me | userHandler.GetProfile | auth | Get own profile |

### 5.2 Request/Response Contract

[Standard shapes with examples from THIS project's domain.]

**Success Response:**
```json
{
  "data": { "id": "uuid", "email": "user@example.com", "display_name": "Alice" },
  "meta": { "request_id": "req_abc123" }
}
```

**Error Response:**
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Email is already registered",
    "details": { "field": "email" }
  }
}
```

### 5.3 Validation Approach

[Schema validation library/approach with example.]

### 5.4 Authentication Flow

[Step-by-step auth implementation.]

```
1. Client sends credentials → POST /auth/login
2. Server validates → generates signed tokens (access + refresh)
3. Client stores tokens → sends access token in Authorization header
4. Middleware verifies → extracts user from token
5. Refresh flow → POST /auth/refresh with refresh token
```

## 6. Frontend Implementation

[Only if the project has a UI.]

### 6.1 Component Architecture

[Component hierarchy, naming convention, composition approach.]

### 6.2 State Management

[State library, local vs global state split, data fetching strategy.]

### 6.3 Routing

[Route definitions, layouts, guards.]

### 6.4 Styling

[CSS approach, design tokens, responsive strategy.]

## 7. Error Handling Strategy

### 7.1 Error Classification

| Category | Example | HTTP Code | Logged As | User Sees |
|----------|---------|-----------|-----------|-----------|
| Validation | Bad email format | 400 | Debug | Field error |
| Auth | Invalid token | 401 | Info | "Please sign in" |
| Forbidden | No permission | 403 | Warn | "Not authorized" |
| Not Found | Missing resource | 404 | Debug | "Not found" |
| Business | Quota exceeded | 422 | Info | Specific reason |
| Internal | DB crash | 500 | Error | "Something went wrong" |

### 7.2 Error Propagation

[How errors flow: domain errors → service errors → handler mapping → HTTP response.]

## 8. Configuration

### 8.1 Config Sources

[Hierarchy: defaults → config file → env vars → CLI flags.]

### 8.2 Config Schema

| Key | Type | Default | Env Var | Description |
|-----|------|---------|---------|-------------|
| port | int | 8080 | PORT | HTTP server port |
| db.url | string | — | DATABASE_URL | Database connection string |
| ... | ... | ... | ... | ... |

## 9. Testing Strategy

### 9.1 Test Pyramid

| Level | Tool | Scope | Target |
|-------|------|-------|--------|
| Unit | [tool] | Functions, methods | 80%+ coverage on business logic |
| Integration | [tool] | API endpoints + DB | All endpoints, happy + error paths |
| E2E | [tool] | Full user flows | Critical paths |

### 9.2 Test Patterns

[Factory functions for test data, test database setup/teardown, mocking strategy.]

### 9.3 CI Pipeline

```
Push/PR → Lint → Type Check → Unit Tests → Integration Tests → Build → [Deploy]
```

## 10. Security Implementation

### 10.1 Input Sanitization Points

[Where and how input is validated/sanitized.]

### 10.2 Secret Management

[Dev: .env + dotenv. Prod: env vars or secret manager. Never committed.]

### 10.3 Security Headers

[CSP, CORS policy, HSTS, etc.]

## 11. Deployment

### 11.1 Build Command

```bash
[Exact build commands for production]
```

### 11.2 Container Configuration

```[format]
[Complete container definition, or a description of the container strategy. Write "None" if the project does not ship a container.]
```

### 11.3 Health Check

[Health check endpoint: what it checks, response format.]

### 11.4 Monitoring

[Logging format (structured JSON), metrics approach, alerting.]

## 12. Development Workflow

### 12.1 Local Setup

```bash
# Step-by-step from fresh clone to running
git clone [repo]
cd [project]
[install commands]
[config setup]
[run command]
```

### 12.2 Code Standards

[Linter config, formatter, pre-commit hooks, commit convention.]

### 12.3 Git Workflow

[Branch naming, PR process, merge strategy.]
```

---

## Domains, Building Blocks and Viewpoints (required)

**The four architecture domains.** Name each domain in its own section, with its own views:
- **Business Architecture:** the organisation, capabilities and processes (see REQUIREMENTS.md, section 1.6).
- **Data Architecture:** the logical and physical data entities, ownership, and data flows.
- **Application Architecture:** the applications and modules, and how they interact.
- **Technology Architecture:** the platforms, infrastructure and standards (see playbook/technology-architecture-guide.md).

**Building blocks.** Classify each block in the solution:

| Block | Type | Definition | Example |
|-------|------|------------|---------|
| [name] | ABB (Architecture Building Block) | Vendor-neutral capability that the solution needs | "Authentication service" |
| [name] | SBB (Solution Building Block) | Product or component that implements an ABB | "Keycloak 25 (OIDC)" |

**Viewpoints and views.** Map each stakeholder concern (from ARCHITECTURE-VISION.md, section 4) to the viewpoint that addresses it, and to the view produced:

| Concern | Viewpoint | View produced | Owner |
|---------|-----------|---------------|-------|
| [concern] | [e.g., Context, Data flow, Deployment] | [diagram or table] | [role] |

## Architecture Views, Principles, Decisions and Traceability (required)

**C4 views.** Include these as diagrams, with a one-line caption each:
- **Context:** the system, its users, and the external systems it talks to.
- **Container:** the deployable units (apps, services, databases, queues) and how they communicate.
- **Component:** the modules inside each container that matter for the style (for example, command handlers and read-model projectors for CQRS).
- **Deployment:** where containers run. Required for distributed styles; optional for a single deployable.

**Architecture principles.** List 3 to 7 rules, each with a rationale and a check the evaluator gate can apply. Example: "One owner per data entity: only the owning module writes its tables (check: no other module has write access in the schema)."

**Architecture Decision Records (ADRs).** Record each significant decision in `docs/adr/NNNN-title.md`. Use this template:

```markdown
# ADR-NNNN: [Decision title]
**Status:** Proposed | Accepted | Superseded by ADR-MMMM · **Date:** [YYYY-MM-DD] · **Deciders:** [names or roles]

**Context:** [The problem and the forces, with references to REQUIREMENTS.md sections.]
**Decision:** [What was decided, in one or two sentences.]
**Alternatives considered:** [Each option, and why it was rejected.]
**Consequences:** [What becomes easier, what becomes harder, and what must be monitored.]
```

**Traceability matrix.** Every requirement appears once, with its component, task and test:

| Requirement (REQUIREMENTS.md) | Component (this document) | Task (DELIVERY-ROADMAP.md) | Test or check |
|-------------------------------|---------------------------|----------------------------|---------------|
| [ID and title] | [module or container] | [T-id] | [test name or command] |

## Quality Checklist

- [ ] Every tech choice has a specific rationale (not "it's popular")
- [ ] Directory layout was derived from the stack and patterns, or from a rescan of the existing codebase, not copied from the example
- [ ] Directory structure is file-level complete
- [ ] Module breakdown covers all specification features
- [ ] Design patterns are recommended with code sketches
- [ ] Database schema implements full data model
- [ ] API routes cover all specification endpoints
- [ ] Error handling is defined with classification table
- [ ] Configuration is documented with types and defaults
- [ ] Testing strategy has concrete tool choices
- [ ] Cross-references to REQUIREMENTS.md sections are present
- [ ] A developer with this + REQUIREMENTS.md could start coding immediately

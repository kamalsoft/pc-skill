# Architecture Vision Guide

Interactive architecture-vision process for understanding a project before generating documentation.
Use `AskUserQuestion` tool for structured choices; reserve freeform for open-ended questions.

## Phase 0 Gate

Before any document is generated, these five answers must exist. They can come from the user's brief, from extraction, or from questions. This applies to every mode, including partial modes ("just the spec", "skip to tasks", "just give me a prompt"). A partial mode changes how much is asked, not whether these are needed.

1. Elevator pitch (what it does)
2. Target audience (who it is for)
3. Project type (web app, CLI, library, API, mobile, desktop, infra tool, data or ML pipeline, game, embedded, docs or content site, monorepo)
4. Scope (MVP vs. full product)
5. Tech stack direction (or "help me choose")

## Architecture Vision (Phase 0 output)

Save the Phase 0 answers and the architecture-style decision as ARCHITECTURE-VISION.md. Keep it short: it holds the decisions the later documents depend on, and nothing else.

```markdown
# [Project Name] — Architecture Vision
**Owner:** [name or role] · **Approver:** [name or role] · **Status:** Draft · **Version:** 0.1 · **Date:** [YYYY-MM-DD]

## 1. Vision
Elevator pitch, target audience, project type, scope (MVP or full), and stack direction.
Tag each answer "from code" or "from user".

## 2. Architecture Style
The chosen style, why it fits, and the required sections it implies
(see playbook/architecture-patterns-guide.md, "Architecture Styles and Required Sections").

## 3. Scope Boundaries
In scope and out of scope, in one list each.

## 4. Stakeholders and Concerns
| Stakeholder | Role | Concerns | Viewpoint(s) that address them | Level of involvement (H/M/L) |
|-------------|------|----------|-------------------------------|-------------------|

## 5. Architecture Principles
| Principle | Statement | Rationale | Implications |
|-----------|-----------|-----------|--------------|
| [name] | [one clear rule] | [why it matters for this project] | [what must change, or be checked, as a result] |
```

## Existing Project Detection

Run this first when the working directory already contains code:
1. Scan the tree and contract candidates with `python3 scripts/python/rlm_scan.py .` (on Windows, the command may be `python` or `py -3`). If the scan lists workspace packages (Pass 1b), report them and ask which package to plan. If Python is unavailable, run `pwsh -File scripts/powershell/Invoke-RlmScan.ps1 .` (or `powershell` on Windows PowerShell 5.1). If neither runs, list the tree by hand.
2. Read the manifests (package, lock and build files), the README, and the schema or route files the scan lists. Do not read the whole repo.
3. Record the stack in use, the features and modules already present, and any deployment hints.
4. Tag each Phase 0 answer "from code" or "from user". Ask only the gaps.


## Core Strategy

1. **Extract before asking.** Scan everything the user already said. Don't re-ask answered questions.
2. **Tap, don't type.** Use `AskUserQuestion` for any question with 2-4 clear options.
3. **Batch related questions.** Group 1-3 related questions per interaction, never 5+.
4. **Adapt depth to ambition.** Weekend hack = 5-8 questions. Full product = 15-25 questions.
5. **Stop when you have enough.** Not every question needs answering. Move on when you can
   generate a useful specification.

## Question Tiers

**Tier 1 — Blockers** (always ask if unanswered):
Cannot generate REQUIREMENTS.md without these.

**Tier 2 — Important** (ask for medium+ projects):
Significantly improve document quality.

**Tier 3 — Depth** (ask for large projects or engaged users):
Add thoroughness and prevent design mistakes.

---

## Architecture Vision Flow

### Step 1: Project Identity (Tier 1 — always ask)

**Freeform:**
"Describe what you want to build in a few sentences — the problem it solves and who it's for."

**Then use `AskUserQuestion`:**

```
Question: "What type of project is this?"
Options: ["Web Application", "CLI Tool / Library", "API / Backend Service", "Mobile / Desktop App"]
```
If none of these fit, offer a follow-up with: data or ML pipeline, game, embedded, docs or content site, monorepo, or "Other" (ask for a description).

```
Question: "What's the scope?"
Options: ["MVP / Proof of Concept", "Full Product v1.0", "Enterprise-grade System"]
```

### Step 2: Technical Direction (Tier 1)

**Use `AskUserQuestion`:**

```
Question: "Do you have a programming language preference?"
Options: ["Yes, I know what I want", "Help me choose", "No preference"]
```

If "Help me choose" → read `playbook/technology-architecture-guide.md` and run the stack advisor flow.

If "Yes, I know what I want" → ask freeform: "What language and framework?"

```
Question: "Where will this run?"
Options: ["Cloud / SaaS", "Self-hosted / On-premise", "Local only (CLI/desktop)", "Hybrid"]
```

### Step 3: Data & Storage (Tier 1-2)

```
Question: "Does this project need a database?"
Options: ["Yes, relational (SQL)", "Yes, document (NoSQL)", "Yes, help me choose", "No / File-based only"]
```

If "help me choose" → present options based on project type using `AskUserQuestion`:
```
Question: "What best describes your data?"
Options: [
  "Structured with relationships (users→orders→items)",
  "Flexible/nested documents (profiles, configs, content)",
  "Time-series / event logs",
  "Key-value / cache-heavy"
]
```

Then recommend by data shape: structured → a relational database, flexible → a document
database, time-series → a time-series or columnar database, key-value → an in-memory
key-value store. Name concrete products only after the user's constraints are known.
Present 2-3 concrete options with trade-offs.

### Step 4: Features & Scope (Tier 1-2)

**Freeform:**
"What are the 3-5 core features? The ones without which the project doesn't make sense."

```
Question: "Does this need user authentication?"
Options: ["Yes, full auth (register/login/roles)", "API keys only", "No auth needed", "Undecided"]
```

If auth is needed:
```
Question: "Authentication approach?"
Options: ["Session-based (traditional)", "Signed tokens", "OAuth / SSO", "Help me choose"]
```

```
Question: "Does this need a user interface?"
Options: ["Web UI (browser)", "CLI / Terminal", "Desktop app", "No UI (API only)"]
```

If Web UI:
```
Question: "Frontend approach?"
Options: [
  "Full SPA (client-rendered framework)",
  "Server-rendered (full-stack framework)",
  "Embedded/minimal (little or no framework)",
  "Help me choose"
]
```

### Step 5: Architecture Preferences (Tier 2)

```
Question: "Which architecture style fits this project?"
Options: [
  "Modular monolith (one deployable, enforced boundaries)",
  "Microservices (independent services and teams)",
  "CQRS / event-driven (separate read and write models)",
  "Help me choose"
]
```
Record the answer in ARCHITECTURE-VISION.md. If the user picks a style not listed, use the table in playbook/architecture-patterns-guide.md ("Architecture Styles and Required Sections") and name the required sections.

```
Question: "How do you think about external dependencies?"
Options: [
  "Use whatever works best (ecosystem standard)",
  "Prefer fewer, well-chosen dependencies",
  "Minimal dependencies (stdlib-first)",
  "No preference"
]
```

```
Question: "Does this need real-time capabilities?"
Options: ["Yes (WebSocket/SSE/live updates)", "No", "Maybe later"]
```

```
Question: "API style preference?"
Options: ["REST", "GraphQL", "gRPC", "Multiple protocols", "Help me choose", "No API"]
```

### Step 6: Operations & Deployment (Tier 2)

```
Question: "How will users get this software?"
Options: [
  "Container image",
  "Single binary / executable",
  "Package manager",
  "Cloud-hosted (I deploy it)",
  "Not decided yet"
]
```

```
Question: "Do you need CI/CD from day one?"
Options: ["Yes, full pipeline", "Basic (lint + test)", "Not yet", "Help me set it up"]
```

### Step 7: Scale & Performance (Tier 2-3)

```
Question: "Expected scale at launch?"
Options: [
  "Personal / small team (<100 users)",
  "Medium (100-10K users)",
  "Large (10K-100K users)",
  "Massive (100K+ users)",
  "Unknown / will figure out later"
]
```

### Step 8: Project Meta (Tier 2-3)

```
Question: "Will this be open source?"
Options: ["Yes, fully open", "Open-core (free + paid)", "Proprietary / closed", "Undecided"]
```

```
Question: "Team size?"
Options: ["Solo developer", "Small team (2-5)", "Larger team (5+)"]
```

**Freeform (only if user is engaged):**
"Any deadlines, specific constraints, or things this should explicitly NOT do?"

---

## Adaptive Questioning Matrix

| User Signal | Questions to Ask | Depth |
|-------------|-----------------|-------|
| "I want to build X" (1 line) | Steps 1-5 fully, 6-8 selectively | High |
| Detailed 3+ paragraph brief | Gaps in Steps 1-3 only | Low |
| "Help me with everything" | All steps, all tiers | Maximum |
| "Just need a quick spec" | Step 1-2 only, sensible defaults | Minimal |
| Uploads existing doc | Extract all answers, ask only gaps | Varies |
| "You decide" on a question | Choose the most common/safe option, state it clearly | N/A |

## After the Architecture Vision

Once you have sufficient answers, summarize the decisions before generating:

"Here's what I understand about your project:
- **Project**: [name/description]
- **Type**: [web app / CLI / etc.]
- **Stack**: [language + framework + database]
- **Key Features**: [bulleted list]
- **Deployment**: [how/where]
- **Scope**: [MVP / full]

Does this look right? I'll start with the REQUIREMENTS.md."

Wait for confirmation before generating any document.

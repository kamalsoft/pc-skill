---
name: pc-skill
description: >
  Documentation-first project planning that produces implementation-ready blueprints and
  single-shot coding agent prompts. Generates 4 interconnected docs — REQUIREMENTS.md,
  SOLUTION-ARCHITECTURE.md, DELIVERY-ROADMAP.md, EXPERIENCE.md — plus a self-contained BUILD-BRIEF.md for autonomous
  execution by any coding agent. Includes interactive tech stack selection, design pattern
  recommendations, and architecture decisions with trade-off analysis. Trigger when user
  wants to: plan a project, create specs, architect a system, break work into tasks, choose
  a tech stack, get design pattern advice, generate a coding agent prompt, or do
  documentation-first development. Phrases: "plan my project", "spec this out", "architect",
  "help me plan", "what stack should I use", "generate a prompt", "break this into tasks",
  "project docs", "I want to build X".
license: MIT
compatibility: >
  Works with any coding agent that supports file read/write and user interaction.
  Optimized for Claude Code, also compatible with Cursor, GitHub Copilot, Gemini CLI, Codex,
  and other compatible agents.
metadata:
  author: pc-skill
  version: "1.1.0"
  category: development
---

# pc-skill

A documentation-first project planning system that produces **implementation-ready blueprints**
and **agent-ready prompts**. The philosophy: think deeply, document thoroughly, then
execute with zero ambiguity. The final BUILD-BRIEF.md is self-contained and portable — hand it to
**Claude Code**, or any agent that reads and writes files.

## Output Pipeline

```
[ARCHITECTURE-VISION.md]  →  REQUIREMENTS.md  →  SOLUTION-ARCHITECTURE.md  →  DELIVERY-ROADMAP.md  →  EXPERIENCE.md
                  (The What)           (The How)           (The Work)    (Identity)
                       ↓                    ↓                   ↓
                       └────────────────────┴───────────────────┘
                                          ↓
                                     BUILD-BRIEF.md
                             (Single-Shot Agent Prompt)
```

Each document feeds the next. The final BUILD-BRIEF.md synthesizes all documents into a single
prompt optimized for single-shot execution by any coding agent (Claude Code,
Cursor, and others).

## Reference Files

Read the appropriate reference file before generating each document:

| Phase | Reference File | When to Read |
|-------|---------------|--------------|
| Architecture Vision | `playbook/architecture-vision-guide.md` | Before asking any questions |
| Tech Stack | `playbook/technology-architecture-guide.md` | When user needs stack selection help |
| Patterns | `playbook/architecture-patterns-guide.md` | When making architecture decisions |
| Specification | `playbook/requirements-guide.md` | Before generating REQUIREMENTS.md |
| Implementation | `playbook/solution-architecture-guide.md` | Before generating SOLUTION-ARCHITECTURE.md |
| Tasks | `playbook/delivery-roadmap-guide.md` | Before generating DELIVERY-ROADMAP.md |
| Branding | `playbook/experience-guide.md` | Before generating EXPERIENCE.md |
| Prompt | `playbook/build-brief-guide.md` | Before generating BUILD-BRIEF.md |
| Gates | `playbook/gates.md` | Before presenting each document for approval (security and evaluator gates) |
| Large codebases / enterprise | `playbook/rlm-workflow.md` | When the repo is large, the system is multi-module, or DELIVERY-ROADMAP.md would exceed 30 tasks |

## Workflow

### Phase 0: Architecture Vision

Read `playbook/architecture-vision-guide.md` for the full question framework.

Before writing anything, understand the project through structured conversation.
Use `AskUserQuestion` tool aggressively for choices — the user should tap, not type,
whenever possible.

**Step 0: Check for an existing project.** Before asking anything, look at the working directory:
- If it has source code, manifests (package.json, go.mod, pyproject.toml, etc.), or git history, it is an existing project. Run `python3 scripts/python/rlm_scan.py .` (on Windows, the command may be `python` or `py -3`) for the tree and contract candidates. If the scan lists workspace packages (Pass 1b, for a monorepo), report them and ask which package to plan; do not plan the whole monorepo unless the user asks. If Python is unavailable, run `pwsh -File scripts/powershell/Invoke-RlmScan.ps1 .` (or `powershell` on Windows PowerShell 5.1). If neither runs, list the tree by hand. Then read the manifests, the README, and the schema or route files the scan lists. Do not read the whole repo.
- Take each baseline answer from the code and docs where it is already stated. Tag it "from code" and ask only the gaps.
- If there is no code, it is a new project: continue with the questions below.

**Minimum understanding before any document generation:**
1. What does this project do? (elevator pitch)
2. Who is it for? (target audience)
3. What's the project type? (web app, CLI, library, API, mobile, desktop, infra tool, data or ML pipeline, game, embedded, docs or content site, monorepo)
4. What's the scope? (MVP vs full product)
5. Tech stack direction (or "help me choose")

**If the user says "help me choose a stack":**
Read `playbook/technology-architecture-guide.md` and run the interactive stack selection flow.
Present options with trade-offs using `AskUserQuestion`.

### Phase 1: REQUIREMENTS.md

Read `playbook/requirements-guide.md` before generating.

Defines **what** the project is. Technology-aware but not implementation-detailed.
After generating, pause for user review.

### Phase 2: SOLUTION-ARCHITECTURE.md

Read `playbook/solution-architecture-guide.md` AND `playbook/architecture-patterns-guide.md` before generating.

Translates specification into **how** to build it. This is where you:
- Recommend design patterns based on the project's needs (consult patterns reference)
- Define concrete directory structures with file-by-file purpose
- Choose dependencies with rationale
- Define module interfaces and data flows
- Include code snippets for critical patterns (signatures, types, structural examples)

**Pattern Recommendations:** Consult `playbook/architecture-patterns-guide.md` and recommend specific
patterns with rationale. Don't just name-drop — show how each pattern applies to THIS project
with a short code sketch.

### Phase 3: DELIVERY-ROADMAP.md

Read `playbook/delivery-roadmap-guide.md` before generating.

Converts implementation into **ordered work items**. Each task must be:
- Completable by a coding agent in a single session
- Self-contained with full context
- Ordered by strict dependency chain
- Include the exact files to create/modify

### Phase 4: EXPERIENCE.md (Optional)

Read `playbook/experience-guide.md` before generating.

Only generate if user wants it or the project is user-facing.

### Phase 5: BUILD-BRIEF.md (Always Generate)

Read `playbook/build-brief-guide.md` before generating.

**This is the most critical output.** Synthesize all documents into a single-shot prompt
that any coding agent (Claude Code, Cursor, …) can execute to build the entire
project from scratch, or extend the existing repository. The prompt must be completely self-contained, with inline code for
complex patterns and an ordered checklist of every file to create.

## Operating Rules

1. **Document order is sequential.** REQUIREMENTS → SOLUTION-ARCHITECTURE → DELIVERY-ROADMAP → EXPERIENCE → BUILD-BRIEF. Never skip ahead.

2. **Pause between documents.** Run the security and evaluator gates (playbook/gates.md) on each doc, fix failures, then present it and ask for approval before the next.

3. **Use `AskUserQuestion` for decisions.** Tech stack, database, auth, deployment — any
   decision with 2-4 clear options should use interactive selection, not freeform questions.

4. **Recommend, don't dictate.** Present 2-3 options with trade-offs. Let user choose.
   If user says "you pick", choose and explain why.

5. **Scale to project size.** Weekend project = concise docs, 15-30 tasks. Enterprise
   platform = thorough docs, 100+ tasks. Match depth to ambition.

6. **Always save as files.** Every document goes to `./[project-name]/docs/` in the current
   working directory as Markdown files. Use the `Write` tool to save them.

7. **Cross-reference between documents.** SOLUTION-ARCHITECTURE references REQUIREMENTS sections. DELIVERY-ROADMAP reference SOLUTION-ARCHITECTURE
   modules. BUILD-BRIEF inlines everything needed.

8. **No filler.** Every line must be specific to THIS project. Remove sections that would be
   generic boilerplate.

9. **Design patterns are recommendations.** When choosing patterns for SOLUTION-ARCHITECTURE.md,
   consult `playbook/architecture-patterns-guide.md` and match patterns to the project's specific needs.
   Include a brief "why this pattern" rationale for each recommendation.

## Plugin-Aware Integration

Check if the user has other Claude Code plugins or skills installed. If they do:

- **Frontend framework planner** (any skill that plans a UI framework's architecture) → Suggest
  using it for deeper framework decisions after architect docs are done
- **Frontend design** → Reference it for UI component guidance in SOLUTION-ARCHITECTURE.md
- **Brand/design skills** → Integrate into EXPERIENCE.md generation
- **MCP builder** → If project includes an MCP server, note the skill for implementation phase
- **Language-specific skills** (any skill that sets coding standards for one language) →
  Incorporate coding standards from that skill into SOLUTION-ARCHITECTURE.md

Mention relevant skills naturally, naming the installed skill: "You have a `<skill-name>` skill —
want me to use it for deeper architecture decisions after we finish the high-level plan?"

## Handling Partial Input

| Scenario | Action |
|----------|--------|
| Vague 1-liner | Full question flow with `AskUserQuestion` |
| Detailed brief | Extract answers, ask only gaps |
| Existing spec uploaded | Validate, suggest improvements, continue from Phase 2 |
| "Just the spec" | Generate REQUIREMENTS.md only, offer to continue later |
| "Skip to tasks" | Gather context, generate lightweight spec+impl, then tasks |
| "Just give me a prompt" | Condensed architecture vision → direct BUILD-BRIEF.md generation |
| "Help me choose a stack" | Run tech stack advisor from `playbook/technology-architecture-guide.md` |
| "What patterns should I use?" | Consult `playbook/architecture-patterns-guide.md`, ask about project |

Every partial mode still needs the five Phase 0 baseline answers before any document is generated. A partial mode changes how much is asked, not whether those five answers are required.

# pc-skill

An Agent Skill for **documentation-first project planning**. Transforms a project idea into implementation-ready blueprints and a single-shot coding agent prompt.

Works with any agent that supports the Agent Skills format. The install table below lists the agents this skill's docs name.


---


## What It Does

Given a project idea, pc-skill guides you through an Architecture Vision session (Phase A). It then produces the Architecture Vision and the documents that follow it. Each document passes the security and evaluator gates before you approve it.

```mermaid
flowchart LR
    AV["ARCHITECTURE-VISION.md<br/>Phase A: why and scope"] --> RQ["REQUIREMENTS.md<br/>Phase B: what"]
    RQ --> SA["SOLUTION-ARCHITECTURE.md<br/>Phases C and D: how"]
    SA --> DR["DELIVERY-ROADMAP.md<br/>Phases E and F: work"]
    DR --> EX["EXPERIENCE.md<br/>optional: identity"]
    DR --> BB["BUILD-BRIEF.md<br/>handover to a coding agent"]
    EX --> BB
```

A full run produces the Architecture Vision and the four required documents. EXPERIENCE.md is added only when the project has a user-facing identity to define. See [docs/pipeline.md](docs/pipeline.md) for the gates at each step.

## Features

- **Interactive tech stack advisor** -- presents options with trade-offs, lets you choose
- **Design pattern recommendations** -- matched to your project's specific needs with code sketches
- **Scales to project size** -- weekend hack gets 15 tasks, enterprise system gets 100+
- **Agent-optimized output** -- every task lists exact files to create/modify with acceptance criteria
- **Pause-and-review flow** -- generates each document, waits for approval before continuing
- **Phase-based architecture** -- Architecture Vision, business, data, application and technology architecture, gap analysis, and a migration plan
- **Architecture style choice** -- monolith, modular monolith, microservices, CQRS, event-driven and more, each with required sections
- **Security and evaluator gates** -- checked at every phase boundary before approval
- **Architecture views and decisions** -- C4 views, principles, ADRs and a traceability matrix

## Installation

### Universal (any agent) via skills CLI

The easiest way to install, for compatible agents:

```bash
npx skills add https://github.com/kamalsoft/pc-skill --skill pc-skill
```

The CLI asks which coding agents to install to. Add `-g` to install for all projects.

**Install for a specific agent:**

```bash
npx skills add https://github.com/kamalsoft/pc-skill --skill pc-skill --agent claude-code
npx skills add https://github.com/kamalsoft/pc-skill --skill pc-skill --agent github-copilot
npx skills add https://github.com/kamalsoft/pc-skill --skill pc-skill --agent cursor
npx skills add https://github.com/kamalsoft/pc-skill --skill pc-skill --agent codex
```

**Install globally (all projects):**

```bash
npx skills add https://github.com/kamalsoft/pc-skill --skill pc-skill --global
```

> Repository: [github.com/kamalsoft/pc-skill](https://github.com/kamalsoft/pc-skill)

### Claude Code (plugin mode)

Add to your project's `.claude/settings.json`:

```json
{
  "plugins": [
    "/absolute/path/to/pc-skill"
  ]
}
```

Or add to `~/.claude/settings.json` for global availability.

### Manual installation (any agent)

Clone the repo and copy/symlink the skill directory into your agent's skills folder:

| Agent | Skills Directory |
|-------|-----------------|
| Claude Code | `.claude/skills/` or `~/.claude/skills/` |
| Cursor | `.cursor/skills/` or `~/.cursor/skills/` |
| GitHub Copilot | `.github/skills/` or `.agents/skills/` (project; `.agents/skills/` is used by the `npx` CLI) and `~/.copilot/skills/` (personal) |
| Codex | `.codex/skills/` |
| Gemini CLI | `.gemini/skills/` |
| OpenCode | `.opencode/skills/` |
| Generic | `.agents/skills/` or `~/.agents/skills/` |

```bash
git clone https://github.com/kamalsoft/pc-skill.git

# Example: install for Claude Code globally
ln -s $(pwd)/pc-skill ~/.claude/skills/pc-skill

# Example: install for Cursor in a project
ln -s $(pwd)/pc-skill .cursor/skills/pc-skill

# Example: install for GitHub Copilot in a project
ln -s $(pwd)/pc-skill .github/skills/pc-skill

# Example: install for GitHub Copilot personally (all projects)
ln -s $(pwd)/pc-skill ~/.copilot/skills/pc-skill
```

**Windows (PowerShell):** the `ln -s` examples above are for macOS and Linux. On Windows, create a symbolic link (this needs Developer Mode or an administrator shell), or copy the folder if links are not allowed:

```powershell
git clone https://github.com/kamalsoft/pc-skill.git

# Claude Code, all projects: link (needs Developer Mode or an administrator shell)
New-Item -ItemType Directory -Force -Path "$HOME\.claude\skills" | Out-Null
New-Item -ItemType SymbolicLink -Path "$HOME\.claude\skills\pc-skill" -Target "$PWD\pc-skill"

# Or copy instead of linking
Copy-Item -Recurse pc-skill "$HOME\.claude\skills\pc-skill"
```

## Usage

Start a conversation with your coding agent and describe what you want to build:

```
> plan my project: a CLI tool for managing dotfiles across machines
```

Or use any of these trigger phrases:

- "plan my project"
- "spec this out"
- "architect a system for..."
- "help me plan"
- "what stack should I use"
- "generate a prompt"
- "break this into tasks"
- "I want to build X"

## Workflow

1. **ARCHITECTURE-VISION.md** -- Agent asks structured questions about your project (type, scope, stack, architecture style)
2. **REQUIREMENTS.md** -- Generated and presented for review
3. **SOLUTION-ARCHITECTURE.md** -- Tech decisions, patterns, directory structure
4. **DELIVERY-ROADMAP.md** -- Ordered work breakdown with file lists and acceptance criteria
5. **EXPERIENCE.md** -- Optional identity guide (colors, typography, voice)
6. **BUILD-BRIEF.md** -- Everything synthesized into a single executable prompt

Each document passes the security and evaluator gates (see `playbook/gates.md`) before you review it. You approve each document before the next is generated.

## Partial Workflows

You don't have to run the full pipeline:

| What You Say | What Happens |
|-------------|-------------|
| "Just the spec" | Generates REQUIREMENTS.md only |
| "Skip to tasks" | Lightweight spec + impl, then detailed tasks |
| "Just give me a prompt" | Condensed Architecture Vision, straight to BUILD-BRIEF.md |
| "Help me choose a stack" | Interactive tech stack selection only |
| "What patterns should I use?" | Design pattern consultation |

## Playbook Files

The skill includes detailed guides that inform each generation phase:

| File | Purpose |
|------|---------|
| `playbook/architecture-vision-guide.md` | Phase 0 question framework: stakeholders, scope, architecture style (Phase A) |
| `playbook/technology-architecture-guide.md` | Technology standards and tech stack selection with trade-offs (Phase D) |
| `playbook/architecture-patterns-guide.md` | Architecture styles with required sections, pattern catalog, and the Single Operation Pattern |
| `playbook/requirements-guide.md` | Template and rules for REQUIREMENTS.md |
| `playbook/solution-architecture-guide.md` | Template and rules for SOLUTION-ARCHITECTURE.md |
| `playbook/delivery-roadmap-guide.md` | Template and rules for DELIVERY-ROADMAP.md |
| `playbook/experience-guide.md` | Template and rules for EXPERIENCE.md |
| `playbook/build-brief-guide.md` | Template and rules for BUILD-BRIEF.md |
| `playbook/gates.md` | Security and evaluator gates, document header, Single Operation Pattern |
| `playbook/rlm-workflow.md` | Recursive passes and leaf-task sizing for large codebases |

## Project Structure

```
pc-skill/
├── CLAUDE.md                              # Maintenance rules for this repo
├── SKILL.md                               # Skill definition (Agent Skills format)
├── plugin.json                            # Claude Code plugin manifest
├── LICENSE                                # MIT License
├── README.md                              # This file
├── CHANGELOG.md                           # Changes by release
├── BACKLOG.md                             # Work items and status
├── docs/                                  # Mermaid visual guides and decision log
│   ├── README.md                          # Index of the docs
│   ├── pipeline.md                        # Phases and gates
│   ├── architecture-styles.md             # Styles and required sections
│   ├── skills-map.md                      # How the parts fit together
│   └── DECISIONS.md                       # Approved decisions
├── .claude/
│   ├── agents/
│   │   ├── security-gate.md              # Read-only security gate
│   │   ├── evaluator-gate.md             # Read-only evaluator gate
│   │   ├── doc-sync-runner.md            # Doc checks; edits after approval
│   │   ├── token-trimmer.md              # Trims playbook guides; edits after approval
│   │   └── completion-reviewer.md        # Read-only check before a change is reported complete
│   └── skills/
│       ├── doc-sync/SKILL.md              # Keeps docs, names and changelog consistent
│       ├── token-optimizer/SKILL.md       # Trims references without changing rules
│       └── repo-memory/SKILL.md           # Records and recalls decisions
├── playbook/
│   ├── architecture-vision-guide.md       # Phase 0: stakeholders, scope, style
│   ├── requirements-guide.md              # REQUIREMENTS.md (Phase 1)
│   ├── solution-architecture-guide.md     # SOLUTION-ARCHITECTURE.md (Phase 2)
│   ├── technology-architecture-guide.md   # Technology standards (Phase D)
│   ├── architecture-patterns-guide.md     # Styles, patterns, Single Operation
│   ├── delivery-roadmap-guide.md          # DELIVERY-ROADMAP.md (Phase 3)
│   ├── experience-guide.md                # EXPERIENCE.md (Phase 4, optional)
│   ├── build-brief-guide.md               # BUILD-BRIEF.md (Phase 5)
│   ├── gates.md                           # Security and evaluator gates
│   └── rlm-workflow.md                    # Large-codebase passes and leaf-task rules
└── scripts/
    ├── python/                            # Python 3.8+ RLM scripts
    │   ├── README.md
    │   ├── rlm_scan.py
    │   ├── rlm_check_tasks.py
    │   └── test_rlm.py
    └── powershell/                        # PowerShell versions
        ├── README.md
        ├── Invoke-RlmScan.ps1
        ├── Invoke-RlmCheckTasks.ps1
        └── Test-Rlm.ps1
```

## Scripts

The RLM helpers come in two versions with the same rules: Python (`scripts/python/`) and PowerShell (`scripts/powershell/`). Use Python if it is installed; otherwise use PowerShell. The PowerShell version is tested on PowerShell 7 (macOS) only; Windows PowerShell 5.1 is not yet verified. Each folder's README has the commands and exit codes.

## Compatibility

This skill follows the Agent Skills specification. The install table above lists the agents this skill's docs name. Other agents that support the format should also work, but this has not been tested with each one.

GitHub Copilot reads skills from `.github/skills/` (GitHub's docs) or `.agents/skills/` (the `npx` CLI) for projects, and from `~/.copilot/skills/` for personal use. Support varies by surface: the Copilot CLI, the cloud agent, and some IDE agent modes load skills, but the VS Code stable release may lag behind Insiders. Test in the surface you use.

## License

MIT. See [LICENSE](LICENSE).

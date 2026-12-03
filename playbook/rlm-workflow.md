# RLM Workflow: Recursive Context Decomposition

Use this guide when the project or the existing codebase is too large to read or plan in one pass. RLM (Recursive Language Model) planning splits the work into bounded passes, each of which fits in one focused context window, and rolls the results up into the standard documents.

Apply it only when the scope calls for it: an existing repository with more than a few hundred files, an enterprise or multi-module system, or a DELIVERY-ROADMAP.md that would exceed 30 tasks. Small projects use the normal flow.

## 1. Progressive Context Inspection

Inspect in three passes. Never read the whole repository in one pass.

| Pass | Read | Output |
|------|------|--------|
| 1. Shape | Directory tree (depth 2–3), root manifests, README headings | Module list with one-line purpose each |
| 2. Contracts | Interfaces, schemas, route tables, public exports, migration files | Boundary map: what each module exposes and consumes |
| 3. Targeted | Only the modules the current document or task touches | Facts needed for that document, nothing more |

Rules:

- Pass 1 must finish before pass 2 starts. Pass 2 must finish before pass 3 reads a module.
- Stop reading a module once its contract answers the question.
- Record each pass's findings in the working notes, not in the final documents, so the next pass does not re-read them.

## 2. Sub-Spec Synthesis (Enterprise / Large Systems)

When one domain is too large for a single REQUIREMENTS.md section:

1. Split the domain into modules from pass 1. Give each a short slug.
2. Write each module's sub-spec to `./[project-name]/docs/specs/<slug>.md`, using the REQUIREMENTS structure but limited to that module.
3. Roll up: `REQUIREMENTS.md` links each sub-spec and holds only the cross-module contracts (shared data model, API surface, auth, events).
4. Each sub-spec is reviewed and approved in the usual pause-and-review loop before the roll-up is written.

## 3. Recursive Decomposition of Tasks

Build DELIVERY-ROADMAP.md top-down:

1. **Milestones** from SOLUTION-ARCHITECTURE.md's module list, in dependency order.
2. **Parent tasks** per milestone, each covering one module or one contract change.
3. **Leaf tasks** split from each parent until every leaf meets the sizing rule below.

### Leaf-Task Sizing Rule

A leaf task is small enough when an agent can finish it in one session with the following inputs and outputs:

- Touches at most 3 existing files and creates at most 3 new files.
- Stays inside one module from SOLUTION-ARCHITECTURE.md.
- Reads at most 2 contract files (interfaces, schemas) beyond the files it edits.
- Has one acceptance criterion that a test or a command can check.

If a task breaks any of these, split it again. These limits are starting points. Adjust them in the task file when the project's conventions need it, and state the change.

### Leaf-Task Template

```markdown
### T-<id>: <verb> <object>
- Module: <SOLUTION-ARCHITECTURE.md module>
- Depends on: <task ids>
- Read: <contract files, max 2>
- Edit: <existing files>
- Create: <new files>
- Acceptance: <one checkable criterion>
```

## 4. Context Budget Guardrails

- Keep each pass's input to what its table row lists. If a pass needs more, it is a new pass, not a larger one.
- When a module's notes grow past one screen, summarize them into its sub-spec and drop the raw notes.
- Tell the user which pass you are on when you pause for review, so they can see where the work stands.

## 5. Output Checklist

- [ ] Pass 1 module list exists before any module is read in depth.
- [ ] Each sub-spec (if any) is approved and linked from REQUIREMENTS.md.
- [ ] Every DELIVERY-ROADMAP.md leaf follows the sizing rule and the leaf template.
- [ ] No task depends on a task that comes later in the file.

## 6. Scripts

The scripts run passes 1–2 and check the leaf rule. They do not read file contents beyond what the checker needs. Each exists in two versions with the same rules and output: Python 3.8+ in `scripts/python/` (tested), and PowerShell (Windows PowerShell 5.1 or PowerShell 7) in `scripts/powershell/` (tested on PowerShell 7 on macOS; Windows PowerShell 5.1 not yet verified). Use Python when it is installed; otherwise use PowerShell. See each folder's README for install and run instructions.

Python (from the repository root):
- `python3 scripts/python/rlm_scan.py PATH [--depth 3] [--max-lines 200] [--max-contracts 50]` prints the tree (pass 1) and contract candidate paths (pass 2), names only.
- `python3 scripts/python/rlm_check_tasks.py PATH/TO/DELIVERY-ROADMAP.md` checks every `### T-<id>` leaf against section 3. Exit 0 passes, 1 fails, 2 is a usage error.
- `python3 scripts/python/test_rlm.py` runs the self-checks for both scripts.

PowerShell (from the repository root):
- `pwsh -File scripts/powershell/Invoke-RlmScan.ps1 -Root PATH [-Depth 3] [-MaxLines 200] [-MaxContracts 50]` (same output as `rlm_scan.py`).
- `pwsh -File scripts/powershell/Invoke-RlmCheckTasks.ps1 PATH/TO/DELIVERY-ROADMAP.md` (same exit codes as `rlm_check_tasks.py`).
- `pwsh -File scripts/powershell/Test-Rlm.ps1` runs the self-checks for both scripts.

On Windows PowerShell 5.1, use `powershell` in place of `pwsh`.

See also: [delivery-roadmap-guide.md](delivery-roadmap-guide.md), [solution-architecture-guide.md](solution-architecture-guide.md), [requirements-guide.md](requirements-guide.md), [architecture-vision-guide.md](architecture-vision-guide.md).

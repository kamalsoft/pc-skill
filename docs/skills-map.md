# Skills map

How the pieces of the repository relate. Arrows show what loads or calls what.

```mermaid
flowchart TD
    SKILL["SKILL.md<br/>the agent skill"] --> Refs["playbook/<br/>phase guides"]
    SKILL --> Gates["playbook/gates.md"]
    Refs --> Templates["Document templates<br/>(produced in the project)"]
    SKILL --> Scripts["scripts/<br/>RLM scanners and checker"]
    Scripts --> Py["scripts/python/"]
    Scripts --> PS["scripts/powershell/"]

    CLAUDE["CLAUDE.md<br/>maintenance rules"] -.governs.-> SKILL
    CLAUDE -.governs.-> Refs

    subgraph ClaudeAgents[".claude/agents/ (read-only reviewers and editors)"]
        SecG["security-gate"]
        EvalG["evaluator-gate"]
        DocR["doc-sync-runner"]
        TokT["token-trimmer"]
        CompR["completion-reviewer"]
    end

    SecG -->|reviews| Refs
    EvalG -->|reviews| Refs
    CompR -->|checks before completion| Docs
    subgraph ClaudeSkills[".claude/skills/ (maintenance skills)"]
        Sync["doc-sync"]
        Tok["token-optimizer"]
        Mem["repo-memory"]
    end

    Sync -->|checks and updates| Docs["docs/ and CHANGELOG.md"]
    Sync -->|checks| Refs
    Tok -->|trims, keeps rules| Refs
    Mem -->|records approved choices| Decisions["docs/DECISIONS.md"]
    Mem -->|checks before proposing| CLAUDE
```

## Skill ownership

| Skill | Purpose | Reads | Writes |
|-------|---------|-------|--------|
| doc-sync | Keep names, links, and pipeline wording consistent | all docs, tests | docs/, CHANGELOG.md (after approval) |
| token-optimizer | Reduce reference size without changing rules | playbook/, SKILL.md | playbook/ (after approval) |
| repo-memory | Record and recall approved decisions | docs/DECISIONS.md | docs/DECISIONS.md (after approval) |

## Agent ownership

| Agent | Purpose | Tools | Writes |
|-------|---------|-------|--------|
| security-gate | Security gate on one document | Read, Grep, Glob | none (read-only) |
| evaluator-gate | Evaluator gate on one document | Read, Grep, Glob | none (read-only) |
| doc-sync-runner | Runs the doc-sync checks | Read, Grep, Glob, Edit, Bash | docs and changelog (after approval) |
| token-trimmer | Proposes reference trims | Read, Grep, Glob, Edit, Bash | playbook/ (after approval) |
| completion-reviewer | Checks a change before it is reported complete | Read, Grep, Glob, Bash | none (read-only) |

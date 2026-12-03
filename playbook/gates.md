# Gates and Responsibility

Every document passes two gates before it is shown to the user for approval: a **security gate** and an **evaluator gate**. Both run at each phase boundary, so the pipeline is: write the document → run both gates → fix failures → present for approval → approved document becomes the input to the next phase.

## Document Header (required on every document)

Start every document with this header. Fill in each field, and do not leave one blank.

```markdown
# [Document Title]
**Owner:** [name or role, accountable for the content] · **Approver:** [name or role who signs off]
**Status:** Draft | Reviewed | Approved | Superseded · **Version:** [0.1] · **Date:** [YYYY-MM-DD]
```

Status moves Draft → Reviewed → Approved. A new version of an approved document is a new Draft; the old one becomes Superseded.

Each document ends with a **Review Log** table:

| Gate | Result | Findings | Date |
|------|--------|----------|------|
| Security | Pass / Pass with conditions / Fail | [open items] | [date] |
| Evaluator | Pass / Pass with conditions / Fail | [open items] | [date] |

## Security Gate

Run by the author, then checked by the reviewer. A failure blocks approval.

- **Threat model:** assets, actors, trust boundaries, and the top threats, each with a mitigation or an accepted risk.
- **Authentication and authorization:** stated for every externally visible operation, including which roles may call it.
- **Secrets:** no secret values in any document or in the repo. Name where each secret comes from (environment, secret manager).
- **Data classification:** personal and sensitive data identified, with a retention rule for each.
- **Input validation:** named at each trust boundary (external input, inter-service messages, file uploads).
- **Encryption:** in transit and at rest, stated for each store.
- **Dependencies:** third-party packages and services listed, with a note on how each is vetted and updated.
- **Logging:** says what is logged, and confirms that secrets and personal data are excluded.

## Evaluator Gate

Run by a separate reviewer, not the author. Where the environment supports it, use a fresh agent or subagent with no shared context. Otherwise, the author re-derives each check from the source documents rather than from memory. A failure blocks approval.

- **Traceability:** every requirement maps to at least one component, one task, and one test (see the traceability matrix in SOLUTION-ARCHITECTURE.md).
- **Architecture consistency:** the architecture style in ARCHITECTURE-VISION.md matches the sections present in SOLUTION-ARCHITECTURE.md, as listed in playbook/architecture-patterns-guide.md.
- **Single Operation Pattern:** each operation lists its transaction boundary, the writes it makes, the events it emits (through the outbox), and its compensation if it spans services.
- **Acceptance criteria:** each is checkable as a test or command, with no unfilled placeholders.
- **Quality attributes:** each has a measurable target (for example, "p95 latency under 300 ms at 500 requests per second").
- **Open questions:** each has an owner and a due date, or it is listed as an accepted risk.
- **Cross-references:** section references between documents resolve to real sections.

## Single Operation Pattern

Applies to every architecture style. Each externally visible operation (a command, a request, or a job step) is one unit of work with one transaction boundary:

1. Its writes commit or roll back together.
2. Events leaving the operation are written in the same transaction (transactional outbox) and published only after commit.
3. Across services, the operation becomes a saga. Each step is itself a single operation with its own compensation.
4. Retries are safe: the operation is idempotent, keyed by a request or command ID.

The detail for each style is in playbook/architecture-patterns-guide.md ("Architecture Styles and Required Sections").

## Architecture Compliance Review (Phase G)

Before implementation starts, and again before each release, check the solution against the architecture:
- Each ADR is respected, or a superseding ADR exists.
- Each architecture principle still holds, with evidence.
- The technology choices are on the standards register (playbook/technology-architecture-guide.md), or have an ADR.
- The traceability matrix has no gaps.
Record the result in the review log.

## Change Management (Phase H)

Any change to an approved document goes through a change request:

1. **Request:** what changes, why, and who raised it.
2. **Impact analysis:** which documents, building blocks, tasks and tests are affected.
3. **Decision:** approve, reject, or defer, recorded by the approver in the document's header.
4. **Update:** the document moves back to Draft, its version changes, and the affected documents are re-reviewed. A replaced decision gets a new ADR that supersedes the old one.

## Architecture Repository

Keep governance artefacts in one place: `docs/architecture-repository/`, with these folders:
- `principles/`: the architecture principles, in the four-field format (Name, Statement, Rationale, Implications).
- `playbook/`: the technology standards register.
- `building-blocks/`: the ABBs and SBBs.
- `patterns/`: the reusable patterns and styles.
- `contracts/`: the architecture contracts.
- ADRs stay in `docs/adr/` (see SOLUTION-ARCHITECTURE.md), not in this repository folder.

## Architecture Contract (template)

Signed by the architect and the implementation lead before implementation starts:

```markdown
# Architecture Contract: [Project Name]
**Architect:** [name] · **Implementation lead:** [name] · **Date:** [YYYY-MM-DD] · **Version:** [0.1]

- **Scope:** [the domains and building blocks covered]
- **Quality targets:** [the measurable targets from REQUIREMENTS.md, section 10.4]
- **Constraints:** [the principles and standards that must hold]
- **Deviations allowed:** [each one, with the ADR that approves it]
- **Verification:** [how compliance is checked, and how often]
```

## Phase Boundaries

| Boundary | Document under review | Gates |
|----------|-----------------------|-------|
| 0 → 1 | ARCHITECTURE-VISION.md | Security, Evaluator |
| 1 → 2 | REQUIREMENTS.md | Security, Evaluator |
| 2 → 3 | SOLUTION-ARCHITECTURE.md | Security, Evaluator |
| 3 → 4 | DELIVERY-ROADMAP.md | Evaluator |
| 4 → 5 | EXPERIENCE.md (optional) | Security (brand and data use), Evaluator |
| Final | BUILD-BRIEF.md | Security, Evaluator |
</content>

# Decision log

Approved decisions for this repository, with the reason for each. Entries are never edited or deleted. A changed decision gets a new entry that supersedes the old one. Maintained by the `repo-memory` skill.

| ID | Date | Decision | Reason | Supersedes | Approved by |
|----|------|----------|--------|------------|-------------|
| DEC-001 | 2026-12-02 | Documents use architecture-style names: REQUIREMENTS.md, SOLUTION-ARCHITECTURE.md, DELIVERY-ROADMAP.md, EXPERIENCE.md, BUILD-BRIEF.md | Names describe the architecture decision each document makes | - | user |
| DEC-002 | 2026-12-02 | Phase 0 is the Architecture Vision and produces ARCHITECTURE-VISION.md | Matches the Preliminary and Phase A stages | - | user |
| DEC-003 | 2026-12-02 | Guides renamed: architecture-vision-guide, technology-architecture-guide, architecture-patterns-guide | Match the phase or artefact each covers | - | user |
| DEC-004 | 2026-12-02 | Single Operation Pattern means one transaction per operation (writes commit together; events leave through an outbox after commit) | Keeps each operation atomic and retry-safe across styles | - | pending confirmation |
| DEC-005 | 2026-12-02 | Each phase boundary runs a security gate and an evaluator gate before approval | Catches threats and traceability gaps before sign-off | - | user |
| DEC-006 | 2026-12-02 | Legacy document names in existing projects are mapped, and renames need approval | Avoids silent changes to a user's files | - | user |
| DEC-007 | 2026-12-02 | Maintenance skills live in .claude/skills/ and .claude is no longer git-ignored | Keeps the maintenance tooling in version control | - | user |
| DEC-008 | 2026-12-02 | docs/ visuals are Mermaid diagrams in Markdown | Renders on GitHub with no build step | - | user |
| DEC-009 | 2026-12-02 | Confirms DEC-004: the Single Operation Pattern means one transaction per operation, with events written to a transactional outbox in the same transaction and published after commit | User confirmed the definition | - | user |
| DEC-010 | 2026-12-02 | The installer keeps the maintenance files (.claude/, CLAUDE.md, BACKLOG.md, docs/) in installed copies | Simplest option; no installer change needed | - | user |
| DEC-011 | 2026-12-02 | Maintenance subagents live in .claude/agents/: security-gate and evaluator-gate are read-only; doc-sync-runner and token-trimmer edit only after approval | Reviewers stay independent of the documents they check | - | user |
| DEC-012 | 2026-12-02 | The `references/` folder is renamed to `playbook/` | The folder holds the phase guides and gates; the name says what it is | - | user |
| DEC-013 | 2026-12-02 | The README "What It Does" section shows a Mermaid diagram; EXPERIENCE.md is described as optional | The earlier ASCII diagram misstated the document count and phase labels | - | user |
| DEC-014 | 2026-12-02 | Every change runs the completion-reviewer agent before it is reported complete, and a Fail means the change is not complete | Catches test, link, and record gaps before the user has to find them | - | user |
| DEC-015 | 2026-12-02 | The stale-name check exempts the legacy-document mapping sections and the check lists in completion-reviewer and doc-sync, because they name old terms on purpose | The checks would otherwise fail on the mapping they exist to support | - | user |
| DEC-016 | 2026-12-02 | Stakeholder column renamed to level of involvement (H/M/L); gaps are identified in Phases B to D and consolidated in the delivery roadmap (Phase E) | Matches the  stakeholder map and the Consolidated Gaps, Solutions and Dependencies matrix | - | user |
| DEC-017 | 2026-12-02 | Legacy document mapping is removed from the skill (guide section, Step 0 bullet, pipeline branch, README feature) | User request: not wanted | DEC-006 | user |
| DEC-018 | 2026-12-02 | The stale-name check exempts only the check-list lines in completion-reviewer and doc-sync; the legacy mapping exemption no longer applies | Follows DEC-017 | DEC-015 (legacy part only) | user |

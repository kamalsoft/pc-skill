# Pipeline

Each document is produced in one architecture phase. Each boundary passes the security and evaluator gates (see [playbook/gates.md](../playbook/gates.md)) before the user approves the document.

```mermaid
flowchart LR
    P0["Phase 0<br/>ARCHITECTURE-VISION.md<br/>Preliminary and Phase A"]
    P1["Phase 1<br/>REQUIREMENTS.md<br/>Phase B"]
    P2["Phase 2<br/>SOLUTION-ARCHITECTURE.md<br/>Phases C and D"]
    P3["Phase 3<br/>DELIVERY-ROADMAP.md<br/>Phases E and F"]
    P4["Phase 4<br/>EXPERIENCE.md<br/>optional"]
    P5["Phase 5<br/>BUILD-BRIEF.md<br/>handover"]

    P0 -->|"gates, approval"| P1
    P1 -->|"gates, approval"| P2
    P2 -->|"gates, approval"| P3
    P3 -->|"gates, approval"| P4
    P4 -->|"gates, approval"| P5
    P3 -->|"optional skip"| P5
```

## Gates at each boundary

```mermaid
flowchart TD
    D["Document written (Draft)"] --> S{"Security gate<br/>threat model, auth,<br/>secrets, data classification"}
    S -->|Fail| D
    S -->|Pass| E{"Evaluator gate<br/>traceability, consistency,<br/>Single Operation, criteria"}
    E -->|Fail| D
    E -->|Pass| A["Presented to approver"]
    A -->|Changes| D
    A -->|Approved| N["Next phase"]
```

## Phase 0 through the Architecture Vision

```mermaid
flowchart TD
    Start["Start"] --> Code{"Existing code<br/>or documents?"}
    Code -->|Yes| Scan["Scan: rlm_scan<br/>(Python or PowerShell)"]
    Code -->|No| Ask["Ask the five baseline questions"]
    Scan --> Gaps["Ask only the gaps"]
    Ask --> Style["Choose the architecture style"]
    Gaps --> Style
    Style --> Vision["Write ARCHITECTURE-VISION.md"]
```

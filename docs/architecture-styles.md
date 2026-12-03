# Architecture styles

The style is chosen in ARCHITECTURE-VISION.md. SOLUTION-ARCHITECTURE.md must contain the sections listed for that style. The Single Operation Pattern applies to all styles.

| Style | Choose when | Required sections in SOLUTION-ARCHITECTURE.md |
|-------|-------------|----------------------------------------------|
| Monolith (layered) | One team, one deployable, simple domain | Module map; database schema ownership; layer rules |
| Modular monolith | One deployable, boundaries must be enforced | Module contracts; per-module data ownership; allowed dependency rules |
| Microservices | Independent scaling and deployment, separate teams | Service catalogue; contracts per service; deployment topology; saga and compensation plan |
| SOA / ESB | Integration with existing enterprise systems | Service registry; integration catalogue; message bus and routing rules |
| Event-driven | Loose coupling, async work, audit needs | Event catalogue; ordering and delivery guarantees; idempotency rules; dead-letter handling |
| CQRS | Read and write models differ greatly | Command model; read models; projection rules; stated consistency model |
| CQRS + Event Sourcing | Full audit history, replayable state | Event schema and versioning; snapshot policy; replay and rebuild procedure |
| Serverless / FaaS | Spiky load, managed services | Function inventory; timeout and cold-start limits; cost model; state location |
| Hexagonal / Clean | Domain must stay independent of frameworks | Port list; adapter list; dependency direction rule |

Full detail is in [playbook/architecture-patterns-guide.md](../playbook/architecture-patterns-guide.md).

```mermaid
flowchart LR
    Vision["ARCHITECTURE-VISION.md<br/>style decision"] --> Mono["Monolith"]
    Vision --> MMono["Modular monolith"]
    Vision --> MS["Microservices"]
    Vision --> SOA["SOA / ESB"]
    Vision --> ED["Event-driven"]
    Vision --> CQRS["CQRS"]
    CQRS --> ES["CQRS + Event Sourcing"]
    Vision --> Sls["Serverless"]
    Vision --> Hex["Hexagonal / Clean"]
```

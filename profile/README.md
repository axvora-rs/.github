<div align="center">
    
# AXVORA

**Build anywhere. Deploy anywhere. Own everything.**

The composable application foundation for Rust.

Build backend applications, distributed systems and AI-enabled services with independent libraries, explicit contracts and infrastructure you control.

[Framework](https://github.com/axvora-rs/axvora) · [Quickstart](https://github.com/axvora-rs/axvora#quickstart) · [Crates.io](https://crates.io/crates/axvora) · [Examples](https://github.com/axvora-rs/integration) · [Repositories](https://github.com/orgs/axvora-rs/repositories)
</div>

---

## Build the application. Compose the infrastructure.

Your business logic should not be defined by your database, cloud provider, deployment topology or AI model.

AXVORA brings application infrastructure together through shared contracts while keeping individual capabilities independently usable. Adopt a single library in an existing Rust application or compose a broader application stack.

- **Start small.** Select the capabilities your application needs.
- **Stay in control.** Keep infrastructure choices explicit and avoid mandatory hosted services as a design goal.
- **Evolve deliberately.** Introduce distributed boundaries when the application needs them, not before.
- **Build with evidence.** Treat tests, security controls and reproducible verification as engineering requirements.

## From idea to operation

AXVORA's developer-platform vision connects the entire application lifecycle for developers and AI coding agents.

```mermaid
flowchart LR
    A[Discover] --> B[Create] --> C[Develop] --> D[Validate] --> E[Deploy] --> F[Evolve]
    F --> C
```

| Stage | Direction |
| :--- | :--- |
| Discover | Explore capabilities, contracts and reference applications |
| Create | Scaffold applications and select infrastructure capabilities |
| Develop | Compose services, integrate providers and diagnose local failures |
| Validate | Run component, architecture, security and integration checks |
| Deploy | Produce reproducible artifacts for selected infrastructure |
| Evolve | Upgrade dependencies, migrate providers and change deployment boundaries |

This is the lifecycle direction, not a claim that every stage is fully automated today. Consult the framework and harness documentation for available commands and supported workflows.

## Architecture

```mermaid
flowchart TB
    APP["Business Logic & Application Services"]

    APP --> FACADE["AXVORA Framework"]
    APP --> LIBS["Independent Libraries"]

    FACADE --> RUNTIME["Application Runtime"]
    FACADE --> LIBS
    RUNTIME --> LIBS

    subgraph LIBS["Capability Libraries"]
        DATA["Data"]
        ID["Identity"]
        AI["AI"]
        CRYPTO["Crypto"]
        MSG["Messaging"]
        STORAGE["Storage"]
        ENT["Enterprise"]
    end

    LIBS --> FOUNDATION["Shared Contracts & Foundation"]

    FOUNDATION --> RUST["Rust"]

    style APP fill:#312e81,color:#ffffff,stroke:#6366f1
    style FACADE fill:#4f46e5,color:#ffffff,stroke:#6366f1
    style FOUNDATION fill:#312e81,color:#ffffff,stroke:#6366f1
```

AXVORA is organized around four architectural boundaries:

| Layer | Responsibility |
| :--- | :--- |
| Foundation | Shared types, service contracts, context and error conventions |
| Capabilities | Independently usable infrastructure libraries |
| Runtime | Service composition, dependency validation and lifecycle management |
| Framework | Unified application configuration, feature composition and developer tooling |

Dependencies flow toward shared contracts. Concrete infrastructure is selected at the composition boundary.

The diagram describes the target architecture. Individual capability maturity is documented in its repository.

## One application model. Multiple deployment topologies.

Start with a modular monolith. Introduce independent services when scaling, isolation or operational requirements justify them.

```mermaid
flowchart LR
    subgraph A["Modular Monolith"]
        direction TB
        A1["Orders"]
        A2["Billing"]
        A3["Documents"]
        A1 --> A2
        A2 --> A3
    end

    subgraph B["Hybrid"]
        direction TB
        B1["Orders + Documents"]
        B2["Billing Service"]
        B1 <-->|"Transport"| B2
    end

    subgraph C["Distributed Services"]
        direction TB
        C1["Orders Service"]
        C2["Billing Service"]
        C3["Documents Service"]
        C1 <-->|"Transport"| C2
        C2 <-->|"Transport"| C3
    end

    A -->|"Extract"| B
    B -->|"Scale independently"| C
```

The objective is to preserve application contracts and business logic across deployment models while keeping network boundaries, consistency guarantees and failure behavior explicit.

| Topology | Typical use case |
| :--- | :--- |
| Embedded | Simple deployment and shared process resources |
| Standalone | Independent service ownership and scaling |
| Hybrid | Incremental migration toward distributed infrastructure |

## Provider-independent infrastructure

Application code depends on explicit capability contracts rather than concrete infrastructure implementations.

```mermaid
flowchart TD
    APP["Application Use Cases"]
    APP --> DB["Database Contract"]
    APP --> STORE["Storage Contract"]
    APP --> MODEL["Model Provider Contract"]

    DB --> PG["PostgreSQL"]
    DB --> SQLITE["SQLite"]
    DB --> MYSQL["MySQL"]

    STORE --> FS["Filesystem"]
    STORE --> S3["S3-compatible"]
    STORE --> AZURE["Azure Blob"]

    MODEL --> LOCAL["Ollama"]
    MODEL --> CLOUD["OpenAI-compatible"]

    style APP fill:#312e81,color:#ffffff,stroke:#6366f1
```

Providers expose their own capabilities and constraints. AXVORA does not assume that different engines, protocols or model providers offer identical behavior.

Infrastructure providers are optional. Applications should only include the dependencies they actually require.

See individual repositories for supported configurations and verification status.

## The ecosystem

### Core Infrastructure

| Repository | Technical scope |
| :--- | :--- |
| [axvora](https://github.com/axvora-rs/axvora) | Framework facade, feature composition, CLI and application scaffolding |
| [foundation](https://github.com/axvora-rs/foundation) | Shared types, contracts and foundational abstractions |
| [runtime](https://github.com/axvora-rs/runtime) | Application host, lifecycle, service dependencies and communication |
| [data](https://github.com/axvora-rs/data) | Database providers, transactions, migrations and structured queries |

### Distributed Infrastructure

| Repository | Technical scope |
| :--- | :--- |
| [messaging](https://github.com/axvora-rs/messaging) | Transactional outbox/inbox, event delivery, durable jobs and workers |
| [storage](https://github.com/axvora-rs/storage) | Streaming object storage, filesystem and cloud storage adapters |
| [enterprise](https://github.com/axvora-rs/enterprise) | Documents, notifications, workflows, calendars and application capabilities |

### Security & Intelligence

| Repository | Technical scope |
| :--- | :--- |
| [identity](https://github.com/axvora-rs/identity) | Authentication, authorization, RBAC, ABAC and multi-tenancy |
| [crypto](https://github.com/axvora-rs/crypto) | Cryptographic policy, envelope encryption, KMS and post-quantum capabilities |
| [ai](https://github.com/axvora-rs/ai) | Model providers, routing, agents, MCP, A2A, retrieval and memory |

### Developer Platform

| Repository | Technical scope |
| :--- | :--- |
| [harness](https://github.com/axvora-rs/harness) | Structured requirements, agentic engineering, quality gates and verification evidence |
| [integration](https://github.com/axvora-rs/integration) | Cross-library compatibility, reference applications and integration tests |
| [studio](https://github.com/axvora-rs/studio) | Planned graphical developer experience and architecture exploration |

## Trust is engineered, not promised.

### Security across application boundaries

Security is treated as an application-wide architectural concern rather than an isolated middleware feature.

```mermaid
flowchart TD
    REQ["Incoming Request / Tool Invocation"]
    REQ --> AUTH["Authentication"]
    AUTH --> CTX["Principal & Tenant Context"]
    CTX --> POLICY["Authorization Policy"]
    POLICY --> OP["Application Operation"]
    OP --> DATA["Tenant-scoped Data"]
    OP --> STORAGE["Scoped Storage"]
    OP --> AI["Authorized AI Tools"]
    DATA --> CRYPTO["Cryptographic Protection"]
    STORAGE --> CRYPTO
    OP --> AUDIT["Audit & Observability"]

    style POLICY fill:#312e81,color:#ffffff,stroke:#6366f1
    style CRYPTO fill:#312e81,color:#ffffff,stroke:#6366f1
```

The security architecture combines:

- Explicit authentication and authorization boundaries.
- Tenant-scoped capability interfaces.
- Cryptographic policy and external key management.
- Bounded AI execution and authorized tool invocation.
- Structured diagnostics and sensitive-data redaction.

This is the intended integration model. Security guarantees apply only to verified implementations and operations routed through the relevant enforcement boundaries.

### Privacy, sovereignty and compliance

AXVORA aims to support data minimization, explicit data flows, controlled retention and deletion, sensitive-data redaction and infrastructure ownership. Compliance-oriented controls and evidence can help application teams evaluate their obligations; they do not establish legal compliance or certification.

### Cryptographic agility

The security direction includes established cryptographic implementations, explicit algorithm and key-management policies, migration paths and evaluation of post-quantum capabilities. Support for individual primitives does not imply end-to-end quantum resistance.

## AI as an application capability

AI integrates with application services through explicit provider, retrieval and tool contracts rather than bypassing ordinary business logic.

```mermaid
flowchart LR
    APP["Application"] --> GATEWAY["Model Gateway"]
    GATEWAY --> LOCAL["Local Models"]
    GATEWAY --> CLOUD["Cloud Models"]

    APP --> AGENT["Bounded Agent Runtime"]
    AGENT --> POLICY["Authorization"]
    POLICY --> TOOLS["Tool Registry"]
    TOOLS --> OPS["Business Operations"]

    AGENT --> RAG["Retrieval & Memory"]
    AGENT --> MCP["MCP / A2A"]
```

AXVORA AI is designed to support model-independent applications, local and remote inference, structured outputs, retrieval, bounded agents and protocol interoperability.

AI remains optional. Business services must remain usable without a model provider.

### AI-assisted engineering

The [Engineering Harness](https://github.com/axvora-rs/harness) addresses a different layer: helping developers and coding agents work with structured requirements, scoped context, explicit tool permissions and verification evidence. Runtime AI capabilities and development-time agents remain distinct. Generated configuration is not proof of effective runtime isolation.

## Engineering & Verification

AXVORA distinguishes between implementation and verification.

```mermaid
flowchart LR
    REQ["Requirements"] --> IMP["Implementation"]
    IMP --> TEST["Component Tests"]
    TEST --> CONF["Provider Conformance"]
    CONF --> INT["Ecosystem Integration"]
    INT --> RELEASE["Release Verification"]
```

Verification includes, where applicable:

| Quality gate | Purpose |
| :--- | :--- |
| Architecture | Dependency boundaries and service contracts |
| Feature matrix | Independent and combined Cargo features |
| Conformance | Provider-specific behavior and compatibility |
| Security | Dependency auditing and security regression checks |
| Integration | Cross-repository and application-level behavior |
| Release | Package integrity and reproducible verification |

The Engineering Harness connects requirements, implementation tasks and verification evidence to support both human and AI-assisted development.

## Performance and operational reliability

**Built for performance. Designed for scale. Proven by evidence.**

AXVORA's engineering direction prioritizes bounded resource usage, explicit failure semantics, cancellation, graceful shutdown, backpressure and measurable performance. Benchmark claims require documented workloads, versions, hardware and reproducible results.

Deployment targets such as native binaries, OCI containers and Compose are part of the lifecycle direction. Kubernetes and other environments require configuration-specific validation. Distributed deployments must explicitly address network failures, consistency, service identity and observability.

## Getting started

Explore the framework and reference applications:

- [AXVORA Framework](https://github.com/axvora-rs/axvora)
- [Integration and reference applications](https://github.com/axvora-rs/integration)

Individual libraries are designed to remain usable outside the AXVORA runtime.

## Project status

AXVORA is under active development. Public APIs, provider compatibility and deployment capabilities may evolve.

The published release line and release-candidate status are tracked separately. Check [crates.io](https://crates.io/crates/axvora) and [GitHub releases](https://github.com/axvora-rs/axvora/releases) for available versions. A release candidate is not a published stable release.

Compilation, fixture-based tests and live infrastructure verification represent different evidence levels. Production readiness must be evaluated for the specific capability and configuration.

---

## Contributing

Explore the repository relevant to your use case. Reproducible bug reports, focused integration examples, documentation improvements and provider-specific test evidence are valuable contributions. Check each repository for its contribution and licensing requirements.

---

**Build modular. Compose freely. Deploy independently.**

Rust · Open Source

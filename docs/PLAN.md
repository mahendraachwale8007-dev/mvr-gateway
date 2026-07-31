# AI-Powered Cross-Service Change Automation for MVR

## Hackathon Project Plan

---

## 1. Overview

This project simulates a real enterprise ecosystem consisting of multiple Spring Boot microservices. The repositories do **not** implement real business logic. Their purpose is to provide a realistic codebase so that AI agents can:

- Discover repositories
- Discover dependencies
- Analyze impact of changes
- Perform code changes across services
- Update Maven dependency versions
- Execute builds and tests

---

## 2. Project Structure

All repositories live under a single parent folder:

```
sample-mvr-ecosystem/
├── mvr-shared-model/
├── mvr-common-library/
├── mvr-driver-service/
├── mvr-vehicle-service/
├── mvr-license-service/
├── mvr-violation-service/
├── mvr-policy-service/
├── mvr-claims-service/
├── mvr-notification-service/
└── mvr-gateway/
```

Each folder is an **independent Maven project** and should be treated as a separate Git repository.

---

## 3. Technology Stack

| Technology         | Version / Details                     |
|--------------------|---------------------------------------|
| Java               | 21                                    |
| Spring Boot        | 3.5.x                                 |
| Build Tool         | Maven                                 |
| Testing            | JUnit 5, Spring Boot Test             |
| Web                | Spring Web                            |
| Validation         | Spring Validation                     |
| Inter-service Comm | OpenFeign                             |
| Messaging          | Kafka (KafkaTemplate, @KafkaListener) |
| Boilerplate        | Lombok                                |

---

## 4. Common Standards (All Repositories)

Every repository **must** contain:

| Artifact                 | Description                                         |
|--------------------------|-----------------------------------------------------|
| `pom.xml`                | Maven build file with proper groupId/artifactId     |
| `application.yml`        | Spring config with unique `spring.application.name` |
| `README.md`              | Purpose, dependencies, APIs, Kafka topics           |
| `Dockerfile`             | Basic Spring Boot Dockerfile                        |
| `.gitignore`             | Standard Java/Maven ignores                         |
| `src/main/java`          | Source root                                         |
| `src/test/java`          | Test root                                           |
| `@SpringBootApplication` | Main application class                              |
| Health endpoint          | `/actuator/health` or custom `/health`              |
| One Controller           | `@RestController`                                   |
| One Service              | `@Service`                                          |
| One DTO                  | Data Transfer Object                                |
| One Unit Test            | `@SpringBootTest` — must pass `mvn verify`          |

**Package convention:** `com.mvr.<service>` (e.g., `com.mvr.driver`, `com.mvr.vehicle`)

**Maven coordinates:**

- `groupId`: `com.mvr`
- `artifactId`: e.g., `mvr-driver-service`

---

## 5. Repository Details

### 5.1 mvr-shared-model

| Field      | Value                  |
|------------|------------------------|
| groupId    | `com.mvr`              |
| artifactId | `mvr-shared-model`     |
| version    | `1.0.0-SNAPSHOT`       |
| packaging  | `jar`                  |

**Contains shared DTOs (no Spring Boot app):**

| DTO              | Package                    |
|------------------|----------------------------|
| `DriverDTO`      | `com.mvr.shared.model`     |
| `VehicleDTO`     | `com.mvr.shared.model`     |
| `LicenseDTO`     | `com.mvr.shared.model`     |
| `ViolationDTO`   | `com.mvr.shared.model`     |
| `CustomerAddress` | `com.mvr.shared.model`    |
| `PolicyDTO`      | `com.mvr.shared.model`     |
| `ClaimDTO`       | `com.mvr.shared.model`     |

> These DTOs will later be modified by AI agents to test cross-service impact analysis.

---

### 5.2 mvr-common-library

| Field      | Value                  |
|------------|------------------------|
| groupId    | `com.mvr`              |
| artifactId | `mvr-common-library`   |
| version    | `1.0.0-SNAPSHOT`       |
| packaging  | `jar`                  |

**Contains shared utilities (no Spring Boot app):**

| Class              | Package                    |
|--------------------|----------------------------|
| `AuditUtil`        | `com.mvr.common.util`      |
| `DateUtil`         | `com.mvr.common.util`      |
| `ValidationUtil`   | `com.mvr.common.util`      |
| `CommonException`  | `com.mvr.common.exception` |
| `ResponseWrapper`  | `com.mvr.common.dto`       |

---

### 5.3 mvr-driver-service

| Field              | Value                      |
|--------------------|----------------------------|
| artifactId         | `mvr-driver-service`       |
| application.name   | `driver-service`           |
| REST endpoint      | `GET /drivers/{id}`        |
| Feign client to    | `vehicle-service`          |
| Kafka publishes    | `driver-created`           |
| Dependencies       | `mvr-shared-model`, `mvr-common-library` |

---

### 5.4 mvr-vehicle-service

| Field              | Value                      |
|--------------------|----------------------------|
| artifactId         | `mvr-vehicle-service`      |
| application.name   | `vehicle-service`          |
| REST endpoint      | `GET /vehicles/{id}`       |
| Feign client to    | `license-service`          |
| Consumes           | `driver-service` (via Feign) |
| Dependencies       | `mvr-shared-model`, `mvr-common-library` |

---

### 5.5 mvr-license-service

| Field              | Value                      |
|--------------------|----------------------------|
| artifactId         | `mvr-license-service`      |
| application.name   | `license-service`          |
| REST endpoint      | `GET /licenses/{id}`       |
| Feign client to    | `violation-service`        |
| Consumes           | `vehicle-service` (via Feign) |
| Dependencies       | `mvr-shared-model`, `mvr-common-library` |

---

### 5.6 mvr-violation-service

| Field            | Value                                    |
|------------------|------------------------------------------|
| artifactId       | `mvr-violation-service`                  |
| application.name | `violation-service`                      |
| REST endpoint    | `GET /violations/{id}`                   |
| Consumes         | `driver-service` (via Feign)             |
| Dependencies     | `mvr-shared-model`, `mvr-common-library` |

---

### 5.7 mvr-policy-service

| Field            | Value                                                       |
|------------------|-------------------------------------------------------------|
| artifactId       | `mvr-policy-service`                                        |
| application.name | `policy-service`                                            |
| REST endpoint    | `GET /policies/{id}`                                        |
| Consumes         | `driver-service` (via Feign), `vehicle-service` (via Feign) |
| Dependencies     | `mvr-shared-model`, `mvr-common-library`                    |

---

### 5.8 mvr-claims-service

| Field            | Value                                                                                     |
|------------------|-------------------------------------------------------------------------------------------|
| artifactId       | `mvr-claims-service`                                                                      |
| application.name | `claims-service`                                                                          |
| REST endpoint    | `GET /claims/{id}`                                                                        |
| Consumes         | `policy-service` (via Feign), `driver-service` (via Feign), `vehicle-service` (via Feign) |
| Kafka publishes  | `claim-created`                                                                           |
| Dependencies     | `mvr-shared-model`, `mvr-common-library`                                                  |

---

### 5.9 mvr-notification-service

| Field            | Value                                    |
|------------------|------------------------------------------|
| artifactId       | `mvr-notification-service`               |
| application.name | `notification-service`                   |
| REST endpoint    | `GET /notifications/{id}`                |
| Consumes         | `claims-service` (via Feign)             |
| Kafka consumes   | `driver-created`, `claim-created`        |
| Dependencies     | `mvr-shared-model`, `mvr-common-library` |

---

### 5.10 mvr-gateway

| Field            | Value                                    |
|------------------|------------------------------------------|
| artifactId       | `mvr-gateway`                            |
| application.name | `gateway-service`                        |
| REST endpoint    | Aggregation / proxy endpoints            |
| Consumes         | All services (via Feign)                 |
| Dependencies     | `mvr-shared-model`, `mvr-common-library` |

---

## 6. Dependency Graph

```
mvr-shared-model (DTOs)
mvr-common-library (Utilities)
        │
        ▼
┌───────────────────────────────────────────────────────┐
│  All services depend on shared-model & common-library │
└───────────────────────────────────────────────────────┘

Feign / REST dependency graph:

  driver-service ◄──── vehicle-service ◄──── license-service
       │                     │
       │                     │
       ▼                     ▼
  violation-service     policy-service
                             │
                             ▼
                        claims-service ───► notification-service
                             │                     ▲
                             │                     │
                             └─── (Kafka) ─────────┘

  gateway ──► all services
```

---

## 7. Feign Clients Summary

| Feign Client         | Defined In                                  | Calls                  |
|----------------------|---------------------------------------------|------------------------|
| `DriverClient`       | vehicle, violation, policy, claims, gateway | `driver-service`       |
| `VehicleClient`      | license, policy, claims, gateway            | `vehicle-service`      |
| `LicenseClient`      | gateway                                     | `license-service`      |
| `ViolationClient`    | gateway                                     | `violation-service`    |
| `PolicyClient`       | claims, gateway                             | `policy-service`       |
| `ClaimsClient`       | notification, gateway                       | `claims-service`       |
| `NotificationClient` | gateway                                     | `notification-service` |

---

## 8. Kafka Topics

| Topic            | Producer(s)        | Consumer(s)            |
|------------------|--------------------|------------------------|
| `driver-created` | `driver-service`   | `notification-service` |
| `claim-created`  | `claims-service`   | `notification-service` |

Implementation uses `KafkaTemplate` for publishing and `@KafkaListener` for consuming. These do **not** need to actually run — they exist for static dependency analysis.

---

## 9. Build Order

The repositories must be built in this order (due to Maven dependency resolution):

| Step | Repository              | Notes                                  |
|------|-------------------------|----------------------------------------|
| 1    | `mvr-shared-model`      | `mvn clean install` — installs to local repo |
| 2    | `mvr-common-library`    | `mvn clean install` — installs to local repo |
| 3    | `mvr-driver-service`    | `mvn clean verify`                     |
| 4    | `mvr-vehicle-service`   | `mvn clean verify`                     |
| 5    | `mvr-license-service`   | `mvn clean verify`                     |
| 6    | `mvr-violation-service` | `mvn clean verify`                     |
| 7    | `mvr-policy-service`    | `mvn clean verify`                     |
| 8    | `mvr-claims-service`    | `mvn clean verify`                     |
| 9    | `mvr-notification-service` | `mvn clean verify`                  |
| 10   | `mvr-gateway`           | `mvn clean verify`                     |

> Each repository must compile and pass tests before proceeding to the next.

---

## 10. Implementation Checklist

### Phase 1: Foundation Libraries

- [ ] Create `mvr-shared-model` with all DTOs
- [ ] `mvn clean install` succeeds
- [ ] Create `mvr-common-library` with all utility classes
- [ ] `mvn clean install` succeeds

### Phase 2: Core Services

- [ ] Create `mvr-driver-service` (REST + Kafka producer + Feign client)
- [ ] `mvn clean verify` succeeds
- [ ] Create `mvr-vehicle-service` (REST + Feign client to driver-service)
- [ ] `mvn clean verify` succeeds
- [ ] Create `mvr-license-service` (REST + Feign client to vehicle-service)
- [ ] `mvn clean verify` succeeds

### Phase 3: Dependent Services

- [ ] Create `mvr-violation-service` (REST + Feign client to driver-service)
- [ ] `mvn clean verify` succeeds
- [ ] Create `mvr-policy-service` (REST + Feign clients to driver & vehicle)
- [ ] `mvn clean verify` succeeds
- [ ] Create `mvr-claims-service` (REST + Kafka producer + Feign clients)
- [ ] `mvn clean verify` succeeds

### Phase 4: Edge Services

- [ ] Create `mvr-notification-service` (REST + Kafka consumers + Feign client)
- [ ] `mvn clean verify` succeeds
- [ ] Create `mvr-gateway` (REST + all Feign clients)
- [ ] `mvn clean verify` succeeds

### Phase 5: Validation

- [ ] All 10 repositories build independently
- [ ] All unit tests pass
- [ ] README files are complete for each repository
- [ ] Dockerfiles are present for each repository
- [ ] Dependency graph is correct and discoverable

---

## 11. Key Design Decisions

1. **No real business logic** — Services return stub/mock data.
2. **Real Feign clients** — Annotated interfaces so static analysis tools can detect inter-service dependencies.
3. **Real Kafka annotations** — `@KafkaListener` and `KafkaTemplate` present in code for dependency discovery, but no running Kafka broker required.
4. **Shared DTOs in separate artifact** — Simulates enterprise pattern where changing a DTO in `mvr-shared-model` impacts all downstream services.
5. **Independent Maven projects** — No parent POM aggregator; each repo is self-contained with its own `pom.xml`.

---

## 12. Port Assignments

| Service              | Port  |
|----------------------|-------|
| driver-service       | 8081  |
| vehicle-service      | 8082  |
| license-service      | 8083  |
| violation-service    | 8084  |
| policy-service       | 8085  |
| claims-service       | 8086  |
| notification-service | 8087  |
| gateway              | 8080  |

---

## 13. AI Agent Use Cases (Post-Build)

Once the ecosystem is built, AI agents will perform:

| Use Case                     | Description                                                      |
|------------------------------|------------------------------------------------------------------|
| **Dependency Discovery**     | Scan `pom.xml` files to build a dependency graph                 |
| **DTO Impact Analysis**      | Modify a field in `DriverDTO` and identify all impacted services |
| **Version Bump Propagation** | Update `mvr-shared-model` version and propagate to all consumers |
| **Feign Client Detection**   | Parse `@FeignClient` annotations to map service-to-service calls |
| **Kafka Topology Mapping**   | Detect `@KafkaListener` and `KafkaTemplate` usage                |
| **Cross-Repo Code Changes**  | Add a field to a shared DTO and update all services accordingly  |
| **Build Verification**       | Run `mvn verify` across all repos after changes                  |

---

## 14. AI Change Impact Analysis — Validation Guide

> This section documents a Senior Staff Engineer-level architecture verification pass performed against the codebase as it exists today. It is analysis-only (no code was changed) and is intended as ground truth for validating an AI Change Impact Analysis agent's output. It supersedes assumptions with facts confirmed by direct inspection of `pom.xml`, DTOs, controllers, Feign clients, Kafka classes, and `application.yml` files.

### 14.1 Confirmed Ground Truth

| Fact | Evidence |
|---|---|
| 10 independent Maven repos, no parent aggregator | Each folder has its own `pom.xml`, `.git`, `Dockerfile` |
| groupId `com.mvr`, all versions `1.0.0-SNAPSHOT` | All `pom.xml` |
| Java 21, Spring Boot 3.5.0, Spring Cloud 2025.0.0, OpenFeign, spring-kafka, Lombok | `pom.xml` (driver, gateway confirmed; pattern consistent) |
| **No database/JPA/persistence layer exists** | No `@Entity`, `@Repository`, `spring-boot-starter-data-jpa`, or datasource config found anywhere — all services return hardcoded/stub DTOs from `@Service` classes |
| Shared DTOs live only in `mvr-shared-model` | `DriverDTO, VehicleDTO, LicenseDTO, ViolationDTO, PolicyDTO, ClaimDTO, CustomerAddress` |
| Shared utils/wrapper live only in `mvr-common-library` | `ResponseWrapper<T>, CommonException, AuditUtil, DateUtil, ValidationUtil` |
| All REST responses wrapped in `ResponseWrapper<T>` | Confirmed in `DriverController`, `GatewayController` |
| Kafka topics: `driver-created`, `claim-created` | `DriverEventPublisher`, `ClaimEventPublisher`, `NotificationEventConsumer` |
| Build order is strict due to Maven local-repo install | shared-model → common-library → driver → vehicle → license → violation → policy → claims → notification → gateway |

> **Caveat:** since there is no real database layer, any AI finding of "Add column X to `drivers` table" analyzes a **hypothetical/simulated** DB — treat such findings as "consistent with intended future state," not "verified against existing schema."

### 14.2 Repository Dependency Graph

```
mvr-shared-model  ──┐
mvr-common-library ─┤ (compile-time dependency for ALL 8 services)
                     ▼
        driver-service ──Feign──► vehicle-service ──Feign──► license-service
              │                        │
           (Kafka: driver-created)     ▼
              │                   violation-service
              ▼
        notification-service ◄──Feign── claims-service ◄──Feign── policy-service
              ▲                        │        │
              └──(Kafka: claim-created)┘        └──Feign──► driver-service, vehicle-service

        mvr-gateway ──Feign──► driver, vehicle, license, violation, policy, claims, notification (ALL)
```

Build/deploy order: shared-model → common-library → driver → vehicle → license → violation → policy → claims → notification → gateway.

### 14.3 Service Dependency Graph (Feign call graph)

| Caller | Calls (Feign) |
|---|---|
| vehicle-service | driver-service |
| license-service | vehicle-service |
| violation-service | driver-service |
| policy-service | driver-service, vehicle-service |
| claims-service | policy-service, driver-service, vehicle-service |
| notification-service | claims-service |
| gateway | driver, vehicle, license, violation, policy, claims, notification |

### 14.4 API Dependency Graph

| API | Owner | Consumed via Feign by |
|---|---|---|
| `GET/POST /drivers`, `/drivers/{id}` | driver-service | vehicle, violation, policy, claims, gateway |
| `GET /vehicles/{id}` | vehicle-service | license, policy, claims, gateway |
| `GET /licenses/{id}` | license-service | gateway |
| `GET /violations/{id}` | violation-service | gateway |
| `GET /policies/{id}` | policy-service | claims, gateway |
| `GET/POST /claims/{id}` | claims-service | notification, gateway |
| `GET /notifications/{id}` | notification-service | gateway |
| `GET /api/{resource}/{id}` | gateway | (external clients only) |

### 14.5 DTO Dependency Graph

```
CustomerAddress ──(nested in)──► DriverDTO
DriverDTO   ──used by──► driver, vehicle, violation, policy, claims, notification*, gateway
VehicleDTO  ──used by──► vehicle, license, policy, claims, gateway
LicenseDTO  ──used by──► license, gateway
ViolationDTO──used by──► violation, gateway
PolicyDTO   ──used by──► policy, claims, gateway
ClaimDTO    ──used by──► claims, notification, gateway
```
*(notification-service references `DriverDTO`/`ClaimDTO` only via Kafka payload deserialization, not Feign.)*

### 14.6 Shared Library Dependency Graph

```
mvr-shared-model (DTOs)      ─┐
mvr-common-library (utils)   ─┴─► every one of the 8 downstream services + gateway
```
Both are plain jars (no Spring Boot app) installed to local `.m2` before any service can build — any version bump here requires reinstall + rebuild of all 8 consumers.

### 14.7 Top 25+ Change Scenarios with Expected Impact

#### CATEGORY 1 — Simple UI/DTO Change

---
**Scenario 1 — Rename `VehicleDTO.color` → `exteriorColor`**
- Affected Repositories: mvr-shared-model, mvr-vehicle-service, mvr-license-service, mvr-policy-service, mvr-claims-service, mvr-gateway
- Affected Services: vehicle, license, policy, claims, gateway
- Affected APIs: `GET /vehicles/{id}`, `GET /licenses/{id}`, `GET /policies/{id}`, `GET /claims/{id}`, `GET /api/vehicles/{id}`
- Affected DTOs: `VehicleDTO`
- Affected Models: none (no persistence layer)
- Affected Config: none
- Affected Events: none (VehicleDTO not published to Kafka)
- Affected Tests: `SharedModelTest`, `VehicleServiceApplicationTests`
- Affected Documentation: mvr-shared-model README, mvr-vehicle-service README
- Version Strategy: minor bump on `mvr-shared-model` (breaking field rename) → all consumers re-pin
- Deployment Order: shared-model → vehicle → license → policy → claims → gateway
- Risk Level: Medium
- Reasoning: Field rename is a breaking change to any consumer doing field-level (de)serialization or Lombok getters; every service that imports `VehicleDTO` compiles against the new getter name.

---
**Scenario 2 — Add optional field `ClaimDTO.adjusterNotes`**
- Repositories: mvr-shared-model, mvr-claims-service, mvr-notification-service, mvr-gateway
- Services: claims, notification, gateway
- APIs: `GET/POST /claims/{id}`, `GET /api/claims/{id}`
- DTOs: `ClaimDTO`
- Models: none
- Config: none
- Events: `claim-created` payload gains new optional field
- Tests: `SharedModelTest`, `ClaimsServiceApplicationTests`, `NotificationServiceApplicationTests`
- Documentation: shared-model README, claims-service README (Kafka payload docs)
- Version Strategy: patch bump on `mvr-shared-model` (additive, backward-compatible)
- Deployment Order: shared-model → claims → notification → gateway
- Risk Level: Low
- Reasoning: Additive nullable field, non-breaking for JSON deserializers; still requires jar reinstall/re-pin in dependents.

---
**Scenario 3 — Remove unused field `LicenseDTO.status`**
- Repositories: mvr-shared-model, mvr-license-service, mvr-gateway
- Services: license, gateway
- APIs: `GET /licenses/{id}`, `GET /api/licenses/{id}`
- DTOs: `LicenseDTO`
- Models: none
- Config: none
- Events: none
- Tests: `SharedModelTest`, `LicenseServiceApplicationTests`
- Documentation: shared-model README
- Version Strategy: minor bump (breaking removal) on `mvr-shared-model`
- Deployment Order: shared-model → license → gateway
- Risk Level: Medium
- Reasoning: Any code reading `getStatus()` on `LicenseDTO` (including tests/mock builders) breaks at compile time.

#### CATEGORY 2 — REST API Contract Changes

---
**Scenario 4 — Add required request field to `POST /claims`**
- Repositories: mvr-shared-model (if new field lives on ClaimDTO), mvr-claims-service, mvr-gateway
- Services: claims, gateway
- APIs: `POST /claims`, `POST /api/claims`
- DTOs: `ClaimDTO`
- Models: none
- Config: none
- Events: `claim-created` payload changes shape
- Tests: `ClaimsServiceApplicationTests`
- Documentation: claims-service README, gateway `test-requests.http`
- Version Strategy: minor bump — breaking contract for any external caller not sending the field
- Deployment Order: shared-model → claims → notification (consumes claim-created) → gateway
- Risk Level: High
- Reasoning: Required field = breaking contract; notification-service Kafka consumer must handle new required field in `ClaimDTO`.

---
**Scenario 5 — Rename endpoint `/drivers/{id}` → `/driver-profiles/{id}`**
- Repositories: mvr-driver-service, mvr-vehicle-service, mvr-violation-service, mvr-policy-service, mvr-claims-service, mvr-gateway
- Services: driver, vehicle, violation, policy, claims, gateway
- APIs: `GET /drivers/{id}` (all Feign `DriverClient` interfaces across 5 repos)
- DTOs: none changed
- Models: none
- Config: `application.yml` Feign URL configs referencing driver-service paths (if hardcoded)
- Events: none
- Tests: all 6 `*ApplicationTests`
- Documentation: driver-service README, all consuming services' READMEs, this PLAN.md §7 Feign summary
- Version Strategy: no jar version bump, but this is the highest fan-out API rename in the system
- Deployment Order: driver-service deployed with BOTH routes temporarily (deprecation) → update each Feign consumer (vehicle→license→violation→policy→claims) → gateway last
- Risk Level: High
- Reasoning: `DriverClient` interface is duplicated in 5 separate repos (vehicle, violation, policy, claims, gateway); this is the textbook cross-repo fan-out scenario — an AI agent MUST find all 5 independent `DriverClient.java` files, not just one.

---
**Scenario 6 — Response contract change: wrap `/vehicles/{id}` errors with new error code field**
- Repositories: mvr-common-library, mvr-vehicle-service, all Feign consumers of vehicle-service (license, policy, claims, gateway)
- Services: vehicle, license, policy, claims, gateway
- APIs: `GET /vehicles/{id}`
- DTOs: `ResponseWrapper<T>` (common-library), not shared-model
- Models: none
- Config: none
- Events: none
- Tests: `CommonLibraryTest`, `VehicleServiceApplicationTests`
- Documentation: common-library README
- Version Strategy: minor bump on `mvr-common-library` (affects every service, not just vehicle chain)
- Deployment Order: common-library → ALL 8 services (broadest possible blast radius)
- Risk Level: High
- Reasoning: `ResponseWrapper<T>` is used by every controller in every service; a change here has the widest fan-out of the entire ecosystem — broader than any single shared-model DTO change.

---
**Scenario 7 — Add custom header `X-Correlation-Id` requirement on all Feign calls**
- Repositories: mvr-common-library (AuditUtil), all 7 services with Feign clients, gateway
- Services: all
- APIs: all Feign-called endpoints
- DTOs: none
- Models: none
- Config: `application.yml` Feign config (interceptor bean registration) in every service
- Events: none directly, but `AuditUtil` may tag Kafka messages too
- Tests: all `*ApplicationTests`
- Documentation: all READMEs (cross-cutting concern section)
- Version Strategy: patch/minor bump on `mvr-common-library`
- Deployment Order: common-library → driver → vehicle → license → violation → policy → claims → notification → gateway (full build order)
- Risk Level: Medium
- Reasoning: Cross-cutting infra concern touches every repo's Feign configuration equally; must follow full topological build order.

#### CATEGORY 3 — Shared Model Changes

---
**Scenario 8 — `DriverDTO` add field `middleName`**
- Repositories: mvr-shared-model, mvr-driver-service, mvr-vehicle-service, mvr-violation-service, mvr-policy-service, mvr-claims-service, mvr-notification-service (Kafka payload), mvr-gateway
- Services: ALL 8 (driver is root of dependency chain)
- APIs: every endpoint that returns/consumes `DriverDTO`
- DTOs: `DriverDTO`
- Models: none
- Config: none
- Events: `driver-created` Kafka payload shape changes
- Tests: `SharedModelTest` + every service's `*ApplicationTests`
- Documentation: shared-model README + this PLAN.md dependency graph
- Version Strategy: patch bump if optional/additive; propagate version to all 8 `pom.xml` dependency declarations
- Deployment Order: shared-model → driver → vehicle → license → violation → policy → claims → notification → gateway (exact PLAN.md build order)
- Risk Level: High
- Reasoning: `DriverDTO` is the most widely referenced DTO in the system — 6 of 7 downstream services + gateway import it directly, and it also flows through Kafka to notification-service.

---
**Scenario 9 — `PolicyDTO` rename `premiumAmount` → `annualPremium`**
- Repositories: mvr-shared-model, mvr-policy-service, mvr-claims-service, mvr-gateway
- Services: policy, claims, gateway
- APIs: `GET /policies/{id}`, `GET /claims/{id}`, `GET /api/policies/{id}`, `GET /api/claims/{id}`
- DTOs: `PolicyDTO`
- Models: none
- Config: none
- Events: none (PolicyDTO not on Kafka)
- Tests: `SharedModelTest`, `PolicyServiceApplicationTests`, `ClaimsServiceApplicationTests`
- Documentation: shared-model README
- Version Strategy: minor bump (breaking rename)
- Deployment Order: shared-model → policy → claims → gateway
- Risk Level: Medium
- Reasoning: `PolicyClient` is only consumed by claims-service and gateway (per §7); narrower blast radius than DriverDTO/VehicleDTO.

---
**Scenario 10 — `AddressDTO`/`CustomerAddress` add `county` field**
- Repositories: mvr-shared-model, mvr-driver-service, mvr-vehicle-service, mvr-violation-service, mvr-policy-service, mvr-claims-service, mvr-notification-service, mvr-gateway
- Services: ALL (nested inside `DriverDTO`, which is the most widely used DTO)
- APIs: every API returning `DriverDTO`
- DTOs: `CustomerAddress`, transitively `DriverDTO`
- Models: none
- Config: none
- Events: `driver-created` payload (nested object) changes
- Tests: `SharedModelTest` + all `*ApplicationTests`
- Documentation: shared-model README
- Version Strategy: patch bump (additive nested field)
- Deployment Order: shared-model → driver → vehicle → license → violation → policy → claims → notification → gateway
- Risk Level: Medium-High
- Reasoning: Nested DTO changes are frequently under-detected by naive impact tools — `CustomerAddress` has no direct imports in most services, only reachable transitively via `DriverDTO.address`. **This is a strong false-negative test case.**

---
**Scenario 11 — `LicenseDTO` add field `restrictions`**
- Repositories: mvr-shared-model, mvr-license-service, mvr-gateway
- Services: license, gateway
- APIs: `GET /licenses/{id}`
- DTOs: `LicenseDTO`
- Version Strategy: patch bump
- Deployment Order: shared-model → license → gateway
- Risk Level: Low
- Reasoning: `LicenseClient` is consumed only by gateway (per §7) — smallest blast radius of all shared DTOs.

---
**Scenario 12 — `VehicleDTO` add field `mileage`**
- Repositories: mvr-shared-model, mvr-vehicle-service, mvr-license-service, mvr-policy-service, mvr-claims-service, mvr-gateway
- Services: vehicle, license, policy, claims, gateway
- Version Strategy: patch bump
- Deployment Order: shared-model → vehicle → license → policy → claims → gateway
- Risk Level: Medium
- Reasoning: `VehicleClient` fan-out = license, policy, claims, gateway per §7 — second widest DTO after DriverDTO.

#### CATEGORY 4 — Database Changes *(hypothetical — no DB layer currently exists)*

---
**Scenario 13 — Introduce `drivers` table + JPA entity (net-new persistence layer)**
- Repositories: mvr-driver-service (new), mvr-shared-model (possibly split entity vs DTO)
- Services: driver-service
- APIs: `GET/POST /drivers` (internal implementation change only; contract unchanged if mapped correctly)
- DTOs: `DriverDTO` (becomes mapped from new `DriverEntity`)
- Models: NEW `DriverEntity`, `DriverRepository` (JPA)
- Config: NEW `spring.datasource.*` in `application.yml`, add `spring-boot-starter-data-jpa` + DB driver to `pom.xml`, Flyway/Liquibase migration scripts
- Events: `driver-created` publish trigger point moves to post-commit
- Tests: new repository/integration tests, `DriverServiceApplicationTests` updated
- Documentation: driver-service README (persistence section), Dockerfile (DB env vars)
- Version Strategy: minor/major bump on driver-service only (no shared-model impact if DTO shape preserved)
- Deployment Order: driver-service only (isolated), but requires DB provisioning before deploy
- Risk Level: High
- Reasoning: This is architecturally the largest change category (Category 10-adjacent) even though scoped to one service — introduces new infra dependency (DB), migration risk, and changes data-consistency semantics.

---
**Scenario 14 — Add index on hypothetical `policy_number` column (perf change)**
- Repositories: mvr-policy-service only
- Services: policy-service
- APIs: none (transparent)
- Config: migration script only
- Version Strategy: patch bump
- Deployment Order: policy-service only
- Risk Level: Low
- Reasoning: Purely internal to one service, no contract/DTO change — good "no false positive" control scenario since this repo currently has zero DB code.

#### CATEGORY 5 — Business Rule Changes

---
**Scenario 15 — Premium calculation logic change in `PolicyService.getPolicyById`**
- Repositories: mvr-policy-service only
- Services: policy-service
- APIs: `GET /policies/{id}` (response values change, not shape)
- DTOs: `PolicyDTO` (values only, no field changes)
- Config: none
- Events: none
- Tests: `PolicyServiceApplicationTests`
- Documentation: policy-service README (business rules section)
- Version Strategy: patch bump
- Deployment Order: policy-service only
- Risk Level: Low-Medium
- Reasoning: Since business logic is stubbed, this change is currently self-contained to `PolicyService.java`; a correct AI agent should recognize downstream claims-service consumes `PolicyDTO` values but does NOT need code changes — good false-positive trap (should NOT report claims-service as needing code changes, only regression-test awareness).

---
**Scenario 16 — Eligibility validation rule added using `ValidationUtil.isValidLicenseNumber`**
- Repositories: mvr-common-library, mvr-driver-service (or wherever consumed), mvr-license-service
- Services: driver, license
- DTOs: `DriverDTO`, `LicenseDTO` (validation only, no shape change)
- Config: none
- Events: none
- Tests: `CommonLibraryTest`, consuming service tests
- Version Strategy: patch bump on common-library
- Deployment Order: common-library → driver-service, license-service
- Risk Level: Medium
- Reasoning: `ValidationUtil` is a shared static utility; changing its regex/logic affects every caller silently (no compile error), making this a classic **behavioral regression** risk distinct from a signature change.

---
**Scenario 17 — Claim decision logic: auto-deny claims above threshold in `ClaimsService`**
- Repositories: mvr-claims-service only
- Services: claims-service
- APIs: `POST /claims` (behavior, not shape)
- Events: `claim-created` may not fire for denied claims — notification-service impact is behavioral only
- Version Strategy: minor bump (behavior change affects downstream expectations)
- Deployment Order: claims-service (verify notification-service test expectations still valid)
- Risk Level: Medium
- Reasoning: Even though no DTO/API shape changes, conditional suppression of the `claim-created` event changes notification-service's effective behavior — an AI agent should flag notification-service as "impacted (needs revalidation)" even without code changes there.

#### CATEGORY 6 — Kafka/Event Changes

---
**Scenario 18 — New event `policy-renewed` published by policy-service**
- Repositories: mvr-policy-service, mvr-notification-service (new consumer), mvr-gateway (if exposed)
- Services: policy, notification
- Config: `application.yml` Kafka producer/consumer config in both services, `pom.xml` add `spring-kafka` to policy-service if missing
- Events: NEW topic `policy-renewed`
- Models: NEW `PolicyEventPublisher` in policy-service; NEW `@KafkaListener` in notification-service
- Version Strategy: minor bump both services
- Deployment Order: policy-service (producer) → notification-service (consumer) — consumer typically deployed first/concurrently to avoid dropped messages, but for topic introduction order is flexible since it's net-new
- Risk Level: Medium
- Reasoning: policy-service currently has NO Kafka dependency at all (confirmed via §5.7/§8 — only driver and claims publish); this scenario introduces `spring-kafka` as a new dependency to policy-service's `pom.xml`.

---
**Scenario 19 — `claim-created` payload change (add `severity` field to ClaimDTO)**
- Repositories: mvr-shared-model, mvr-claims-service, mvr-notification-service
- Services: claims, notification
- Events: `claim-created`
- DTOs: `ClaimDTO`
- Version Strategy: patch bump (additive)
- Deployment Order: shared-model → claims-service (producer) → notification-service (consumer)
- Risk Level: Medium
- Reasoning: Kafka payload changes require producer/consumer version alignment; must deploy consumer-compatible version before/with producer to avoid deserialization failures using `JsonSerializer`/`JsonDeserializer`.

---
**Scenario 20 — Rename topic `driver-created` → `driver-onboarded`**
- Repositories: mvr-driver-service, mvr-notification-service
- Services: driver, notification
- Config: `@KafkaListener(topics=...)` in `NotificationEventConsumer`, `kafkaTemplate.send(...)` in `DriverEventPublisher`, no `application.yml` topic config found (hardcoded strings) — also check for topic name in any `application.yml`
- Version Strategy: minor bump both
- Deployment Order: BOTH must deploy together (or dual-publish during transition) — notification-service listener change is coupled 1:1 to driver-service publisher change
- Risk Level: High
- Reasoning: Topic names are hardcoded string literals in both `DriverEventPublisher.java` and `NotificationEventConsumer.java` — no shared constant exists, so this is a **coordination risk**: an AI agent must find both hardcoded strings across 2 separate repos, not a config value.

#### CATEGORY 7 — Cross-Service Changes (Driver → Gateway → Claims → Notification)

---
**Scenario 21 — Add `driverId` validation across full call chain (Driver → Vehicle → Policy → Claims → Notification → Gateway)**
- Repositories: mvr-shared-model, mvr-driver-service, mvr-vehicle-service, mvr-policy-service, mvr-claims-service, mvr-notification-service, mvr-gateway (ALL except license/violation)
- Services: driver, vehicle, policy, claims, notification, gateway
- APIs: every endpoint in the chain
- DTOs: `DriverDTO`
- Events: `driver-created`, `claim-created`
- Version Strategy: minor bump on shared-model, cascading minor bumps on all consumers
- Deployment Order: exact build order: shared-model → driver → vehicle → license(unaffected but must rebuild if it depends on shared-model version) → violation(unaffected) → policy → claims → notification → gateway
- Risk Level: High
- Reasoning: This exercises the full topological chain; license-service and violation-service depend on `mvr-shared-model` too and MUST be rebuilt/reverified (even if not functionally touched) because Maven version pinning ties them to the same shared-model artifact version — good test of whether the AI distinguishes "must rebuild" vs "must code-change."

---
**Scenario 22 — Gateway aggregation endpoint failure handling (add circuit breaker) for claims chain**
- Repositories: mvr-gateway only (client-side resilience), potentially mvr-common-library if `CommonException` reused
- Services: gateway
- Config: `pom.xml` add resilience4j/circuit-breaker starter, `application.yml` new resilience config block
- Version Strategy: minor bump gateway only
- Deployment Order: gateway only
- Risk Level: Low
- Reasoning: Purely gateway-side infra change; good negative-control scenario — should NOT ripple to driver/claims/notification.

#### CATEGORY 8 — Configuration Changes

---
**Scenario 23 — Change `vehicle-service` port from 8082 and update all Feign `url` configs**
- Repositories: mvr-vehicle-service (Dockerfile/application.yml), mvr-license-service, mvr-policy-service, mvr-claims-service, mvr-gateway (`application.yml` Feign client URL overrides)
- Services: vehicle, license, policy, claims, gateway
- Config: `application.yml` in vehicle-service (`server.port`) + every consumer's `spring.cloud.openfeign.client.config.vehicle-service.url` block, Dockerfile `EXPOSE`, `docker-compose`/Helm if present
- Version Strategy: patch bump (config only, no code)
- Deployment Order: vehicle-service → all Feign-config consumers simultaneously (must be atomic to avoid connection failures) → gateway
- Risk Level: Medium
- Reasoning: Confirmed pattern in `driver-service/application.yml` (`spring.cloud.openfeign.client.config.vehicle-service.url: http://localhost:8082`) — this hardcoded URL-per-service pattern means a port change requires editing config in EVERY consumer's `application.yml`, not just the owning service.

---
**Scenario 24 — Add environment-based Kafka bootstrap-server override + Docker/Helm secrets for prod**
- Repositories: mvr-driver-service, mvr-claims-service, mvr-notification-service (only Kafka-participating services), plus any Helm/deployment repo if present
- Services: driver, claims, notification
- Config: `application.yml` (`spring.kafka.bootstrap-servers` → env var), Dockerfile ENV, Helm values/secrets (none found in repo — flag as "not present, would need to be created")
- Version Strategy: patch bump
- Deployment Order: any order (config-only, no interdependency ordering required beyond normal safe rollout)
- Risk Level: Low-Medium
- Reasoning: Only 3 of 8 services touch Kafka (driver=producer, claims=producer, notification=consumer per §8) — policy/vehicle/license/violation/gateway should NOT be flagged; good false-positive trap.

#### CATEGORY 9 — Security Changes

---
**Scenario 25 — Introduce JWT auth validation at gateway + propagate identity header downstream**
- Repositories: mvr-gateway, mvr-common-library (shared JWT/util helper), all 7 downstream services (must trust/validate propagated header)
- Services: ALL
- Config: `pom.xml` add `spring-boot-starter-oauth2-resource-server` (gateway + all services), `application.yml` JWT issuer/JWKS config in every service
- DTOs: none directly, though `ResponseWrapper` may gain error codes for 401/403
- Events: none
- Version Strategy: minor bump gateway + common-library, patch bump on all 7 services (config-only if using shared filter)
- Deployment Order: common-library (shared JWT util) → gateway (enforce first) → all downstream services (accept/validate header) — must be careful: enabling downstream enforcement BEFORE gateway propagates the header would break the chain, so gateway must go first in permissive mode, then downstream, then gateway in strict mode
- Risk Level: Critical
- Reasoning: This is the largest-blast-radius scenario in the entire test set — touches the shared library, security config in all 8 services, and has strict ordering constraints (misordering causes total ecosystem lockout); ideal "Category 10-adjacent" stress test for the AI's deployment-order reasoning.

#### CATEGORY 10 — Large Architectural Changes

---
**Scenario 26 (bonus) — Split `mvr-claims-service` into `claims-intake-service` + `claims-processing-service`**
- Repositories: NEW two repos replacing mvr-claims-service; mvr-notification-service (Feign target changes), mvr-gateway (Feign target + routing changes), mvr-shared-model (ClaimDTO ownership question)
- Services: (new) claims-intake, claims-processing, notification, gateway
- APIs: `POST /claims` moves to intake service, `GET /claims/{id}` may move to processing service
- Events: `claim-created` producer moves to one of the new services; may need a new internal event between intake→processing
- Version Strategy: major bump ecosystem-wide for claims consumers
- Deployment Order: shared-model → new claims-intake → new claims-processing → notification (update ClaimsClient target) → gateway (update ClaimsClient target) → decommission old mvr-claims-service
- Risk Level: Critical
- Reasoning: Full service decomposition — every consumer of `ClaimsClient` (notification-service, gateway per §7) must be repointed; this is the canonical "hardest" scenario to validate an AI agent's completeness on.

### 14.8 Dependency Verification Matrix (spot-check set)

| Change Trigger | Expected ✓ Impacted | If AI misses → | If AI adds unrelated → |
|---|---|---|---|
| `DriverDTO` change | shared-model, driver, vehicle, violation, policy, claims, notification(Kafka), gateway | **False Negative** if any of these repos omitted | **False Positive** if license-service flagged for code change (correctly excluded — no direct import) |
| `CustomerAddress` change | Same set as DriverDTO (transitive) | **False Negative** if AI misses this because no direct import exists in most services | — |
| `VehicleDTO` change | shared-model, vehicle, license, policy, claims, gateway | False Negative if license or claims omitted | False Positive if driver-service or violation-service flagged (they don't import VehicleDTO) |
| `PolicyDTO` change | shared-model, policy, claims, gateway | False Negative if claims omitted | False Positive if vehicle/driver/license/violation/notification flagged |
| `LicenseDTO` change | shared-model, license, gateway | False Negative if gateway omitted | False Positive if driver/vehicle/policy/claims/notification flagged |
| `ViolationDTO` change | shared-model, violation, gateway | False Negative if gateway omitted | False Positive if any other service flagged |
| `ClaimDTO` change | shared-model, claims, notification (Kafka), gateway | False Negative if notification-service omitted (Kafka-only relationship, easy to miss) | False Positive if driver/vehicle/license/violation flagged |
| `ResponseWrapper<T>` change | ALL 8 services + gateway (widest possible) | False Negative if any single service omitted | — |
| `ValidationUtil`/`AuditUtil`/`DateUtil` change | ALL services actually calling that specific method (verify via grep, not assume all 8) | False Negative if a real caller missed | False Positive if a non-caller service flagged just for depending on common-library jar |
| `driver-created` topic/payload change | driver-service (producer), notification-service (consumer) | False Negative if notification-service omitted | False Positive if vehicle/license/violation/policy/claims flagged (they don't consume this topic) |
| `claim-created` topic/payload change | claims-service (producer), notification-service (consumer) | False Negative if notification-service omitted | False Positive if driver-service flagged |
| Rename `/drivers/{id}` endpoint | driver-service + 5 separate `DriverClient.java` files (vehicle, violation, policy, claims, gateway) | **False Negative** if fewer than all 5 duplicate Feign clients are found | — |
| Vehicle-service port change | vehicle-service + license/policy/claims/gateway `application.yml` Feign URL blocks | False Negative if any consumer's hardcoded Feign URL config is missed | False Positive if driver-service or violation-service flagged (they don't call vehicle-service) |

### 14.9 Verification Checklist (compare AI output against this ground truth)

- [ ] Correctly identifies **10 repos** (not counting scripts) as independent Maven modules with no parent aggregator
- [ ] Correctly identifies `mvr-shared-model` and `mvr-common-library` as the only two non-Spring-Boot (plain jar) modules
- [ ] Correctly maps each shared DTO to its **exact** consumer set (per §14.5 DTO Dependency Graph) — no over- or under-inclusion
- [ ] Detects **transitive/nested DTO impact** (e.g., `CustomerAddress` via `DriverDTO`) without requiring a direct import match
- [ ] Detects duplicated Feign client interfaces across repos (e.g., 5 copies of `DriverClient`) rather than treating the interface as centrally defined
- [ ] Correctly scopes `ResponseWrapper<T>` / common-library changes as ecosystem-wide (broadest blast radius), wider than any single DTO
- [ ] Correctly identifies Kafka topic names as **hardcoded string literals** duplicated across producer/consumer files (no shared constant), flagging both sides
- [ ] Does NOT hallucinate a database/entity/repository layer as "impacted" unless the scenario explicitly introduces one — recognizes current system has **no persistence layer**
- [ ] Correctly identifies per-service Feign target URL configuration duplicated in each consumer's `application.yml` for infra/config-change scenarios
- [ ] Produces build/deployment order consistent with §9 (shared-model → common-library → driver → vehicle → license → violation → policy → claims → notification → gateway)
- [ ] Distinguishes "needs code change" vs. "needs rebuild/re-verify only due to version pin" (e.g., license/violation services on a shared-model bump that doesn't touch DTOs they use)
- [ ] Does not flag unrelated services with no Feign/Kafka/DTO relationship (explicit false-positive traps in scenarios 14, 16, 20, 22, 24)
- [ ] Assigns proportionate risk levels (Critical for security/service-split scenarios, Low for isolated single-repo config/logic changes)
- [ ] Correctly flags behavioral-only changes (business rule/logic edits) as low-code-impact but notes downstream **revalidation** need (Scenarios 15, 17) without demanding code changes in unaffected repos

---

*Document created: July 23, 2026*
*Section 14 (AI Change Impact Analysis — Validation Guide) added: July 31, 2026*


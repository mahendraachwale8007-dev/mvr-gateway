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

*Document created: July 23, 2026*


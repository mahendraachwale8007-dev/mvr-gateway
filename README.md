# mvr-gateway

## Purpose
API Gateway that aggregates and proxies calls to all MVR microservices.

## Maven Coordinates
- **groupId:** `com.mvr`
- **artifactId:** `mvr-gateway`
- **version:** `1.0.0-SNAPSHOT`

## Dependencies
- `mvr-shared-model:1.0.0-SNAPSHOT`
- `mvr-common-library:1.0.0-SNAPSHOT`

## Exposed APIs
| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/drivers/{id}` | Proxy to driver-service |
| GET | `/api/vehicles/{id}` | Proxy to vehicle-service |
| GET | `/api/licenses/{id}` | Proxy to license-service |
| GET | `/api/violations/{id}` | Proxy to violation-service |
| GET | `/api/policies/{id}` | Proxy to policy-service |
| GET | `/api/claims/{id}` | Proxy to claims-service |
| GET | `/api/notifications/{id}` | Proxy to notification-service |
| GET | `/api/health` | Health check |

## Consumed APIs
| Service | Endpoint | Via |
|---------|----------|-----|
| driver-service | `/drivers/{id}` | Feign |
| vehicle-service | `/vehicles/{id}` | Feign |
| license-service | `/licenses/{id}` | Feign |
| violation-service | `/violations/{id}` | Feign |
| policy-service | `/policies/{id}` | Feign |
| claims-service | `/claims/{id}` | Feign |
| notification-service | `/notifications/{id}` | Feign |

## Kafka Topics
None

## Build
```bash
mvn clean verify
```


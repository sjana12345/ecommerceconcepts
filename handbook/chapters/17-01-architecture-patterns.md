# Chapter 17.1 — Architecture Patterns

## 17.1.1 Monolith vs. Microservices

| Dimension | Monolith | Microservices |
|---|---|---|
| Deployment | Single unit | Independently deployable services |
| Scaling | Scale the whole app together | Scale individual services independently (e.g., scale checkout separately from CMS) |
| Development velocity (small team) | Faster initially (less operational overhead) | Slower initially (more infrastructure/coordination overhead) |
| Development velocity (large org) | Slower at scale (team coordination bottlenecks on one codebase) | Faster at scale (teams own independent services) |
| Failure isolation | A bug can bring down the whole system | A single service failure can be isolated (with proper circuit breakers) |

> 🎯 **Business Insight** — The right choice depends on organizational size and maturity as much as technical need — microservices solve a *team-scaling* problem as much as a *system-scaling* problem. A 5-person startup adopting microservices prematurely often pays significant operational tax for coordination problems it doesn't yet have.

## 17.1.2 Headless & Composable Architecture (Cross-Reference)

Full conceptual treatment in Chapter 1.2.6-1.2.7 (Headless, Composable, MACH). This chapter focuses on the underlying architectural mechanics.

```mermaid
flowchart TB
    subgraph Frontends
        WEB[Web]
        APP[Mobile]
        KIOSK[Kiosk]
    end
    subgraph Gateway
        APIGW[API Gateway]
    end
    subgraph Services
        CAT[Catalog Service]
        CART[Cart Service]
        ORD[Order Service]
        PAY[Payment Service]
        SEARCH[Search Service]
    end
    subgraph Data
        DB1[(Catalog DB)]
        DB2[(Order DB)]
        CACHE[(Redis Cache)]
        IDX[(Search Index)]
    end
    Frontends --> APIGW
    APIGW --> CAT --> DB1
    APIGW --> CART --> CACHE
    APIGW --> ORD --> DB2
    APIGW --> PAY
    APIGW --> SEARCH --> IDX
```

## 17.1.3 API Gateway

Centralizes cross-cutting concerns (authentication, rate limiting, request routing, logging) in front of multiple backend services, so individual services don't each reimplement these concerns — directly supporting the channel-integration patterns from Chapter 6.2.

## 17.1.4 CDN & Caching

| Layer | What's Cached | TTL Strategy |
|---|---|---|
| CDN (edge) | Static assets, images, often full HTML for anonymous storefront pages | Long TTL + cache purge on publish |
| Application cache (Redis) | Session/cart data, computed pricing, frequently-read catalog data | Short-medium TTL, event-driven invalidation |
| Database query cache | Expensive aggregate queries (e.g., bestseller rankings) | Scheduled refresh |

> ⚠️ **Warning** — Caching cart/inventory/price data too aggressively is a common source of the "stale price at checkout" and "phantom stock" bugs discussed in Chapters 4.2.14 and 4.4.11 — always recompute these specific values server-side at the moment of truth (checkout/order placement), regardless of what's cached for display purposes.

## 17.1.5 Search Infrastructure

Elasticsearch/OpenSearch (or managed alternatives like Algolia) index catalog data for fast, faceted, typo-tolerant search (Chapter 4.8.3) — kept in sync with the catalog database via event-driven indexing (re-index on product update, not batch-only).

## 17.1.6 Event-Driven Architecture with Kafka/RabbitMQ

```mermaid
flowchart LR
    ORD[Order Service] -->|order.created event| BROKER[(Message Broker\nKafka/RabbitMQ)]
    BROKER --> INV[Inventory Service]
    BROKER --> NOTIF[Notification Service]
    BROKER --> CRM[CRM Sync Service]
    BROKER --> ERP[ERP Sync Service]
    BROKER --> ANALYTICS[Analytics Pipeline]
```

Event-driven architecture decouples producers (e.g., the order service) from consumers (inventory, notifications, CRM, ERP, analytics) — each consumer processes events independently and at its own pace, which is what makes the omnichannel sync patterns from Chapter 6.1.4 and ERP/CRM integration patterns from Chapters 15-16 reliable at scale.

## 17.1.7 CQRS (Command Query Responsibility Segregation)

Separates the write model (commands — e.g., "place order") from the read model (queries — e.g., "show order history"), allowing each to be optimized independently (writes optimized for consistency/correctness, reads optimized for speed/denormalization) — valuable in high-read, complex-catalog commerce systems where product read patterns (search, filtering, recommendations) look nothing like the write patterns (catalog management).

## 17.1.8 Saga Pattern

Manages distributed transactions across multiple services without a traditional single-database transaction — critical for order placement, which touches inventory, payment, and notification services that may each be separate systems.

```mermaid
sequenceDiagram
    participant ORD as Order Service
    participant INV as Inventory Service
    participant PAY as Payment Service

    ORD->>INV: Reserve inventory
    INV-->>ORD: Reserved
    ORD->>PAY: Charge payment
    alt Payment succeeds
        PAY-->>ORD: Success
        ORD->>ORD: Confirm order
    else Payment fails
        PAY-->>ORD: Failed
        ORD->>INV: Compensating action: Release reservation
    end
```

> 💡 **Tip** — The Saga pattern's "compensating action" (releasing the inventory reservation if payment fails) is the distributed-systems equivalent of a database rollback — essential for maintaining consistency when a single ACID transaction across services isn't possible.

## 17.1.9 Security Considerations

API Gateway is a natural enforcement point for authentication/authorization (Chapter 4.6) and rate limiting (Chapter 17.2) across all services; event-driven architectures need message-level authentication/encryption to prevent unauthorized event injection into the broker.

## 17.1.10 Scalability Considerations

Microservices/event-driven architecture enables independent scaling of hot paths (e.g., scale the catalog/search service heavily during a flash sale while checkout/payment services scale separately based on actual conversion volume) — directly relevant to the Black Friday/flash-sale scenarios discussed throughout this book (Chapters 5.19, 9.8.8).

## 17.1.11 KPIs & Analytics

Service-level latency (P50/P99) per microservice, event processing lag (time between event emission and consumer processing), cache hit rate, API Gateway request volume/error rate per route.

## 17.1.12 Testing Scenarios & Edge Cases

Saga compensating action failing itself (e.g., inventory release fails after a payment failure — needs a retry/dead-letter-queue strategy, not silent failure); event consumer falling behind (lag) during a traffic spike, causing stale downstream data (e.g., CRM sync delay during Black Friday); API Gateway becoming a single point of failure if not itself horizontally scaled/redundant.

## 17.1.13 Common Production Issues

> ⚠️ **Warning** — Distributed systems fail partially, not wholly — a common architecture mistake is not planning for "the payment service succeeded but the notification service is down," which without proper retry/dead-letter-queue handling can silently drop customer-facing confirmations while the underlying transaction is actually fine.

## 17.1.14 Best Practices

- Choose monolith vs. microservices based on organizational scaling needs, not just technical aspiration.
- Always implement compensating actions (Saga pattern) for any multi-service transaction, and test their failure paths explicitly.
- Use event-driven architecture with a durable message broker (not fire-and-forget HTTP calls) for cross-service communication where eventual consistency is acceptable.

## 17.1.15 Chapter Summary

- Monolith vs. microservices is fundamentally a team-scaling decision as much as a technical one.
- Event-driven architecture (Kafka/RabbitMQ), CQRS, and the Saga pattern are the core patterns enabling reliable, scalable commerce systems across independently-owned services.
- Distributed systems must be designed for partial failure — compensating actions and dead-letter queues are not optional extras.

## 17.1.16 Interview Questions

1. Why is the choice between monolith and microservices as much an organizational decision as a technical one?
2. Explain the Saga pattern and design the compensating action sequence for an order that fails at the shipping-label-generation step after payment has already succeeded.
3. What's the risk of caching cart/inventory data too aggressively, and how do you decide what's safe to cache versus what must always be computed fresh?

## 17.1.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design an event schema and consumer list for an `order.created` event in an event-driven architecture, specifying at least 4 downstream consumers (inventory, notification, CRM, ERP) and what each does with the event, referencing the relevant chapters for each integration.

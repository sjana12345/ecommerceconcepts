# Chapter 9.6 — Shopify: GraphQL, REST, Admin & Storefront APIs

## 9.6.1 API Surface Overview

| API | Purpose | Auth Model |
|---|---|---|
| **Admin API (GraphQL)** | Full store management — products, orders, customers, inventory | Access token (app-scoped) |
| **Admin API (REST)** | Legacy/simpler alternative to GraphQL Admin API (being progressively deprecated in favor of GraphQL) | Access token |
| **Storefront API (GraphQL)** | Public-facing, unauthenticated-scope storefront data for headless builds (Hydrogen, custom apps) | Storefront access token (public) |
| **Partner API** | App/partner account management | Partner-level auth |

> 📝 **Note** — Shopify has been steadily moving developers toward GraphQL as the primary Admin API surface; new API versions increasingly deprecate REST endpoints in favor of GraphQL equivalents. New integrations should default to GraphQL.

## 9.6.2 GraphQL Admin API Example — Fetching Orders

```graphql
query getRecentOrders {
  orders(first: 10, sortKey: CREATED_AT, reverse: true) {
    edges {
      node {
        id
        name
        totalPriceSet { shopMoney { amount currencyCode } }
        customer { email }
        lineItems(first: 5) {
          edges { node { title quantity } }
        }
      }
    }
  }
}
```

## 9.6.3 Storefront API Example — Product Query for Headless Frontend

```graphql
query getProduct($handle: String!) {
  product(handle: $handle) {
    id
    title
    priceRange { minVariantPrice { amount currencyCode } }
    variants(first: 10) {
      edges { node { id availableForSale price { amount } } }
    }
  }
}
```

## 9.6.4 Rate Limiting

Shopify uses a **leaky bucket** algorithm for rate limiting:
- REST Admin API: bucket size (e.g., 40 requests) that refills at a fixed rate (e.g., 2/sec) per API client per store.
- GraphQL Admin API: **query cost** based (each field/connection contributes points; a bucket of points refills over time), rather than a flat request count — meaning complex nested queries cost more "budget" than simple ones.

```json
{
  "extensions": {
    "cost": {
      "requestedQueryCost": 52,
      "actualQueryCost": 47,
      "throttleStatus": {
        "maximumAvailable": 1000,
        "currentlyAvailable": 953,
        "restoreRate": 50
      }
    }
  }
}
```

> 💡 **Tip** — Always inspect the `extensions.cost` object in GraphQL responses to proactively monitor rate limit consumption, rather than reactively handling 429 errors after they occur.

## 9.6.5 Bulk Operations for Large Datasets

For exports/imports exceeding normal rate limits, Shopify's **Bulk Operations API** runs an async job server-side and returns a downloadable JSONL file — essential for large catalogs/order histories (Chapter 9.1.6).

## 9.6.6 Sequence Diagram: Headless Storefront Data Flow

```mermaid
sequenceDiagram
    participant U as Customer Browser
    participant FE as Hydrogen Frontend
    participant SAPI as Storefront API
    participant AAPI as Admin API (Backend Only)

    U->>FE: Views product page
    FE->>SAPI: Query product data (public token)
    SAPI-->>FE: Product + pricing + availability
    FE-->>U: Rendered page
    Note over AAPI: Admin API only called from<br/>trusted backend, never browser
```

## 9.6.7 Security Considerations

Storefront API tokens are safe for client-side/public exposure (read-only, unauthenticated-scope); Admin API tokens must **never** be exposed client-side — always call Admin API from a trusted server/backend context. Scope tokens to minimum required permissions (Chapter 9.1.7).

## 9.6.8 Scalability Considerations

Design GraphQL queries to request only needed fields (over-fetching consumes query cost budget unnecessarily); use cursor-based pagination (`first`/`after`) correctly to avoid inefficient deep-offset pagination patterns.

## 9.6.9 KPIs & Analytics

API error rate (4xx/5xx), average query cost per request type, rate-limit throttling frequency, Bulk Operations job success/failure rate.

## 9.6.10 Testing Scenarios & Edge Cases

Query exceeding maximum allowed cost in a single request (must paginate/split); webhook and API data eventual-consistency window (a just-created order might not immediately appear in a subsequent API read in rare cases); expired/revoked access tokens (must handle re-auth gracefully).

## 9.6.11 Common Production Issues

> ⚠️ **Warning** — Building deeply nested GraphQL queries (e.g., orders → line items → product → variants → metafields all in one query) can quickly exceed cost budgets under load; break complex data needs into multiple, right-sized queries or use Bulk Operations for large-scale reads.

## 9.6.12 Best Practices

- Default new integrations to GraphQL Admin API over REST.
- Monitor `extensions.cost.throttleStatus` proactively rather than only handling 429 responses reactively.
- Use Bulk Operations for any data operation touching thousands+ of records.
- Never expose Admin API credentials in any client-side/browser context.

## 9.6.13 Chapter Summary

- Shopify's API surface spans GraphQL/REST Admin API (full store management, backend-only) and the Storefront API (public-safe, headless frontend use).
- GraphQL's query-cost-based rate limiting requires proactive monitoring, distinct from REST's simpler request-count throttling.
- Bulk Operations API is essential for large-scale data operations beyond standard rate limits.

## 9.6.14 Interview Questions

1. Why is it safe to expose a Storefront API token client-side but never an Admin API token?
2. How does Shopify's GraphQL query-cost rate limiting differ from a simple requests-per-second model, and why does that matter for query design?
3. When would you use the Bulk Operations API instead of standard paginated GraphQL queries?

## 9.6.15 Hands-On Exercise

> 🧪 **Try It Yourself** — Write a GraphQL query to fetch the last 50 orders with customer email and line item titles, then inspect the `extensions.cost` field in the response to determine how much of your rate-limit budget it consumed.

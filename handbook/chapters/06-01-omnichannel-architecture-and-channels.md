# Chapter 6.1 — Omnichannel Architecture & Channels

## 6.1.1 What Is Omnichannel Architecture?

The technical infrastructure enabling a customer to interact with a brand across multiple channels — web, app, physical store, marketplace, social — with consistent product, price, and (ideally) inventory visibility.

## 6.1.2 Single-Store vs. Multi-Store Omnichannel

- **Single-store omnichannel:** One retailer, one brand, multiple channels (web + app + POS) all reading from one commerce backend.
- **Multi-store omnichannel:** Multiple storefronts (different regions/brands under one company) each omnichannel-enabled individually, often sharing a centralized inventory/ERP layer.

## 6.1.3 Reference Architecture

```mermaid
flowchart TB
    subgraph Channels
        WEB[Website]
        APP[Mobile App]
        POS[In-Store POS]
        MP[Marketplaces]
        SOC[Social Commerce]
    end
    subgraph Core["Unified Commerce Core"]
        OMS[Order Management System]
        INV[Real-time Inventory Service]
        CUST[Unified Customer Profile]
        PRICE[Centralized Pricing/Promotions]
    end
    subgraph Fulfillment
        WH[Warehouses]
        STORE[Store-as-Fulfillment-Node]
        DARK[Dark Stores]
    end
    Channels --> Core
    Core --> Fulfillment
```

## 6.1.4 Warehouse Synchronization

Real-time (or near-real-time) inventory sync between warehouses, stores, and dark stores is the technical backbone of unified commerce (Chapter 1.2.5). Sync patterns:

| Pattern | Latency | Use Case |
|---|---|---|
| Real-time event-driven (webhooks/message queue) | Seconds | High-velocity SKUs, quick commerce, flash sales |
| Near-real-time polling | 1-5 minutes | Standard multi-channel retail |
| Batch sync | 15 min - hours | Low-velocity SKUs, legacy system constraints |

> ⚠️ **Warning** — Mixing sync patterns across channels for the same SKU (e.g., real-time on the website but batch-synced to a marketplace) is the most common root cause of marketplace overselling incidents (Chapter 4.2.14).

## 6.1.5 POS Integration (Preview — Full Detail Part XII)

In-store POS systems must read/write the same inventory and customer data as online channels for true unified commerce — covered in depth in Chapter 12.

## 6.1.6 Channel-Specific Considerations

| Channel | Key Consideration |
|---|---|
| Website | SEO, page speed, full catalog depth |
| Mobile App | Push notifications, offline-tolerant cart, biometric checkout |
| POS | Store associate tooling, offline mode for connectivity outages (Chapter 12) |
| Marketplace | Catalog feed mapping, marketplace-specific business rules (Part VII) |
| Social Commerce | Native checkout vs. redirect, platform catalog sync (Chapter 2.7) |

## 6.1.7 Security Considerations

Consistent authentication/session handling across channels (a customer logged in on the app should have a consistent identity when they call support or visit a store with loyalty lookup); channel-specific API keys/rate limits to contain the blast radius of a compromised channel integration.

## 6.1.8 Scalability & Performance

Event-driven architecture (Chapter 16 — Architecture) with a message broker (Kafka, RabbitMQ) decouples channel-specific traffic spikes (e.g., a marketplace flash sale) from core inventory/order services.

## 6.1.9 KPIs & Analytics

Cross-channel customer overlap rate (% of customers who use 2+ channels), channel-level conversion rate, inventory sync latency (P50/P99), omnichannel customer LTV vs. single-channel LTV (omnichannel customers typically show meaningfully higher LTV — a key business case metric).

## 6.1.10 Testing Scenarios & Edge Cases

Inventory sold simultaneously on two channels within the sync latency window (must resolve gracefully — one order cancelled/backordered with clear customer communication); customer profile merge conflicts when the same person shops as guest on web and logged-in on app.

## 6.1.11 Common Production Issues

> ⚠️ **Warning** — "Split-brain" inventory: a store-level POS system and the central e-commerce inventory system both believe they hold authoritative stock counts after a connectivity outage, leading to conflicting reconciliation. Design POS offline-mode with clear conflict-resolution rules (Chapter 12).

## 6.1.12 Best Practices

- Treat inventory as a single real-time service consumed by all channels, never channel-owned copies.
- Build channel integration with circuit breakers/backpressure so one channel's traffic spike doesn't degrade others.
- Invest in a unified customer identity layer early — retrofitting it after channels have diverged is expensive.

## 6.1.13 Chapter Summary

- Omnichannel architecture centers on a unified core (OMS, real-time inventory, customer profile, centralized pricing) feeding multiple channel-specific frontends.
- Inconsistent sync latency across channels for the same SKU is the top cause of omnichannel-related overselling.
- Omnichannel customers demonstrate materially higher LTV, making the architecture investment a clear business case, not just a technical preference.

## 6.1.14 Interview Questions

1. Why does mixing real-time and batch inventory sync across channels for the same SKU create overselling risk?
2. Design a conflict-resolution strategy for a POS system that goes offline and reconnects with inventory counts diverging from the central system.
3. What architectural pattern would you use to prevent a marketplace flash-sale traffic spike from degrading the website's checkout performance?

## 6.1.15 Hands-On Exercise

> 🧪 **Try It Yourself** — Design an event schema (e.g., `inventory.updated`) that a message broker would carry from the central inventory service to all subscribed channels (website, app, POS, marketplace connector), including the fields needed to prevent duplicate/out-of-order processing.

# Chapter 7.1 — Quick Commerce & Dark Store Operations

## 7.1.1 Single vs. Multiple Dark Stores

A single dark store serves one micro-region; as demand grows, operators add more dark stores to increase coverage and reduce average delivery distance (and time) rather than scaling up any single store's size — network densification, not store growth, is the scaling lever (Chapter 2.3.6).

```mermaid
flowchart TB
    subgraph Network["Dark Store Network - City"]
        DS1[Dark Store A\nRadius 2km]
        DS2[Dark Store B\nRadius 2km]
        DS3[Dark Store C\nRadius 2km]
    end
    Network --> CENTRAL[Central Demand Forecasting\n& Replenishment Planning]
```

## 7.1.2 Delivery Radius & Geofencing

Each dark store serves a fixed geofenced radius (typically 2-3 km); the order routing engine (Chapter 6.3.2) assigns incoming orders to the correct dark store based on customer location, falling back to a neighboring dark store if the primary is out of stock or over capacity.

## 7.1.3 Inventory Allocation Across Dark Stores

Each dark store holds independent, real-time inventory (not pooled) — Chapter 5.4.7. Central replenishment planning uses per-store historical demand patterns (hour-of-day, day-of-week) to set restock frequency and quantities per SKU per store.

## 7.1.4 Order Routing (Quick Commerce Specific)

```mermaid
sequenceDiagram
    participant C as Customer App
    participant ROUTE as Routing Engine
    participant DS as Dark Store System

    C->>ROUTE: Order (location, items)
    ROUTE->>ROUTE: Identify dark stores covering location
    ROUTE->>DS: Check stock at nearest dark store
    alt In stock
        ROUTE->>DS: Assign order
    else Out of stock at nearest
        ROUTE->>DS: Check next-nearest dark store
    end
```

## 7.1.5 Delivery Partner (Rider) Management

Riders are typically assigned algorithmically based on proximity to the dark store, current load (deliveries in progress), and shift schedule. Fleet management systems track rider location in real time for both dispatch optimization and customer-facing tracking.

## 7.1.6 Picking Workflow

```mermaid
flowchart TD
    A[Order Received at Dark Store] --> B[Picking Task Generated\n- optimized aisle sequence]
    B --> C[Picker Scans Items]
    C --> D{Item Found?}
    D -->|Yes| E[Add to Basket]
    D -->|No - Phantom Stock| F[Flag Discrepancy + Substitute/Cancel Line]
    E --> G[All Items Picked]
    F --> G
    G --> H[Handover to Packer]
```

> 🎯 **Business Insight** — Picking time (target under 3 minutes per order in top-tier quick commerce operations) is optimized via aisle layout design (high-velocity items placed for shortest picker travel distance) — a physical/operations lever as important as any software optimization.

## 7.1.7 Packing

Packing station consolidates picked items, applies cold-chain segregation (frozen/chilled/ambient in separate bags), attaches order slip/OTP details, and hands off to the rider dispatch queue.

## 7.1.8 Real-Time Inventory Requirements

Given the extreme speed requirement, dark store inventory systems typically use in-memory data stores (Redis) for available-to-sell queries, with asynchronous durable persistence — a stricter latency requirement than standard e-commerce inventory (Chapter 4.2.11).

## 7.1.9 Customer Tracking

Live map view showing rider location, order status timeline (Order placed → Picking → Packed → Out for delivery → Delivered), and accurate ETA countdown — core to the quick commerce trust/engagement experience.

## 7.1.10 Cancellation & Replacement

```mermaid
flowchart TD
    A[Customer or System-Initiated Cancellation] --> B{Stage?}
    B -->|Before picking starts| C[Instant Cancellation + Refund]
    B -->|During picking/packing| D[Cancellation with Partial Refund\nof Committed Cost]
    B -->|After dispatch| E[Redirect Rider or\nComplete Delivery + Return Process]
```

Replacement flow: if an item is unavailable during picking (Chapter 7.1.6), the system offers real-time substitution (per customer's pre-set preference, Chapter 5.2) or refunds that specific line item automatically.

## 7.1.11 Database Design — Dark Store Operations

```sql
CREATE TABLE dark_stores (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255),
    latitude DECIMAL(9,6),
    longitude DECIMAL(9,6),
    delivery_radius_km DECIMAL(4,2),
    status VARCHAR(20) DEFAULT 'active'
);

CREATE TABLE picking_tasks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders(id),
    dark_store_id UUID REFERENCES dark_stores(id),
    picker_id UUID,
    status VARCHAR(20) DEFAULT 'assigned', -- assigned, picking, picked, packed
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ
);

CREATE TABLE rider_assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders(id),
    rider_id UUID,
    assigned_at TIMESTAMPTZ DEFAULT now(),
    delivered_at TIMESTAMPTZ
);
```

## 7.1.12 Security Considerations

Rider and customer real-time location data requires careful privacy handling; delivery OTP/photo-proof mechanisms prevent delivery fraud disputes.

## 7.1.13 Scalability & Performance

Sub-second inventory checks and order routing decisions are essential given the compressed overall delivery SLA (10-30 minutes end-to-end) — any latency in the software pipeline directly eats into the physical fulfillment time budget.

## 7.1.14 KPIs & Analytics

Order-to-delivery time (P50/P90/P99), picking time per order, rider utilization rate, order density per dark store per hour, cancellation rate by stage.

## 7.1.15 Testing Scenarios & Edge Cases

Simultaneous orders depleting the last unit of a fast-moving SKU at one dark store (must resolve without overselling); geofence boundary edge cases (customer exactly at the radius limit); rider going offline mid-delivery (reassignment logic).

## 7.1.16 Common Production Issues

> ⚠️ **Warning** — "Phantom stock" — system shows an item as available but the physical unit is missing/damaged/misplaced on the shelf, discovered only during picking. High-frequency cycle counts (Chapter 4.2) and picker-reported discrepancy flagging are essential mitigations.

## 7.1.17 Best Practices

- Optimize physical aisle layout alongside software — this is a rare vertical where warehouse/store design directly determines software SLA achievability.
- Build automatic, real-time substitution/cancellation for picking-time stockouts rather than manual intervention.
- Monitor order density per dark store continuously to trigger network expansion (new dark store) decisions.

## 7.1.18 Chapter Summary

- Dark store operations require geofenced order routing, per-store real-time inventory, and aggressively optimized picking/packing workflows.
- Network densification (more, smaller dark stores), not single-store scaling, is the primary growth lever.
- Picking time and phantom stock are the two most operationally critical metrics/risks in this vertical.

## 7.1.19 Interview Questions

1. Why does quick commerce require in-memory (not just database-backed) inventory checks, and what's the tradeoff?
2. Design the fallback logic when a customer's nearest dark store is out of stock on a requested item.
3. What is "phantom stock" and what operational and technical safeguards reduce it?

## 7.1.20 Hands-On Exercise

> 🧪 **Try It Yourself** — Given average picking time, packing time, and delivery time targets (e.g., 3 min + 2 min + 15 min = 20 min total SLA), design a monitoring dashboard specification (metrics + alert thresholds) that would flag an at-risk order before it breaches SLA.

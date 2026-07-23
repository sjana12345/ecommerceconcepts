# Chapter 20.15 — Case Study: Omnichannel Retail Chain (Full Unified Commerce)

## 20.15.1 Business Requirements

**"MetroMart"** is a 40-store regional retail chain (general merchandise) unifying its physical stores, website, and app into true unified commerce (Chapter 1.2.5) — real-time inventory, click & collect, ship-from-store, and a single customer identity across all touchpoints. This case study is the most comprehensive synthesis in the book, drawing on nearly every architectural pattern covered.

## 20.15.2 Functional Modules

Full Part IV module set (catalog, inventory, pricing, cart/checkout, payment, customer/admin, loyalty), omnichannel architecture (Part VI), POS integration (Part XII), and enterprise ERP/CRM integration (Parts XV-XVI).

## 20.15.3 Architecture Diagram

```mermaid
flowchart TB
    subgraph Channels
        WEB[Website]
        APP[Mobile App]
        POS[POS - 40 Stores]
    end
    subgraph Core["Unified Commerce Core"]
        CAT[Catalog & Pricing]
        INV[Real-time Inventory\n- 40 stores + 2 warehouses]
        CUST[Unified Customer Identity]
        ORD[Order Management]
        LOY[Loyalty Engine]
    end
    subgraph EventBus["Event-Driven Backbone"]
        KAFKA[(Kafka Message Broker)]
    end
    subgraph Enterprise
        ERP[ERP - Finance/Inventory Source]
        CRM[CRM - Marketing/Support]
        SEARCH[Elasticsearch - Catalog Search]
    end
    Channels --> Core
    Core --> KAFKA
    KAFKA --> ERP
    KAFKA --> CRM
    KAFKA --> SEARCH
    Core --> Fulfillment
    subgraph Fulfillment
        SFS[Ship-from-Store]
        BOPIS[Click & Collect]
        WHFUL[Warehouse Fulfillment]
    end
```

## 20.15.4 Database Design (Synthesis)

```sql
-- Combines fulfillment_nodes (Chapter 6.3.6), inventory_levels (Chapter 4.2.6),
-- and loyalty_accounts (Chapter 4.7.2) into one unified schema

CREATE TABLE fulfillment_nodes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255),
    type VARCHAR(20), -- warehouse, store
    supports_ship_from_store BOOLEAN DEFAULT false,
    supports_click_collect BOOLEAN DEFAULT false,
    reserve_percentage DECIMAL(5,2) DEFAULT 15.00
);

CREATE TABLE unified_customer_identity (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE,
    loyalty_points INT DEFAULT 0,
    preferred_store_id UUID REFERENCES fulfillment_nodes(id)
);

CREATE TABLE order_fulfillment_assignments (
    order_id UUID REFERENCES orders(id),
    node_id UUID REFERENCES fulfillment_nodes(id),
    fulfillment_type VARCHAR(20) -- ship_from_warehouse, ship_from_store, click_collect
);
```

## 20.15.5 API Flow — Real-Time Inventory Event Propagation

```mermaid
sequenceDiagram
    participant POS as Store #12 POS
    participant KAFKA as Kafka
    participant INV as Inventory Service
    participant WEB as Website
    participant APP as App

    POS->>KAFKA: inventory.decremented (Store 12, SKU-4471, qty -1)
    KAFKA->>INV: Update central inventory view
    INV->>KAFKA: inventory.updated (broadcast)
    KAFKA->>WEB: Reflect updated availability
    KAFKA->>APP: Reflect updated availability
    Note over WEB,APP: Sub-second propagation target
```

## 20.15.6 Customer / Admin / Seller Journey

**Customer:** Checks online availability at their preferred store → orders for click & collect or home delivery (potentially ship-from-store) → earns/redeems loyalty points identically online and in-store → can return an online purchase at any store (BORIS, Chapter 12.1.9).
**Store Associate:** Uses POS with full customer purchase history visibility (online + in-store); can process endless-aisle orders for out-of-stock items (Chapter 6.3.5).
**HQ Merchandising/Ops:** Monitors unified inventory dashboard across all 40 stores + 2 warehouses; sets per-store ship-from-store reserve thresholds.

## 20.15.7 Warehouse / Inventory / Payment / Shipping / Return Flow

ERP is the authoritative inventory source (Chapter 15.1.4's enterprise pattern) with the commerce platform as a real-time consumer; payment unified across Shopify Payments (online) and integrated POS payment terminals (in-store) with shared transaction reporting; shipping via ship-from-store (nearest node with reserve-threshold-respecting stock) or warehouse; returns accepted at any channel regardless of purchase channel.

## 20.15.8 Technology Stack

Shopify Plus (or a composable stack for this scale — evaluated per Chapter 10.1's comparison framework) as the commerce core, Kafka as the event backbone, integrated POS hardware across 40 stores, SAP or NetSuite ERP as inventory/finance source of truth, Elasticsearch for unified catalog search, a CRM (Salesforce or HubSpot) for unified customer marketing/support.

## 20.15.9 Scalability Strategy

Roll out unified inventory region-by-region (not all 40 stores simultaneously) to de-risk the ERP/POS integration; expand ship-from-store and click & collect capability progressively as real-time sync reliability is proven at each rollout phase; use Kafka's partition scaling to handle event volume growth as store count and transaction volume increase.

## 20.15.10 Security

Full Chapter 18 security program applied: role-scoped POS/admin access (Chapter 4.6), PCI compliance across both online and in-store payment paths (Chapter 13.1.6), fraud detection tuned across channels, and a complete PII data map spanning commerce platform, POS, ERP, and CRM for privacy compliance (Chapter 18.1.3).

## 20.15.11 Monitoring

Cross-channel customer overlap rate and omnichannel LTV premium (Chapter 6.1.9's key business-case metric), inventory sync latency (P50/P99) across the Kafka pipeline, ship-from-store reserve-threshold breach alerts, BOPIS/click & collect fulfillment SLA compliance.

## 20.15.12 Estimated Cost Profile

This is the highest-cost architecture in the book's case studies: enterprise commerce platform licensing, ERP/CRM licensing and integration/consulting cost, Kafka infrastructure operation, POS hardware/software across 40 locations, and a dedicated engineering team for ongoing integration maintenance — typically justified only at this scale (regional chain or larger) where the omnichannel LTV premium (Chapter 6.1.9) clearly outweighs the investment.

## 20.15.13 Risks

Split-brain inventory during POS connectivity outages (Chapter 6.1.11, Chapter 12.1.10); ERP-as-source-of-truth sync latency creating temporary inventory inconsistency during high-traffic events; the sheer integration surface area (commerce + ERP + CRM + POS + Kafka) creating more failure points than a simpler single-platform architecture — a direct instantiation of the monolith-vs-microservices tradeoff from Chapter 17.1.1.

## 20.15.14 Best Practices Applied

Phased, region-by-region rollout to de-risk full unified commerce migration; event-driven architecture (Kafka) as the reliable backbone for cross-system consistency (Chapter 17.1.6); explicit reserve-threshold management for ship-from-store to protect walk-in inventory (Chapter 6.3.4); comprehensive PII data mapping for privacy compliance across the full multi-system estate.

## 20.15.15 Chapter Summary

This capstone case study synthesizes nearly the entire handbook — Part IV's business modules, Part VI's omnichannel architecture, Part XII's POS integration, Parts XV-XVI's ERP/CRM integration, and Part XVII's event-driven architecture patterns — into the most complete unified commerce architecture presented in this book.

## 20.15.16 Interview Questions

1. Why would a 40-store regional chain choose to make the ERP (not the commerce platform) the authoritative inventory source, and what does that imply for system design?
2. Design a phased rollout plan for migrating MetroMart from siloed per-channel inventory to full real-time unified commerce, identifying what must be proven at each phase before expanding.
3. What's the fundamental tension this architecture navigates between integration completeness (more systems talking to each other) and failure-point proliferation (more things that can break)?

## 20.15.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design the event schema and full consumer list for an `inventory.updated` event in this architecture (Website, App, POS, ERP sync service, CRM), and specify what each consumer does differently with the same event — synthesizing patterns from Chapters 6.1, 15.1, and 17.1.

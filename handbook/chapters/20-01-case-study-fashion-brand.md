# Chapter 20.1 — Case Study: Fashion Brand (Omnichannel D2C Scale-Up)

## 20.1.1 Business Requirements

**"Modish"** is a D2C fashion brand scaling from a single Shopify store ($2M ARR) to a multi-channel omnichannel retailer ($20M ARR target) across web, app, 5 flagship stores, and 2 marketplaces (Amazon, a regional marketplace), while launching a wholesale (B2B) channel for boutique retailers.

**Requirements:** Real-time unified inventory across all channels; ship-from-store and click & collect (Chapter 6.3); size/color variant catalog (Chapter 5.1); high-volume returns/exchange handling; wholesale B2B portal (Chapter 5.12); sub-40% return rate target via improved fit guidance.

## 20.1.2 Functional Modules

Catalog (variants), Inventory (multi-location), Cart/Checkout (B2C + B2B), Order Management, Returns/Exchange, Loyalty, POS, Wholesale Portal, CMS (lookbooks), Reviews (fit-tagged), CRM/Marketing integration.

## 20.1.3 Architecture Diagram

```mermaid
flowchart TB
    subgraph Channels
        WEB[Shopify Hydrogen Web]
        APP[Mobile App]
        POS[Shopify POS - 5 Stores]
        AMZ[Amazon]
        MKT[Regional Marketplace]
        B2B[Wholesale Portal - Shopify B2B]
    end
    subgraph Core["Shopify Plus Core"]
        CAT[Catalog + Variants]
        INV[Unified Inventory]
        ORD[Order Management]
        DISC[Discount Functions]
    end
    subgraph Integration
        MW[Channel Middleware]
        FIT[AI Fit/Size Recommendation Service]
    end
    subgraph Enterprise
        ERP[NetSuite - Finance/Inventory Sync]
        CRM[Klaviyo - Marketing/CRM]
    end
    Channels --> Core
    Core --> MW
    MW --> AMZ
    MW --> MKT
    Core --> FIT
    Core --> ERP
    Core --> CRM
```

## 20.1.4 Database Design (Key Extensions Beyond Chapter 4.1's Base Model)

```sql
CREATE TABLE size_recommendations (
    customer_id UUID REFERENCES customers(id),
    product_id UUID REFERENCES products(id),
    recommended_variant_id UUID REFERENCES variants(id),
    confidence_score DECIMAL(3,2),
    generated_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE store_inventory_reserves (
    location_id UUID REFERENCES locations(id),
    variant_id UUID REFERENCES variants(id),
    reserve_percentage DECIMAL(5,2) DEFAULT 15.00 -- ship-from-store safety buffer
);
```

## 20.1.5 API Flow — Ship-from-Store Order Assignment

```mermaid
sequenceDiagram
    participant C as Customer
    participant ORD as Order Service
    participant ROUTE as Routing Engine
    participant STORE as Nearest Store

    C->>ORD: Places order
    ORD->>ROUTE: Find fulfillment node (Chapter 6.3.2)
    ROUTE->>STORE: Check inventory above reserve threshold
    STORE-->>ROUTE: Available (above 15% reserve)
    ROUTE->>STORE: Assign for ship-from-store fulfillment
    STORE-->>C: Notification - order being prepared at [Store Name]
```

## 20.1.6 Customer / Admin / Seller Journey

**Customer:** Browses with AI-powered fit recommendations → adds to cart → checkout with BOPIS or delivery option → post-purchase size-exchange self-service (Chapter 5.1.9).
**Admin (HQ):** Monitors unified inventory dashboard across warehouse + 5 stores; manages markdown cadence (Chapter 5.1.18); oversees wholesale account approvals.
**Store Staff:** Uses Shopify POS for in-store sales, ship-from-store fulfillment, and BORIS returns (Chapter 12.1.9).

## 20.1.7 Warehouse / Inventory / Payment / Shipping / Return Flow

Warehouse holds primary bulk stock; stores hold local stock with a 15% ship-from-store reserve (Chapter 6.3.4); payment via Shopify Payments + Razorpay for the regional market; shipping via a multi-carrier aggregator (Chapter 14.1.2); returns processed at a dedicated return center with FEFO-style triage (sellable vs. damaged) before restock decision (Chapter 4.5.3).

## 20.1.8 Technology Stack

Shopify Plus (core commerce), Hydrogen + Oxygen (headless web), Shopify POS (retail), NetSuite (ERP), Klaviyo (marketing/CRM), a third-party fit-recommendation app, Shiprocket-equivalent aggregator for regional shipping.

## 20.1.9 Scalability Strategy

Progressive rollout: single-region unified inventory first, then multi-region Markets (Chapter 9.2.1) as international demand validates; Launchpad (Chapter 9.8.4) for seasonal drop events with pre-event load testing (Chapter 19.1.7).

## 20.1.10 Security

Role-scoped POS staff access (Chapter 4.6), PCI compliance via Shopify Payments (Chapter 13.1.6), B2B account access scoped per wholesale company (Chapter 5.12.12).

## 20.1.11 Monitoring

Real-time inventory sync latency dashboards (Chapter 6.1.9), return-rate-by-size alerting (early sizing-issue detection, Chapter 5.1.13), checkout conversion funnel monitoring during Launchpad events.

## 20.1.12 Estimated Cost Profile

Shopify Plus platform fee (enterprise-tier subscription) + transaction fees on non-Shopify-Payments volume + NetSuite licensing + third-party app costs (fit recommendation, marketing automation) + logistics/aggregator fees — total technology spend typically 3-6% of GMV at this scale, excluding marketing spend.

## 20.1.13 Risks

Ship-from-store depleting walk-in inventory without adequate reserve buffers (Chapter 6.3.4's warning); marketplace category-mapping drift causing listing rejections (Chapter 6.2.11); wholesale credit risk without proper AR management (Chapter 5.12.11).

## 20.1.14 Best Practices Applied

Size-curve-aware inventory planning (Chapter 5.1.7), exchange-first return resolution to preserve revenue (Chapter 5.1.9), automated cross-channel 86'ing-equivalent stock sync to prevent marketplace overselling (Chapter 6.1.4).

## 20.1.15 Chapter Summary

This case study demonstrates the full omnichannel fashion architecture combining Shopify Plus's native B2B, POS, and Markets capabilities with third-party fit-recommendation and ERP integration — directly applying patterns from Chapters 4-6, 9, and 12-15.

## 20.1.16 Interview Questions

1. How would you size the ship-from-store safety reserve percentage for a specific store, and what data would inform that decision?
2. Walk through what happens end-to-end when a size-exchange request is submitted for an order fulfilled from a store (not the warehouse).

## 20.1.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design the rollout plan (phases, in order) for taking Modish from single-store to the full omnichannel architecture described here, identifying which capability must be built before which (e.g., unified inventory before ship-from-store).

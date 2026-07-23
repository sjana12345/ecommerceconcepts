# Chapter 20.2 — Case Study: Restaurant Chain / Cloud Kitchen (Multi-Brand Aggregation)

## 20.2.1 Business Requirements

**"FlavorWorks"** operates 8 cloud kitchens, each running 3 virtual brands (24 total menu presences) across its own app and 3 aggregators (Swiggy, Zomato, Uber Eats). Requirements: unified order aggregation into one Kitchen Display System (KDS) per location, ingredient-level (BOM) inventory shared across all 3 virtual brands per kitchen, and automatic cross-platform 86'ing.

## 20.2.2 Functional Modules

Menu/Catalog with modifiers (Chapter 5.3.16), Recipe/BOM inventory engine, Multi-platform order aggregation middleware, KDS integration, Delivery dispatch (own fleet + aggregator riders).

## 20.2.3 Architecture Diagram

```mermaid
flowchart TB
    subgraph Channels
        OWN[FlavorWorks App]
        SW[Swiggy]
        ZM[Zomato]
        UE[Uber Eats]
    end
    subgraph Middleware
        AGGR[Order Aggregation Layer]
        NORM[Order Normalization Service]
    end
    subgraph Kitchen["Per-Kitchen Systems (x8 locations)"]
        KDS[Kitchen Display System]
        BOM[BOM/Recipe Engine]
        INV[Shared Ingredient Inventory\n- across 3 virtual brands]
    end
    Channels --> AGGR --> NORM --> KDS
    KDS --> BOM --> INV
    INV -.86 dish across all channels.-> Channels
```

## 20.2.4 Database Design

```sql
CREATE TABLE virtual_brands (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    kitchen_location_id UUID REFERENCES dark_stores(id), -- reusing Chapter 7.1 model
    brand_name VARCHAR(100)
);

CREATE TABLE menu_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    virtual_brand_id UUID REFERENCES virtual_brands(id),
    name VARCHAR(255),
    price DECIMAL(10,2)
);

CREATE TABLE recipe_ingredients (
    menu_item_id UUID REFERENCES menu_items(id),
    ingredient_id UUID REFERENCES ingredients(id),
    quantity_grams DECIMAL(8,2)
);

CREATE TABLE ingredients (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    kitchen_location_id UUID REFERENCES dark_stores(id),
    name VARCHAR(100),
    stock_grams DECIMAL(10,2),
    reorder_threshold_grams DECIMAL(10,2)
);
```

> 💡 **Tip** — Ingredients are scoped per kitchen location, not per virtual brand — since all 3 virtual brands at a kitchen draw from the same physical ingredient stock (Chapter 5.3.7's BOM pattern applied across shared-capacity virtual brands).

## 20.2.5 API Flow — Cross-Platform 86'ing

```mermaid
sequenceDiagram
    participant INV as Ingredient Inventory
    participant BOM as BOM Engine
    participant MW as Aggregation Middleware
    participant SW as Swiggy API
    participant ZM as Zomato API
    participant UE as Uber Eats API

    INV->>INV: Ingredient X drops below threshold
    INV->>BOM: Trigger recheck of all dishes using Ingredient X
    BOM->>MW: Mark N dishes as unavailable (86'd)
    MW->>SW: Update availability
    MW->>ZM: Update availability
    MW->>UE: Update availability
```

## 20.2.6 Customer / Admin / Seller Journey

**Customer:** Orders via any of 4 channels; experience is channel-native (Swiggy UI, Zomato UI, own app) but backed by the same kitchen operations.
**Kitchen Staff (Admin):** Sees one unified KDS queue regardless of order source, with virtual-brand tagging for routing to the right prep station.
**Ops Manager:** Monitors per-kitchen ingredient stock and cross-platform order volume/mix from a central dashboard.

## 20.2.7 Warehouse / Inventory / Payment / Shipping / Return Flow

Ingredient procurement is centralized (bulk buying) with per-kitchen daily allocation; payment is aggregator-collected for aggregator orders (FlavorWorks receives net-of-commission settlement, Chapter 8.2) and own-gateway for the direct app; delivery is aggregator-fleet for aggregator orders and own-fleet for direct app orders; "returns" manifest as refund/re-delivery for quality complaints (Chapter 5.3.9).

## 20.2.8 Technology Stack

Custom-built order aggregation middleware (Node.js), Petpooja-style KDS/POS at each kitchen, aggregator Partner APIs (Swiggy/Zomato/Uber Eats), a lightweight custom app for the direct channel, and a central ops dashboard.

## 20.2.9 Scalability Strategy

Add new kitchen locations using the same virtual-brand-per-kitchen template; expand virtual brand count per kitchen as demand data supports additional menu concepts sharing the same ingredient base (maximizing kitchen capacity utilization).

## 20.2.10 Security

Aggregator API credential management per kitchen location; POS/KDS staff PIN access control (Chapter 4.6).

## 20.2.11 Monitoring

Per-channel order volume and margin dashboards (aggregator commission eats 18-30% — Chapter 5.3.10), average preparation time per kitchen, cross-platform 86'ing propagation latency (must be near-instant to avoid order cancellations).

## 20.2.12 Estimated Cost Profile

Aggregator commissions (largest single cost line at scale), KDS/POS licensing per location, middleware development/maintenance, delivery fleet cost for direct-channel orders.

## 20.2.13 Risks

86'ing propagation delay causing order cancellations and aggregator platform penalties (Chapter 5.3.7's core operational risk); aggregator policy changes (commission increases, ranking algorithm shifts) affecting channel economics unpredictably; ingredient supply chain disruption affecting multiple virtual brands simultaneously (shared ingredient risk).

## 20.2.14 Best Practices Applied

Shared-ingredient BOM modeling to maximize kitchen utilization across virtual brands (Chapter 5.3.7); automated, near-instant cross-platform 86'ing (Chapter 5.3.7's business insight); unified KDS view regardless of order source to minimize kitchen staff cognitive overhead.

## 20.2.15 Chapter Summary

This case study demonstrates multi-brand cloud kitchen architecture built around shared-capacity ingredient inventory and real-time cross-platform order/availability aggregation, directly applying Chapter 5.3's food-service patterns at multi-location, multi-brand scale.

## 20.2.16 Interview Questions

1. Why must ingredient inventory be scoped per kitchen location rather than per virtual brand in a shared-capacity cloud kitchen?
2. What's the business risk of slow cross-platform 86'ing propagation, beyond the immediate customer experience issue?

## 20.2.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design the virtual brand allocation logic for a new 9th kitchen location: given historical demand data from the existing 8 kitchens, how would you decide which 3 virtual brands to launch there and validate the shared-ingredient assumption holds?

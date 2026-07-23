# Chapter 20.11 — Case Study: Automobile Parts Retailer

## 20.11.1 Business Requirements

**"AutoPartsPro"** sells aftermarket auto parts to both retail (DIY) and B2B (garage/fleet) customers, requiring vehicle fitment filtering, core exchange management, and drop-ship coverage for long-tail SKUs.

## 20.11.2 Functional Modules

Vehicle selector/VIN decode, fitment filtering engine, core exchange tracking, B2B pricing tiers, drop-ship integration (Chapter 5.10).

## 20.11.3 Architecture Diagram

```mermaid
flowchart TB
    WEB[Storefront] --> VIN[VIN Decoder / Vehicle Selector]
    VIN --> FIT[Fitment Filter Engine]
    FIT --> CAT[Catalog - Fitment-Tagged]
    CAT --> ORD[Order Service]
    ORD --> CORE[Core Exchange Tracking]
    ORD --> STOCK{In Stock?}
    STOCK -->|Yes| WH[Warehouse]
    STOCK -->|No, long-tail| DROPSHIP[Drop-ship Vendor Network]
    ORD --> B2B[B2B Garage/Fleet Pricing]
```

## 20.11.4 Database Design

```sql
CREATE TABLE vehicles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    year INT, make VARCHAR(50), model VARCHAR(50), trim VARCHAR(50)
);

CREATE TABLE part_fitments (
    variant_id UUID REFERENCES variants(id),
    vehicle_id UUID REFERENCES vehicles(id),
    PRIMARY KEY (variant_id, vehicle_id)
);

CREATE TABLE core_charges (
    order_line_item_id UUID REFERENCES order_line_items(id),
    core_deposit_amount DECIMAL(10,2),
    core_returned BOOLEAN DEFAULT false,
    core_credit_issued BOOLEAN DEFAULT false
);
```

> 💡 **Tip** — `part_fitments` is a many-to-many join table (Chapter 5.10.20's exercise) — indexed on `vehicle_id` to support fast "all parts compatible with vehicle X" queries, and on `variant_id` to support "all vehicles compatible with this part" for PDP display.

## 20.11.5 API Flow — Fitment-Gated Add-to-Cart

```mermaid
sequenceDiagram
    participant C as Customer
    participant SEL as Vehicle Selector
    participant FIT as Fitment Engine
    participant CART as Cart

    C->>SEL: Enters 2019 Honda Civic EX
    SEL->>FIT: Resolve vehicle_id
    C->>CART: Attempts to add Part X
    CART->>FIT: Verify Part X fits vehicle_id
    alt Fitment confirmed
        FIT-->>CART: OK
        CART-->>C: Added to cart
    else No fitment match
        FIT-->>CART: Incompatible
        CART-->>C: Blocked - "This part doesn't fit your vehicle"
    end
```

## 20.11.6 Customer / Admin / Seller Journey

**Retail Customer:** Enters vehicle info → browses fitment-filtered catalog only → orders core-exchange part with deposit → returns old core for credit.
**Garage/Fleet B2B Customer:** Logs into account with negotiated pricing → bulk orders across multiple vehicle fitments → Net-terms invoicing.
**Admin:** Manages fitment data accuracy (licensed from ACES/PIES data provider), monitors drop-ship vendor SLA, processes core exchange credits.

## 20.11.7 Warehouse / Inventory / Payment / Shipping / Return Flow

High-velocity parts stocked in warehouse; long-tail parts drop-shipped per order (Chapter 2.4.2); core charge held as deposit until old part returned, then credited (Chapter 5.10.8); oversized parts (bumpers, wheels) ship via freight, small parts via standard parcel; fitment-mismatch returns tracked as a distinct return reason to improve fitment data accuracy over time.

## 20.11.8 Technology Stack

BigCommerce or Shopify Plus with a dedicated fitment-search app, ACES/PIES-compliant fitment data provider integration, VIN decoder API, drop-ship vendor network integration.

## 20.11.9 Scalability Strategy

Expand fitment data coverage (more vehicles supported); grow B2B garage/fleet accounts with dedicated pricing tiers (Chapter 5.10.10); expand drop-ship vendor network for broader long-tail coverage.

## 20.11.10 Security

B2B account access controls (Chapter 4.6); standard e-commerce payment security.

## 20.11.11 Monitoring

Fitment filter usage rate, fitment-mismatch return rate (a direct data-quality signal), core exchange completion rate, B2C vs. B2B revenue mix.

## 20.11.12 Estimated Cost Profile

Fitment data licensing (ACES/PIES provider), drop-ship vendor margin sharing, freight cost for oversized parts, standard platform/app costs.

## 20.11.13 Risks

Fitment data errors causing incorrect-part shipments (a return-rate and trust risk — Chapter 5.10.18); core exchange non-return leaving the deposit uncollectible against replacement part cost; drop-ship vendor stock data staleness causing order cancellations (Chapter 2.4.2's core dropshipping risk).

## 20.11.14 Best Practices Applied

Fitment validation enforced at add-to-cart, not left to a return-based correction process (Chapter 5.10.19); core charge/deposit modeled explicitly rather than as an ad hoc pricing adjustment; drop-ship vendor stock sync frequency tuned to minimize stale-stock cancellations.

## 20.11.15 Chapter Summary

This case study applies Chapter 5.10's fitment-filtering, core-exchange, and drop-ship patterns into a complete B2C/B2B hybrid auto parts architecture.

## 20.11.16 Interview Questions

1. Why must fitment validation occur at add-to-cart rather than being caught only via post-purchase returns?
2. Design the core exchange deposit/credit lifecycle, including what happens if the customer never returns the old part.

## 20.11.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Write the query (SQL or pseudocode) to find all parts compatible with a given vehicle (year/make/model/trim) using the `part_fitments` join table design above, optimized for fast response at catalog scale.

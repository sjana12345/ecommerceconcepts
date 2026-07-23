# Chapter 20.3 — Case Study: Grocery / Quick Commerce (Hybrid Model)

## 20.3.1 Business Requirements

**"FreshNow"** operates both a standard next-day grocery delivery service (delivery-slot based) and a 15-minute quick commerce service in the same metro area, sharing a common backend but with separate fulfillment networks — a regional warehouse for standard delivery and 12 dark stores for quick commerce.

## 20.3.2 Functional Modules

Catalog (shared across both services, with quick-commerce subset flagged), FEFO batch/expiry inventory (Chapter 5.2.7), delivery slot scheduling (standard) and real-time geofenced routing (quick commerce, Chapter 7.1), substitution engine, subscription/reorder.

## 20.3.3 Architecture Diagram

```mermaid
flowchart TB
    subgraph Frontend
        APP[FreshNow App]
    end
    subgraph Core
        CAT[Shared Catalog]
        ORD[Order Service]
    end
    subgraph StandardFlow["Standard Delivery"]
        WH[Regional Warehouse]
        SLOT[Delivery Slot Scheduler]
    end
    subgraph QuickFlow["Quick Commerce"]
        DS[12 Dark Stores]
        ROUTE[Geofence Routing Engine]
        RIDER[Rider Dispatch]
    end
    APP --> CAT --> ORD
    ORD -->|Standard order| SLOT --> WH
    ORD -->|Quick order| ROUTE --> DS --> RIDER
```

## 20.3.4 Database Design

```sql
CREATE TABLE product_channel_availability (
    product_id UUID REFERENCES products(id),
    channel VARCHAR(20), -- 'standard', 'quick_commerce'
    is_available BOOLEAN DEFAULT true
);

-- Reuses inventory_levels (Chapter 4.2.6) with location_id distinguishing
-- warehouse (standard) vs. dark_store (quick) locations, and
-- dark_stores/picking_tasks/rider_assignments from Chapter 7.1.11
```

## 20.3.5 API Flow — Order Type Determination

```mermaid
sequenceDiagram
    participant C as Customer
    participant APP as App
    participant ORD as Order Router
    participant DS as Dark Store Check
    participant WH as Warehouse

    C->>APP: Selects delivery speed preference
    APP->>ORD: Submit order
    alt Quick commerce selected + within dark store radius
        ORD->>DS: Check dark store stock (Chapter 7.1.4)
        DS-->>ORD: Available
        ORD->>DS: Route for 15-min fulfillment
    else Standard delivery
        ORD->>WH: Check warehouse stock
        WH-->>ORD: Available, slot options returned
        ORD->>C: Select delivery slot (Chapter 5.2.6)
    end
```

## 20.3.6 Customer / Admin / Seller Journey

**Customer:** Chooses "15-min delivery" (if in a dark-store radius, smaller curated catalog) or "next-day scheduled" (full catalog, delivery slot picker) within the same app.
**Dark Store Ops:** Manages hourly micro-forecasting and picker productivity (Chapter 7.1.6).
**Warehouse Ops:** Manages weekly/monthly demand planning and FEFO batch allocation (Chapter 5.2.7) at larger scale than dark stores.

## 20.3.7 Warehouse / Inventory / Payment / Shipping / Return Flow

Warehouse holds full catalog with FEFO allocation; dark stores hold curated 3,000-SKU high-velocity subset; substitution preferences apply to both flows but are more time-critical in quick commerce (Chapter 5.2.6); payment via UPI-heavy mix (India); returns/refunds are near-instant for quick commerce complaints, standard refund cycle for scheduled delivery issues.

## 20.3.8 Technology Stack

Custom-built order routing engine (given the hybrid dual-fulfillment-network requirement no off-shelf platform fully supports), Redis for real-time dark-store inventory (Chapter 7.1.8), PostgreSQL for warehouse/catalog data, a mapping/routing provider for geofencing and rider dispatch.

## 20.3.9 Scalability Strategy

Expand dark store density in high-quick-commerce-demand zones (Chapter 5.4.11); expand warehouse regional coverage more slowly, tied to broader catalog demand; use quick-commerce order data to inform which SKUs should graduate into the standard catalog's promoted/bestseller placement.

## 20.3.10 Security

Real-time rider/customer location data privacy (Chapter 7.1.12); payment fraud monitoring given high UPI transaction velocity.

## 20.3.11 Monitoring

Dual dashboards: dark-store order-to-delivery time (P50/P90/P99, Chapter 7.1.14) and warehouse delivery-slot fill rate/on-time rate; shared catalog/inventory-accuracy monitoring across both flows.

## 20.3.12 Estimated Cost Profile

Dark store network (rent, staffing, rider fleet) is the dominant quick-commerce cost center; warehouse + standard courier network is the dominant standard-delivery cost center; shared technology/catalog platform cost is amortized across both.

## 20.3.13 Risks

Cross-flow inventory confusion if a SKU is miscategorized as available in both flows from a single stock pool (must maintain clear per-location inventory separation, Chapter 5.4.7); quick commerce unit economics dragging down overall business profitability if order density is insufficient (Chapter 5.4.19).

## 20.3.14 Best Practices Applied

Clear architectural separation between per-dark-store real-time inventory (quick commerce) and pooled regional warehouse inventory (standard), sharing only the catalog layer — avoiding the anti-pattern of a single inventory model trying to serve both fundamentally different fulfillment speed requirements.

## 20.3.15 Chapter Summary

This case study demonstrates a hybrid grocery + quick commerce architecture sharing a catalog but maintaining fully separate inventory and fulfillment logic per delivery speed tier, applying Chapters 5.2, 5.4, and 7.1 together.

## 20.3.16 Interview Questions

1. Why should quick commerce and standard delivery maintain separate inventory pools even when selling overlapping SKUs from the same company?
2. How would you decide which SKUs from the full catalog should be included in the curated quick-commerce dark-store assortment?

## 20.3.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design the decision logic (pseudocode) for the app's "delivery speed" selector: given a customer's address, determine whether quick commerce is offered, and if both options are available, what catalog subset differences the customer sees.

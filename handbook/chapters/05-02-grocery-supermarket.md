# Chapter 5.2 — Grocery & Supermarket

## 5.2.1 Business Overview

Grocery e-commerce sells perishable and non-perishable consumables (produce, dairy, packaged goods, household items) characterized by high purchase frequency, low margin per unit, and strong sensitivity to freshness and delivery speed.

## 5.2.2 Industry Challenges

- **Perishability** — inventory has a shelf life; unsold stock becomes a write-off, not just a markdown.
- **Thin margins** (typically 2–5% net) making operational efficiency existential, not optional.
- **Weight/quantity-based selling** (per kg, per unit, substitution needed if exact weight unavailable — e.g., "1.2kg tomatoes" vs. ordered "1kg").
- **Cold chain logistics** for refrigerated/frozen items.
- **High order frequency** creates operational load disproportionate to order value.

## 5.2.3 Business Workflow

```mermaid
flowchart TD
    A[Demand Forecasting] --> B[Procurement from Farms/Distributors]
    B --> C[Warehouse/Dark Store Receipt]
    C --> D[Quality Check - freshness/expiry]
    D --> E[Shelf/Bin Stocking]
    E --> F[Customer Order]
    F --> G[Picking - with substitution logic]
    G --> H[Packing - cold chain segregation]
    H --> I[Delivery]
    I --> J[Expiry-based Write-off for Unsold Stock]
```

## 5.2.4 Customer Journey

High-frequency, low-consideration purchasing — repeat/reorder ("buy again") flows dominate over discovery. Substitution preferences (allow/disallow substitutes for out-of-stock items) are a critical checkout-time decision unique to grocery.

## 5.2.5 Merchant Journey

Merchants manage supplier relationships for perishables (often daily/weekly procurement cycles), monitor shrinkage (spoilage, theft), and balance freshness against overstock risk continuously — a fundamentally different cadence than seasonal fashion buying.

## 5.2.6 Order Flow

Weight-based line items need "ordered qty vs. fulfilled qty" reconciliation (e.g., customer orders 1kg of tomatoes, picker fulfills 0.95kg — price adjusts). Substitution workflow: picker flags OOS item, system either auto-substitutes per customer preference or holds for approval.

## 5.2.7 Inventory Flow

```mermaid
flowchart LR
    A[Batch/Lot Received\nwith Expiry Date] --> B[FEFO Allocation\nFirst-Expiry-First-Out]
    B --> C[Sold or Expiring Soon]
    C --> D{Near Expiry?}
    D -->|Yes| E[Discount/Clearance Push]
    D -->|No| F[Normal Sale]
    E --> G[Write-off if Unsold]
```

> 💡 **Tip** — Grocery inventory should use **FEFO (First-Expiry-First-Out)**, not standard FIFO, since financial lot-order doesn't matter but expiry date absolutely does.

## 5.2.8 Pricing, Tax, Discount, Shipping, Returns

| Area | Grocery-Specific Practice |
|---|---|
| Pricing | Per-unit and per-weight pricing side by side; frequent price changes tied to commodity cost |
| Tax | Many jurisdictions zero-rate or reduce tax on essential food items (requires product-category-aware tax engine) |
| Discount | Bulk-buy discounts, subscription/recurring order discounts, near-expiry clearance |
| Shipping | Delivery slots (time-window selection) rather than "as soon as possible" is standard for standard (non-quick-commerce) grocery |
| Returns | Perishables are typically non-returnable; refund/credit for quality issues instead of physical return |

## 5.2.9 Integrations

Cold-chain logistics providers, weighing-scale/POS integration for weight-based items, ERP for perishable inventory (batch/expiry tracking), payment (heavy COD/UPI usage in India).

## 5.2.10 Recommended Platform(s)

Shopify with inventory/expiry apps for small-to-mid grocers; dedicated grocery-tech platforms (e.g., Grofers/Blinkit-style custom stacks) or BigCommerce/Adobe Commerce with batch/expiry extensions for larger chains; ERP-heavy integration (SAP, Oracle) for supermarket chains with complex supply chains.

## 5.2.11 Scaling Strategy

Expand delivery slot density and dark store network (bridging into quick commerce — Chapter 5.4), introduce demand forecasting ML for perishables to reduce write-offs, and negotiate direct-from-farm sourcing to improve margin at scale.

## 5.2.12 Security

PCI compliance for payment; secure handling of delivery-address/location data given high delivery frequency.

## 5.2.13 Analytics & KPIs

- Shrinkage/wastage rate (%)
- Order frequency per customer (basket repeat rate)
- Substitution acceptance rate
- Fill rate (% of ordered items actually delivered as ordered)
- Basket size trends

## 5.2.14 Case Study

See **Chapter 20.3 — Grocery / Quick Commerce Case Study** for a combined architecture spanning standard delivery-slot grocery and quick commerce dark-store fulfillment.

## 5.2.15 Architecture

```mermaid
flowchart TB
    WEB[Storefront/App] --> OMS[Order Management]
    OMS --> SUB{Substitution Engine}
    SUB --> WMS[Warehouse/Dark Store WMS]
    WMS --> COLD[Cold Chain Tracking]
    WMS --> DELIV[Delivery Slot Scheduler]
    OMS --> ERP[ERP - Batch/Expiry Tracking]
```

## 5.2.16 Required Modules

Inventory (batch/expiry, FEFO), Cart/Checkout (weight-based pricing, substitution preferences), Delivery slot scheduling, Subscription (recurring grocery orders), Loyalty (frequency-driven).

## 5.2.17 Sample Store Walkthrough

Homepage with "reorder your usual" section → category browse (produce, dairy, staples) → weight-based product page → cart with delivery slot picker → checkout with substitution preference toggle → order tracking with live picker status.

## 5.2.18 Testing Strategy

Test weight-based price recalculation at fulfillment, substitution logic (auto vs. approval-required), delivery slot capacity limits (overbooking prevention), and expiry-based inventory exclusion from sellable stock.

## 5.2.19 Chapter Summary

- Grocery e-commerce is defined by perishability, thin margins, weight-based selling, and high order frequency.
- FEFO inventory allocation and substitution workflows are grocery-specific necessities absent from most other verticals.
- Delivery slot management (vs. ASAP delivery) is standard for non-quick-commerce grocery.

## 5.2.20 Interview Questions

1. Why is FEFO more appropriate than FIFO for grocery inventory, and how would you implement it in an allocation algorithm?
2. Design a substitution workflow: what happens when a picker finds an item out of stock, considering customer preferences set at checkout?
3. How would you handle price adjustment for weight-based items where fulfilled quantity differs from ordered quantity?

## 5.2.21 Hands-On Exercises

> 🧪 **Try It Yourself** — Design a database schema for batch/lot-tracked inventory with expiry dates, supporting FEFO allocation queries ("give me the batch expiring soonest that still has available quantity").

> 🧪 **Try It Yourself** — Calculate the impact on gross margin of a 3% shrinkage/wastage rate vs. a 1% rate for a grocery business with 5% average margin — show why wastage reduction is often the highest-leverage margin lever in this vertical.

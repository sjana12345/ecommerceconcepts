# Chapter 2.5 — Subscription, Rental, Wholesale & Auction Commerce

## 2.5.1 Subscription Commerce

Customers pay recurring fees for repeated delivery of products or continued access to services.

**Sub-types:**
- **Replenishment** (e.g., razors, supplements) — convenience-driven, predictable consumption.
- **Curation** (e.g., beauty/snack boxes) — discovery-driven, surprise/delight.
- **Access** (e.g., streaming, SaaS) — ongoing service access rather than physical goods.

```mermaid
flowchart LR
    A[Signup + Payment Method] --> B[Recurring Billing Cycle]
    B --> C{Charge Successful?}
    C -->|Yes| D[Fulfill/Renew Access]
    C -->|No - Dunning| E[Retry / Update Payment / Grace Period]
    D --> B
    E -->|Resolved| B
    E -->|Unresolved| F[Involuntary Churn]
```

- **Key metrics:** MRR/ARR, churn rate (voluntary/involuntary), LTV, dunning recovery rate.
- **Architecture implications:** Recurring billing engine, dunning management (failed payment retry logic), subscription pause/skip/swap self-service, proration on plan changes.
- **Suitable businesses:** Chapter 5.13 (Subscription Business Vertical), Chapter 20.13 (case study).

## 2.5.2 Rental Commerce

Customers pay for temporary use of a product rather than ownership.

- **Advantages:** Access to higher-value items customers wouldn't buy outright (formal wear, equipment, furniture); sustainability positioning.
- **Disadvantages:** Complex inventory state (item is "out on rental," needs cleaning/inspection between rentals, has finite reuse cycles), damage/loss liability management.
- **Architecture implications:** Inventory must track availability *by date range*, not just quantity; requires booking/calendar logic, deposit/damage-charge workflows, and reverse logistics for returns.
- **Suitable businesses:** Chapter 5.14 (Rental Business Vertical), Chapter 20.14 (case study) — fashion rental, equipment rental, furniture rental.

```mermaid
gantt
    dateFormat  YYYY-MM-DD
    title Rental Inventory Availability (Single Unit)
    section Item #A123
    Rented to Customer 1      :done, 2026-07-01, 5d
    Cleaning/Inspection       :active, 2026-07-06, 1d
    Available                 :2026-07-07, 3d
    Rented to Customer 2      :2026-07-10, 4d
```

## 2.5.3 Wholesale Commerce

Selling in bulk to other businesses at discounted per-unit prices (a specific instantiation of the B2B model from Chapter 2.1).

- **Architecture implications:** Tiered/volume pricing, MOQs, customer-specific price lists, credit terms, bulk order upload (CSV/EDI).
- **Suitable businesses:** Chapter 5.12 (B2B Wholesale/Manufacturing/Industrial).

## 2.5.4 Auction Commerce

Price is determined dynamically through competitive bidding rather than fixed listing.

**Types:** English auction (ascending bids, most common — eBay-style), Dutch auction (descending price until a bidder accepts), sealed-bid auction (B2B procurement/liquidation).

```mermaid
sequenceDiagram
    participant S as Seller
    participant P as Auction Platform
    participant B1 as Bidder 1
    participant B2 as Bidder 2

    S->>P: List item with reserve price & end time
    B1->>P: Bid $50
    B2->>P: Bid $60
    B1->>P: Bid $65
    Note over P: Auction ends at scheduled time
    P->>B1: Winning bidder notified
    P->>S: Sale confirmed, payment collected
```

- **Architecture implications:** Real-time bid processing with strict concurrency control (no two bids can "win" simultaneously), auto-extend logic (extend auction if bid placed in final seconds to prevent sniping disputes), escrow-style payment holding until auction close.
- **Suitable businesses:** Collectibles, liquidation/wholesale surplus, art (Chapter 5.21 condensed profile touches Art & Collectibles), B2B surplus inventory clearance.

## 2.5.5 Comparison Table

| Model | Pricing Mechanism | Core System Challenge |
|---|---|---|
| Subscription | Fixed recurring | Dunning/involuntary churn, proration |
| Rental | Fixed per rental period | Date-range inventory availability |
| Wholesale | Tiered/negotiated | Customer-specific pricing, credit terms |
| Auction | Dynamic/competitive | Real-time bid concurrency, anti-sniping |

## 2.5.6 Chapter Summary

- Subscription, rental, wholesale, and auction commerce each require commerce primitives beyond the standard "browse → add to cart → pay once" flow.
- Rental's core technical challenge is date-range inventory; subscription's is billing/dunning; auction's is bid concurrency; wholesale's is customer-specific pricing.

## 2.5.7 Interview Questions

1. How would you model rental inventory availability in a database schema to avoid double-booking the same physical item?
2. What is "involuntary churn" and what system capabilities reduce it in a subscription business?
3. Why does an auction platform need "auto-extend" logic, and what business problem does it solve?

## 2.5.8 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a simplified database schema (tables + key columns) for a rental inventory system that supports checking "is item X available from date A to date B" efficiently.

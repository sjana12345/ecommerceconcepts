# Chapter 4.3 — Pricing, Offers & Coupons

## 4.3.1 What Is Pricing Management?

The system and rules governing how much a customer pays for a given item at a given time, for a given customer segment/channel — encompassing list price, dynamic pricing, tiered pricing, and promotional discounts.

## 4.3.2 Business Problem Solved

Pricing directly drives margin and conversion. Manual, inconsistent pricing across channels causes margin leakage, customer distrust (price discrepancies), and inability to run time-boxed promotions reliably.

## 4.3.3 Core Concepts

| Concept | Definition |
|---|---|
| **List price** | The standard, undiscounted price |
| **Compare-at price** | A shown "was" price to illustrate a discount |
| **Tiered pricing** | Price varies by quantity purchased (common in B2B) |
| **Customer-specific pricing** | Negotiated/contract price for a specific buyer |
| **Dynamic pricing** | Price adjusts algorithmically based on demand, competition, or inventory levels |
| **Discount/Offer** | A rule-based price reduction (percentage, fixed amount, BOGO, free shipping) |
| **Coupon code** | A customer-entered code that triggers a discount |
| **Automatic discount** | A discount applied without a code, based on cart contents/customer segment |

## 4.3.4 Workflow

```mermaid
flowchart TD
    A[Merchant defines Price List/Rule] --> B{Discount Type?}
    B -->|Code-based| C[Customer enters code at checkout]
    B -->|Automatic| D[System evaluates eligibility automatically]
    C --> E[Validate code: active, not expired, usage limit, eligibility]
    D --> E
    E --> F{Valid?}
    F -->|Yes| G[Apply discount to cart/order]
    F -->|No| H[Reject with reason]
    G --> I[Recalculate cart total, tax base]
```

## 4.3.5 Database Design

```sql
CREATE TABLE price_lists (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100),
    currency VARCHAR(3),
    customer_group_id UUID REFERENCES customer_groups(id) -- NULL = default/public
);

CREATE TABLE price_list_entries (
    price_list_id UUID REFERENCES price_lists(id),
    variant_id UUID REFERENCES variants(id),
    price DECIMAL(12,2),
    min_quantity INT DEFAULT 1,
    PRIMARY KEY (price_list_id, variant_id, min_quantity)
);

CREATE TABLE discounts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255),
    code VARCHAR(50) UNIQUE,        -- NULL if automatic
    type VARCHAR(30),               -- percentage, fixed_amount, free_shipping, bogo
    value DECIMAL(12,2),
    starts_at TIMESTAMPTZ,
    ends_at TIMESTAMPTZ,
    usage_limit INT,
    usage_count INT DEFAULT 0,
    min_cart_value DECIMAL(12,2),
    applies_to JSONB   -- e.g. {"collections": [...], "products": [...]}
);
```

## 4.3.6 API Example — Shopify Discount Creation

```graphql
mutation discountCodeBasicCreate($basicCodeDiscount: DiscountCodeBasicInput!) {
  discountCodeBasicCreate(basicCodeDiscount: $basicCodeDiscount) {
    codeDiscountNode { id }
    userErrors { field message }
  }
}
```

```json
{
  "basicCodeDiscount": {
    "title": "SUMMER25",
    "code": "SUMMER25",
    "startsAt": "2026-07-01T00:00:00Z",
    "endsAt": "2026-08-31T23:59:59Z",
    "customerGets": {
      "value": { "percentage": 0.25 },
      "items": { "all": true }
    },
    "usageLimit": 5000,
    "appliesOncePerCustomer": true
  }
}
```

## 4.3.7 Sequence Diagram: Coupon Application at Checkout

```mermaid
sequenceDiagram
    participant C as Customer
    participant CO as Checkout
    participant PR as Pricing/Promo Engine
    participant TX as Tax Engine

    C->>CO: Enter coupon "SUMMER25"
    CO->>PR: Validate + calculate discount
    PR->>PR: Check: active dates, usage limit, eligibility, stacking rules
    PR-->>CO: Discount applied: -$12.50
    CO->>TX: Recalculate tax on discounted subtotal
    TX-->>CO: Updated tax amount
    CO-->>C: Updated order total
```

## 4.3.8 Discount Stacking & Priority

> ⚠️ **Warning** — A frequent production bug: multiple automatic discounts stack unintentionally (e.g., a "10% off sitewide" automatic discount plus a "Buy 2 Get 1 Free" automatic discount both applying to the same item), producing prices below cost. Define explicit **stacking/combination rules** (e.g., "only one automatic discount + one code-based discount may apply simultaneously") and enforce them in the pricing engine, not just in merchant documentation.

## 4.3.9 Security Considerations

- Rate-limit coupon code entry at checkout to prevent brute-force guessing of valid codes.
- Never trust client-calculated discount amounts — always recompute server-side at order placement.
- Validate usage limits atomically (a popular code near its usage limit is a race-condition risk — two simultaneous checkouts could both pass a stale "under limit" check).

## 4.3.10 KPIs & Analytics

- **Discount penetration rate** (% of orders using a discount)
- **Margin impact of promotions** (gross margin with/without discount period)
- **Coupon redemption rate** (used ÷ issued)
- **Incremental revenue from promotions** (vs. a control/holdout group where possible)

## 4.3.11 Testing Scenarios & Edge Cases

- Expired coupon still accepted due to timezone miscalculation at boundary (11:59 PM vs UTC end time).
- Coupon usage limit reached exactly during two simultaneous checkouts.
- Tiered B2B pricing where customer's negotiated price is lower than an active sitewide sale price — which should win?
- Free shipping discount applied to an order that also has a flat shipping surcharge for oversized items — proper precedence needed.

## 4.3.12 Common Production Issues

> ⚠️ **Warning** — Negative-margin bugs from stacking uncapped percentage discounts with already-discounted clearance pricing. Always define a price floor or exclude clearance items from stacking rules.

## 4.3.13 Best Practices

- Centralize all pricing/discount logic in a single pricing engine invoked consistently by cart, checkout, and order-edit flows — never duplicate the logic client-side and server-side.
- Log every applied discount against the order for auditability and finance reconciliation.
- A/B test major promotions before sitewide rollout.

## 4.3.14 Chapter Summary

- Pricing spans list price, tiered/customer-specific pricing, and rule-based discounts (code or automatic).
- Discount stacking rules must be explicit and enforced server-side to prevent negative-margin bugs.
- All discount calculations must be recomputed server-side at checkout — client-side amounts are advisory only.

## 4.3.15 Interview Questions

1. How would you design a system to prevent two simultaneous checkouts from both redeeming the last unit of a limited-quantity coupon?
2. What precedence rules would you apply when a customer-specific negotiated price and a sitewide sale price both apply to the same order?
3. Why must tax be recalculated *after* discounts are applied, not before?

## 4.3.16 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a discount stacking policy table (which discount types can combine with which) for a hypothetical store offering: sitewide automatic 10% off, a BOGO promotion, and customer-entered coupon codes. Cover at least 4 combination scenarios.

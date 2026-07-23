# Chapter 4.5 — Payment, Shipping, Returns, Refunds & Exchange

*(Payments and Logistics get full dedicated treatment in Parts XIII–XIV; this chapter covers their integration points within the core commerce module set, plus the returns/refund/exchange lifecycle in full.)*

## 4.5.1 Payment Module — Integration Overview

The payment module authorizes, captures, and reconciles funds against orders. Core states: **Authorized → Captured → Settled**, with branches for **Voided** (before capture) and **Refunded** (after capture).

```mermaid
stateDiagram-v2
    [*] --> Pending
    Pending --> Authorized: Gateway approves
    Pending --> Failed: Gateway declines
    Authorized --> Captured: Merchant captures (or auto-capture)
    Authorized --> Voided: Merchant voids before capture
    Captured --> Refunded: Full/partial refund
    Captured --> Settled: Funds transferred to merchant
    Failed --> [*]
    Voided --> [*]
    Refunded --> [*]
```

## 4.5.2 Shipping Module — Integration Overview

Shipping determines available methods, cost, and estimated delivery date at checkout, then hands off to carriers post-order. See Part XIV for carrier-level detail.

```sql
CREATE TABLE shipping_zones (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100),
    countries JSONB
);

CREATE TABLE shipping_rates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    zone_id UUID REFERENCES shipping_zones(id),
    name VARCHAR(100),         -- 'Standard', 'Express'
    price DECIMAL(12,2),
    min_weight INT,
    max_weight INT,
    estimated_days_min INT,
    estimated_days_max INT
);
```

## 4.5.3 Returns, Refunds & Exchange — Full Treatment

### What Is It / Why Needed

Returns management handles the reverse flow: a customer sends goods back, and the merchant issues a refund, exchange, or store credit. This is one of the highest-cost, most operationally complex modules in commerce — poor returns experiences directly damage repeat purchase rates, while overly lenient policies erode margin.

### Workflow

```mermaid
flowchart TD
    A[Customer initiates return request] --> B{Return reason}
    B --> C[Merchant/system approves or auto-approves]
    C --> D[Customer ships item back / drop-off]
    D --> E[Warehouse receives & inspects]
    E --> F{Item condition OK?}
    F -->|Yes| G{Refund or Exchange?}
    F -->|No - damaged/used| H[Reject or partial refund]
    G -->|Refund| I[Issue refund to original payment/store credit]
    G -->|Exchange| J[Ship replacement/different variant]
```

### Database Design

```sql
CREATE TABLE returns (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders(id),
    status VARCHAR(30) DEFAULT 'requested', -- requested, approved, in_transit, received, completed, rejected
    reason VARCHAR(100),
    resolution VARCHAR(20),  -- refund, exchange, store_credit
    requested_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE return_line_items (
    return_id UUID REFERENCES returns(id),
    order_line_item_id UUID REFERENCES order_line_items(id),
    quantity INT,
    condition VARCHAR(20) -- 'sellable', 'damaged', 'used'
);

CREATE TABLE refunds (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders(id),
    return_id UUID REFERENCES returns(id),
    amount DECIMAL(12,2),
    method VARCHAR(30), -- original_payment, store_credit, bank_transfer
    processed_at TIMESTAMPTZ
);
```

### API Example — Shopify Refund Creation

```json
POST /admin/api/2025-01/orders/{order_id}/refunds.json
{
  "refund": {
    "notify": true,
    "note": "Customer returned item - not as described",
    "refund_line_items": [
      { "line_item_id": 872934873, "quantity": 1, "restock_type": "return" }
    ],
    "transactions": [
      { "parent_id": 3839933, "amount": "19.99", "kind": "refund", "gateway": "shopify_payments" }
    ]
  }
}
```

### Sequence Diagram

```mermaid
sequenceDiagram
    participant C as Customer
    participant RET as Returns Portal
    participant WMS as Warehouse
    participant PAY as Payment Gateway
    participant INV as Inventory

    C->>RET: Request return (reason, items)
    RET->>RET: Auto-approve per policy or queue for review
    RET-->>C: Return label / drop-off instructions
    C->>WMS: Ship item back
    WMS->>WMS: Inspect condition
    WMS->>INV: Restock if sellable
    WMS->>PAY: Trigger refund
    PAY-->>C: Refund processed
```

### Return Policy Configuration Matrix

| Policy Dimension | Options |
|---|---|
| Return window | 7 / 15 / 30 / 90 days |
| Condition requirement | Unused with tags / Any condition / Defective only |
| Refund method | Original payment / Store credit (often with bonus %) / Bank transfer |
| Return shipping cost | Free / Customer-paid / Deducted from refund |
| Restocking fee | None / Flat / Percentage (common for large/custom items) |

### Security Considerations

- Validate return eligibility server-side against order history (prevent returning items never purchased, or already-returned items — "return fraud").
- Rate-limit and flag high-frequency return requesters for manual review (serial returner fraud pattern, sometimes called "wardrobing").

### KPIs & Analytics

- **Return rate** (% of orders/items returned)
- **Return reason distribution** (sizing, damaged, not-as-described, changed mind)
- **Refund cycle time** (request to funds returned)
- **Cost of returns** (reverse shipping + restocking + write-offs as % of revenue)

### Testing Scenarios & Edge Cases

- Partial return of a multi-item order — refund must correctly prorate shipping and any order-level discount.
- Return requested after policy window — system must reject or route to manual exception approval.
- Exchange for a different variant with a price difference — must correctly charge/refund the delta.
- Refund to a payment method that's since expired (e.g., an expired card) — must fall back to alternate refund method.

### Common Production Issues

> ⚠️ **Warning** — **Double refund**: manual refund processed by support agent while an automated return-received refund also fires. Prevent with idempotency keys per return and status locks.

> ⚠️ **Warning** — **Discount/tax miscalculation on partial refunds**: refunding one item from an order with an order-level percentage discount and destination-based tax requires proportional recalculation — a common source of customer complaints when refund amounts look "wrong."

### Best Practices

- Offer store credit with a small bonus (e.g., 5–10% extra) to convert refund requests into future revenue rather than lost revenue.
- Automate approval for low-risk returns (low value, good customer history) and route only exceptions to manual review.
- Clearly communicate return status at every stage (received, inspected, refund issued) to reduce support ticket volume.

## 4.5.4 Chapter Summary

- Payment and shipping modules covered here integrate into checkout; full carrier and gateway detail is in Parts XIII–XIV.
- Returns/refunds/exchange is a complete lifecycle (request → approval → receipt → inspection → resolution) with significant fraud and margin risk if not carefully designed.
- Partial refunds require careful proportional recalculation of discounts and tax — a frequent bug source.

## 4.5.5 Interview Questions

1. Walk through what happens, system-by-system, when a customer returns 1 of 3 items from an order that had a 20% order-level discount and destination-based tax.
2. How would you detect and mitigate "serial returner" fraud without harming legitimate customers?
3. Design an idempotency mechanism to prevent double refunds when both an automated and manual refund path exist.

## 4.5.6 Hands-On Exercise

> 🧪 **Try It Yourself** — Given an order of 3 items ($30, $20, $10 = $60 subtotal) with a 10% order-level discount and $5 flat shipping, calculate the correct refund amount if the customer returns only the $20 item. Show your proration logic.

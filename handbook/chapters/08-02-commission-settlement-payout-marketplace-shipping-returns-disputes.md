# Chapter 8.2 — Commission, Settlement, Payout, Marketplace Shipping, Returns & Dispute Resolution

## 8.2.1 Commission Structures

| Model | Description |
|---|---|
| Flat percentage | Fixed % of order value across all categories |
| Category-tiered | Different commission rates per product category (reflecting different margin profiles) |
| Subscription + reduced commission | Sellers pay a monthly fee for a lower per-transaction commission (common for high-volume sellers) |
| Listing fee + commission | Small per-listing fee plus a transaction commission (common in Etsy-style marketplaces) |

## 8.2.2 Settlement Flow

```mermaid
flowchart TD
    A[Customer Pays at Checkout] --> B[Payment Held by Marketplace/Payment Processor]
    B --> C[Order Delivered/Return Window Passes]
    C --> D[Commission + Fees Deducted]
    D --> E[Net Amount Credited to Seller Ledger]
    E --> F[Scheduled Payout - T+N Days]
    F --> G[Funds Transferred to Seller Bank Account]
```

## 8.2.3 Database Design

```sql
CREATE TABLE seller_ledger (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    seller_id UUID REFERENCES sellers(id),
    order_id UUID REFERENCES orders(id),
    gross_amount DECIMAL(12,2),
    commission_amount DECIMAL(12,2),
    other_fees DECIMAL(12,2),
    net_amount DECIMAL(12,2),
    status VARCHAR(20) DEFAULT 'pending', -- pending, cleared, paid_out, held_for_dispute
    created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE payouts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    seller_id UUID REFERENCES sellers(id),
    amount DECIMAL(12,2),
    period_start DATE,
    period_end DATE,
    status VARCHAR(20) DEFAULT 'scheduled', -- scheduled, processing, completed, failed
    paid_at TIMESTAMPTZ
);
```

## 8.2.4 API Example — Multi-Party Payment Split (Conceptual, Stripe Connect / Razorpay Route style)

```json
POST /payments/charges
{
  "amount": 4999,
  "currency": "INR",
  "transfers": [
    { "account": "acct_seller_8821", "amount": 4249 },
    { "account": "acct_platform", "amount": 750 }
  ]
}
```

## 8.2.5 Marketplace Shipping Models

| Model | Description |
|---|---|
| Seller-fulfilled | Seller ships directly to customer using their own logistics |
| Platform-fulfilled (FBA-style) | Seller ships bulk stock to platform warehouses; platform handles pick/pack/ship |
| Marketplace-managed logistics | Platform provides discounted courier rates/integration for seller-fulfilled orders |

## 8.2.6 Marketplace Returns Flow

```mermaid
sequenceDiagram
    participant C as Customer
    participant PLAT as Marketplace Platform
    participant S as Seller

    C->>PLAT: Initiate return request
    PLAT->>PLAT: Check policy (seller's + platform minimum)
    PLAT->>S: Notify seller of return
    C->>PLAT: Ship item back (platform-provided label)
    PLAT->>S: Item received at return center / seller
    S->>PLAT: Confirm condition
    PLAT->>C: Refund processed
    PLAT->>S: Adjust seller ledger (deduct previously credited commission-inclusive amount)
```

## 8.2.7 Dispute Resolution

```mermaid
flowchart TD
    A[Buyer or Seller Raises Dispute] --> B[Platform Support Reviews Evidence\n- photos, messages, tracking]
    B --> C{Resolution}
    C -->|Favor Buyer| D[Refund Issued, Seller Ledger Debited]
    C -->|Favor Seller| E[Refund Denied, Buyer Notified]
    C -->|Partial| F[Partial Refund + Ledger Adjustment]
```

Common dispute categories: item not as described, item not received (INR), damaged in transit, counterfeit claims, unauthorized returns (buyer claims non-receipt fraudulently).

## 8.2.8 Security Considerations

Multi-party payment splitting must be atomic and auditable (a failed split should never result in the platform or seller being over/under-paid); dispute evidence (photos, messages) must be tamper-evident/timestamped for fair resolution.

## 8.2.9 Scalability Considerations

Ledger calculations at scale (millions of orders across thousands of sellers) benefit from event-sourced, append-only ledger design (Chapter 4.2.6 pattern applied to financial settlement) enabling accurate historical reconciliation and audit.

## 8.2.10 KPIs & Analytics

Take rate (effective commission % of GMV), payout cycle time, dispute rate, dispute resolution time, dispute outcome distribution (buyer-favor vs. seller-favor ratio — a seller trust signal).

## 8.2.11 Testing Scenarios & Edge Cases

Order partially returned — commission must be proportionally reversed, not the full order's commission; payout scheduled but seller's bank account details invalid (must fail gracefully and retry/alert, not lose the payout); dispute raised after payout already processed (requires ledger adjustment/clawback mechanism).

## 8.2.12 Common Production Issues

> ⚠️ **Warning** — Payout clawback complexity: if a dispute resolves in the buyer's favor *after* the seller has already been paid out, the platform must debit the seller's *future* ledger or actively request repayment — a significantly harder operational problem than pre-payout deduction. Holding payouts for a buffer period after delivery (matching the return window) reduces this risk significantly.

## 8.2.13 Best Practices

- Hold seller payouts until the return/dispute window closes, not immediately upon delivery confirmation.
- Use an append-only ledger for all financial movements to support audit and dispute investigation.
- Provide sellers with transparent, real-time visibility into their ledger and upcoming payout schedule.

## 8.2.14 Chapter Summary

- Marketplace settlement requires commission calculation, multi-party payment splitting, and scheduled payouts with return/dispute-aware holding periods.
- Dispute resolution needs an evidence-based workflow balancing buyer and seller trust.
- Post-payout clawback is a significantly harder problem than pre-payout deduction — timing payout schedules around return windows mitigates this.

## 8.2.15 Interview Questions

1. Why should marketplace payouts be held until the return/dispute window closes rather than paid out immediately on delivery?
2. Design the ledger adjustment logic for a partial order return where only 1 of 3 items is returned.
3. How would you handle a dispute that resolves in the buyer's favor after the seller has already been paid out?

## 8.2.16 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a payout scheduling policy (e.g., "T+7 days after delivery, or immediately if return window has explicitly closed early") and justify the tradeoff between seller cash-flow satisfaction and platform clawback risk.

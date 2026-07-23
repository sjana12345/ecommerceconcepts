# Chapter 4.7 — Loyalty, Gift Cards & Subscriptions

## 4.7.1 Loyalty Programs

### What Is It / Why Needed
Loyalty programs reward repeat purchase behavior to increase retention and LTV (Chapter 1.4). Common mechanics: points-per-spend, tiered status (Bronze/Silver/Gold), and referral rewards.

### Workflow
```mermaid
flowchart TD
    A[Customer makes purchase] --> B[Points calculated - e.g. 1pt per $1]
    B --> C[Points credited to account]
    C --> D{Redeem?}
    D -->|Yes| E[Points converted to discount/reward]
    D -->|No| F[Points accumulate toward tier upgrade]
    F --> G[Tier benefits unlocked - e.g. free shipping, early access]
```

### Database Design
```sql
CREATE TABLE loyalty_accounts (
    customer_id UUID PRIMARY KEY REFERENCES customers(id),
    points_balance INT DEFAULT 0,
    tier VARCHAR(20) DEFAULT 'bronze',
    lifetime_points INT DEFAULT 0
);

CREATE TABLE loyalty_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id),
    order_id UUID REFERENCES orders(id),
    points_delta INT,
    reason VARCHAR(50), -- 'purchase', 'redemption', 'referral', 'expiry', 'manual_adjustment'
    created_at TIMESTAMPTZ DEFAULT now()
);
```

### KPIs
- Program enrollment rate, redemption rate, repeat purchase rate (members vs. non-members), points liability (accounting consideration — unredeemed points are a financial liability).

> ⚠️ **Warning** — Unredeemed loyalty points represent a real accounting liability. Finance teams need reporting on outstanding point balances, and programs should have expiry policies to bound this liability.

## 4.7.2 Gift Cards

### What Is It / Why Needed
A prepaid stored-value instrument redeemable for merchandise — drives upfront cash flow, enables gifting, and (breakage — unredeemed balances) contributes pure margin.

### Database Design
```sql
CREATE TABLE gift_cards (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code VARCHAR(20) UNIQUE NOT NULL,
    initial_balance DECIMAL(12,2),
    current_balance DECIMAL(12,2),
    currency VARCHAR(3),
    expires_at DATE,
    status VARCHAR(20) DEFAULT 'active' -- active, redeemed, expired, disabled
);

CREATE TABLE gift_card_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    gift_card_id UUID REFERENCES gift_cards(id),
    order_id UUID REFERENCES orders(id),
    amount DECIMAL(12,2), -- negative for redemption, positive for issuance/reload
    created_at TIMESTAMPTZ DEFAULT now()
);
```

### API Example
```json
POST /admin/api/2025-01/gift_cards.json
{
  "gift_card": {
    "initial_value": "50.00",
    "note": "Purchased as gift by customer #4821",
    "expires_on": "2027-07-23"
  }
}
```

### Security Considerations
- Gift card codes must be sufficiently random/long to resist brute-force guessing (a common fraud vector — attackers script-check sequential/short codes for balance).
- Rate-limit gift card balance-check and redemption endpoints.

### Edge Cases
- Partial redemption across multiple orders (balance must decrement correctly and support multiple partial uses).
- Refund of an order partially paid with a gift card — refund should typically return funds to the gift card, not the original payment method, to avoid creating free money.
- Gift card used as one of several payment methods on a single order (split tender).

## 4.7.3 Subscriptions (Commerce Module View)

*(Full business-model treatment in Chapter 2.5 and Chapter 5.13; this section covers the module mechanics.)*

### Workflow
```mermaid
sequenceDiagram
    participant C as Customer
    participant SUB as Subscription Engine
    participant PAY as Payment Gateway
    participant OMS as Order Service

    Note over SUB: Billing cycle triggers (e.g. every 30 days)
    SUB->>PAY: Charge saved payment method
    alt Success
        PAY-->>SUB: Charge succeeded
        SUB->>OMS: Create recurring order
        OMS-->>C: Order confirmation
    else Failure
        PAY-->>SUB: Charge failed
        SUB->>SUB: Enter dunning retry schedule
        SUB-->>C: Payment failed notification
    end
```

### Database Design
```sql
CREATE TABLE subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id),
    status VARCHAR(20) DEFAULT 'active', -- active, paused, cancelled, past_due
    billing_interval VARCHAR(20), -- 'monthly', 'weekly', etc.
    next_billing_date DATE,
    payment_method_id UUID
);

CREATE TABLE subscription_line_items (
    subscription_id UUID REFERENCES subscriptions(id),
    variant_id UUID REFERENCES variants(id),
    quantity INT
);
```

### Edge Cases
- Failed payment on renewal — dunning retry schedule (e.g., retry at day 1, 3, 7) before cancellation.
- Customer pauses subscription mid-cycle — must not double-charge on resume.
- Plan upgrade/downgrade mid-cycle — proration calculation required.

## 4.7.4 Common Production Issues (All Three Modules)

> ⚠️ **Warning** — Race condition on simultaneous gift card redemption from two browser tabs/devices, potentially allowing the balance to be spent twice before both transactions commit. Use atomic balance decrement operations (`UPDATE ... WHERE current_balance >= amount`) rather than read-then-write logic.

## 4.7.5 Best Practices

- Treat loyalty points, gift card balances, and subscription billing as financial ledgers — always append-only transaction logs, never just a mutable balance field updated in place.
- Build dunning management (retry logic + customer communication) as a first-class subscription feature, not an afterthought — involuntary churn from failed payments is often the largest controllable churn driver.

## 4.7.6 Chapter Summary

- Loyalty, gift cards, and subscriptions are all "stored value / recurring value" modules requiring ledger-style, auditable data models.
- Gift card and loyalty point balances are real financial liabilities requiring accounting visibility.
- Subscription dunning management is a high-leverage lever against involuntary churn.

## 4.7.7 Interview Questions

1. Why should gift card balance updates use atomic conditional decrements rather than read-modify-write logic?
2. Design a dunning retry schedule for failed subscription payments, balancing recovery rate against customer annoyance.
3. What accounting consideration applies to unredeemed loyalty points and gift card balances?

## 4.7.8 Hands-On Exercise

> 🧪 **Try It Yourself** — Design the SQL for redeeming a gift card safely under concurrency (hint: use a conditional `UPDATE` with a `WHERE current_balance >= amount` clause and check the affected row count).

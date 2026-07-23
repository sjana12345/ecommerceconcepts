# Chapter 20.13 — Case Study: Subscription Business (Curated Box)

## 20.13.1 Business Requirements

**"CurateBox"** ships a monthly curated snack/lifestyle box, needing recurring billing with strong dunning management, preference-based curation, pause/skip/swap self-service, and predictable demand-driven inventory planning.

## 20.13.2 Functional Modules

Recurring billing engine (Chapter 4.7.3), dunning management, self-service subscription management, preference/curation quiz, cohort/churn analytics.

## 20.13.3 Architecture Diagram

```mermaid
flowchart TB
    SIGNUP[Signup + Preference Quiz] --> SUB[Subscription Engine]
    SUB --> BILL[Recurring Billing]
    BILL --> DUNNING[Dunning Management]
    SUB --> CURATE[Curation Engine\n- preference-based box contents]
    CURATE --> FORECAST[Demand Forecasting\n- based on active subscriber count]
    FORECAST --> WH[Warehouse - Pack & Ship]
    SUB --> PORTAL[Self-Service Portal\n- pause/skip/swap]
```

## 20.13.4 Database Design

```sql
-- Reuses subscriptions, subscription_line_items from Chapter 4.7.3

CREATE TABLE subscriber_preferences (
    customer_id UUID REFERENCES customers(id),
    preference_key VARCHAR(50), -- 'spice_tolerance', 'dietary_restriction'
    preference_value VARCHAR(100)
);

CREATE TABLE box_curations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    subscription_id UUID REFERENCES subscriptions(id),
    box_month DATE,
    curated_items JSONB,
    status VARCHAR(20) DEFAULT 'planned' -- planned, packed, shipped, skipped
);
```

## 20.13.5 API Flow — Monthly Billing + Skip Handling

```mermaid
sequenceDiagram
    participant SCHED as Billing Scheduler
    participant SUB as Subscription Service
    participant PAY as Payment Gateway
    participant CURATE as Curation Engine
    participant WH as Warehouse

    SCHED->>SUB: Trigger monthly cycle for subscriber X
    alt Subscriber skipped this month
        SUB->>SUB: No charge, no box generated
    else Active
        SUB->>PAY: Charge saved payment method
        alt Payment success
            PAY-->>SUB: Success
            SUB->>CURATE: Generate curated box per preferences
            CURATE->>WH: Pack & ship
        else Payment failure
            PAY-->>SUB: Failed
            SUB->>SUB: Enter dunning retry schedule (Chapter 4.7.6)
        end
    end
```

## 20.13.6 Customer / Admin / Seller Journey

**Customer:** Signs up with preference quiz → manages subscription via portal (pause, skip, swap items, update preferences) → receives monthly box → can cancel anytime with a win-back offer prompt.
**Admin:** Monitors cohort retention curves, manages curation content calendar, oversees dunning recovery performance.
**Warehouse Ops:** Plans packing capacity against forecasted active-subscriber count for the month, factoring in known skips.

## 20.13.7 Warehouse / Inventory / Payment / Shipping / Return Flow

Demand is forecastable from active subscriber count and known skip rate (Chapter 5.13.7) — a materially easier planning problem than standard retail; payment is recurring/tokenized; shipping is standard parcel on a monthly cadence; returns are rare (perishable/curated items) with issues resolved via credit/replacement rather than physical return.

## 20.13.8 Technology Stack

Shopify + Recharge (or Bold Subscriptions) for billing, a custom curation engine matching subscriber preferences to available inventory, Klaviyo for lifecycle marketing (welcome series, win-back campaigns).

## 20.13.9 Scalability Strategy

Reduce involuntary churn via smart dunning retry timing optimization (Chapter 5.13.11); improve LTV via upsell (add-on items) within the subscription; build predictive churn models to trigger proactive retention offers before cancellation.

## 20.13.10 Security

Stored payment method tokenization (Chapter 13.1.6); self-service portal access control tied to authenticated customer session.

## 20.13.11 Monitoring

MRR/ARR, churn rate (voluntary/involuntary split), dunning recovery rate, cohort retention curves by signup month, skip rate trend (a leading indicator of engagement decline).

## 20.13.12 Estimated Cost Profile

Subscription billing platform fees (typically a % of recurring revenue), curated product/COGS cost, packaging design cost, marketing/CAC for subscriber acquisition (a major cost line given subscription businesses' LTV-payback-period-dependent economics).

## 20.13.13 Risks

Involuntary churn from failed payments eroding MRR silently if dunning isn't well-tuned (Chapter 5.13.20); curation quality decline causing voluntary churn if preference data isn't kept current; demand forecasting errors from skip-rate misestimation causing over/under-packing.

## 20.13.14 Best Practices Applied

Dunning retry schedule tuned for recovery rate vs. subscriber goodwill balance (Chapter 5.13.21); preference data refreshed periodically (not just at signup) to keep curation relevant; skip-aware demand forecasting to avoid wasted packing capacity.

## 20.13.15 Chapter Summary

This case study applies Chapter 5.13's subscription business patterns — recurring billing, dunning, preference-based curation, and skip-aware forecasting — into a complete curated-box architecture.

## 20.13.16 Interview Questions

1. Why is subscriber-based demand forecasting materially easier than standard retail demand forecasting, and what does that enable operationally?
2. Design a dunning retry schedule and justify the timing/channel choices for each retry attempt.

## 20.13.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design the monthly packing capacity forecast calculation given: total active subscribers, historical skip rate, and a 5% buffer for late preference changes — show the formula and how it adjusts month-to-month as skip rate data updates.

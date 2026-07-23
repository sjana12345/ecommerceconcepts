# Chapter 5.13 — Subscription Business (Vertical Application)

*(Business model mechanics in Chapter 2.5.1 and module design in Chapter 4.7.3; this chapter applies the full vertical template.)*

## 5.13.1 Business Overview

Subscription businesses sell recurring access to products (replenishment boxes, curated boxes) or services (content, software), with success measured primarily through retention/churn rather than one-time conversion.

## 5.13.2 Industry Challenges

Involuntary churn (failed payments), voluntary churn (cancellations), subscriber acquisition cost payback period, and inventory/demand forecasting for recurring shipments (which is more predictable than one-off retail but must handle plan changes/pauses).

## 5.13.3 Business Workflow

See Chapter 4.7.3 sequence diagram — signup → recurring billing → fulfillment → renewal or dunning on failure.

## 5.13.4 Customer Journey

Signup with plan selection → onboarding (set preferences for curated boxes) → recurring delivery → self-service management (pause, skip, swap products, change frequency) → win-back campaigns if cancelled.

## 5.13.5 Merchant Journey

Merchants monitor cohort retention curves, manage dunning/recovery workflows, and plan inventory against subscriber base forecasts (more predictable demand than pure D2C retail, enabling tighter inventory planning).

## 5.13.6 Order Flow

Recurring order generation is system-triggered (not customer-initiated) on each billing cycle; must handle plan changes, pauses, and skips without creating duplicate charges or missed billing cycles.

## 5.13.7 Inventory Flow

Forecastable based on active subscriber count and known billing dates — a materially easier planning problem than demand-driven retail, but requires careful handling of "skip this month" logic to avoid picking/packing for skipped subscribers.

## 5.13.8 Pricing, Tax, Discount, Shipping, Returns

| Area | Subscription-Specific Practice |
|---|---|
| Pricing | Discount for annual vs. monthly commitment; multi-tier plans |
| Discount | First-box discount for acquisition, loyalty pricing for long-tenure subscribers |
| Returns | Typically no returns on consumed subscription boxes; refund/credit for damaged/missing items |

## 5.13.9 Integrations

Recurring billing platforms (Recharge, Bold Subscriptions, Chargebee), dunning/payment retry services, customer self-service portals.

## 5.13.10 Recommended Platform(s)

Shopify + Recharge/Bold for D2C subscription boxes; Chargebee/Recurly as a dedicated billing engine for SaaS-style access subscriptions; Chapter 2.5.1 covers billing-engine architecture in more depth.

## 5.13.11 Scaling Strategy

Reduce involuntary churn via smart dunning (retry timing optimization), improve LTV via upsell/cross-sell within the subscription, and build predictive churn models to trigger proactive retention offers.

## 5.13.12 Security

Stored payment method security (tokenization, PCI scope reduction — Chapter 13), self-service portal access control.

## 5.13.13 Analytics & KPIs

MRR/ARR, churn rate (voluntary/involuntary), LTV:CAC ratio, dunning recovery rate, subscriber cohort retention curves.

## 5.13.14 Case Study

See **Chapter 20.13 — Subscription Business Case Study**.

## 5.13.15 Architecture

See Chapter 4.7.3 for the core billing/fulfillment architecture.

## 5.13.16 Required Modules

Recurring billing engine, Dunning management, Self-service subscription management (pause/skip/swap), Cohort/churn analytics.

## 5.13.17 Sample Store Walkthrough

Plan selection page (monthly vs. annual) → quiz/preference onboarding for curated boxes → account dashboard showing next billing date, upcoming box contents, pause/skip controls → automated renewal → win-back email sequence upon cancellation.

## 5.13.18 Testing Strategy

Test proration on mid-cycle plan changes, skip-a-month logic (must not bill or fulfill), dunning retry scheduling, and cancellation/reactivation flows.

## 5.13.19 Chapter Summary

- Subscription businesses are retention-first, not conversion-first, with success measured through churn/LTV metrics.
- Dunning management for involuntary churn is the single highest-leverage retention lever.
- Subscriber-based demand forecasting is materially more predictable than standard retail.

## 5.13.20 Interview Questions

1. Why is involuntary churn (failed payments) often a larger and more fixable problem than voluntary churn (cancellations)?
2. Design proration logic for a subscriber upgrading from a $20/month to a $35/month plan on day 10 of a 30-day cycle.

## 5.13.21 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a dunning retry schedule (attempt timing and channel) for a failed subscription payment, optimizing for recovery rate while minimizing customer annoyance and involuntary churn.

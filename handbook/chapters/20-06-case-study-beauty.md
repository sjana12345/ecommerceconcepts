# Chapter 20.6 — Case Study: Beauty Brand (Subscription + Influencer-Driven D2C)

## 20.6.1 Business Requirements

**"Glowlab"** is a D2C skincare/cosmetics brand driving growth through influencer partnerships and a subscribe-and-save replenishment program, needing AR shade-matching, affiliate attribution, and expiry-aware inventory.

## 20.6.2 Functional Modules

Catalog with shade variants (Chapter 5.8), AR virtual try-on, affiliate/influencer tracking, subscription/replenishment engine (Chapter 4.7.3), expiry-aware (FEFO) inventory.

## 20.6.3 Architecture Diagram

```mermaid
flowchart TB
    INF[Influencer Landing Pages] --> WEB[Storefront]
    WEB --> AR[AR Shade-Matching Service]
    WEB --> ORD[Order Service]
    ORD --> SUB[Subscription Billing Engine]
    ORD --> AFF[Affiliate Attribution Service]
    ORD --> INV[FEFO Inventory - Chapter 5.2.7 pattern]
```

## 20.6.4 Database Design

```sql
CREATE TABLE affiliates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255),
    commission_rate DECIMAL(5,2)
);

CREATE TABLE affiliate_clicks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    affiliate_id UUID REFERENCES affiliates(id),
    customer_cookie_id VARCHAR(100),
    clicked_at TIMESTAMPTZ DEFAULT now(),
    expires_at TIMESTAMPTZ -- 30-day attribution window
);

CREATE TABLE affiliate_conversions (
    order_id UUID REFERENCES orders(id),
    affiliate_id UUID REFERENCES affiliates(id),
    commission_amount DECIMAL(10,2)
);
```

## 20.6.5 API Flow — Affiliate Attribution at Checkout

```mermaid
sequenceDiagram
    participant C as Customer
    participant LP as Influencer Landing Page
    participant WEB as Storefront
    participant AFF as Attribution Service
    participant ORD as Order Service

    C->>LP: Clicks influencer link (?ref=influencer123)
    LP->>AFF: Log click + set attribution cookie (30-day window)
    C->>WEB: Browses, later purchases
    WEB->>AFF: Check for valid attribution cookie
    AFF-->>WEB: Attributed to influencer123
    WEB->>ORD: Create order with affiliate reference
    ORD->>AFF: Record conversion + commission owed
```

## 20.6.6 Customer / Admin / Seller Journey

**Customer:** Discovers via influencer content → AR shade-matches on PDP → purchases with subscribe-and-save option → receives replenishment reminders → manages subscription via self-service portal.
**Admin:** Manages influencer partnership terms/payouts, monitors subscription cohort retention (Chapter 5.13.13), tracks expiry-dated inventory.
**Marketing Team:** Analyzes influencer-attributed revenue and ROI per partnership.

## 20.6.7 Warehouse / Inventory / Payment / Shipping / Return Flow

FEFO allocation for expiry-dated cosmetics (Chapter 5.8.6); subscription billing triggers recurring order generation (Chapter 4.7.3); returns policy excludes opened/used items per hygiene standards (Chapter 5.8.7).

## 20.6.8 Technology Stack

Shopify with Recharge (subscriptions), an AR try-on app, an affiliate tracking app (or custom-built attribution service), Klaviyo for replenishment/retention marketing.

## 20.6.9 Scalability Strategy

Expand subscription attach rate as primary LTV lever (Chapter 5.8.18); systematically grow the influencer network with tiered commission structures rewarding top performers; use shade-matching data to improve future product formulation decisions.

## 20.6.10 Security

Standard payment/PCI security; affiliate cookie/attribution data handled per privacy regulations (Chapter 18.1.3).

## 20.6.11 Monitoring

Subscription churn/retention cohort curves (Chapter 5.13.13), affiliate-attributed revenue by partner, shade-match-driven return rate trend.

## 20.6.12 Estimated Cost Profile

Influencer partnership/commission cost, subscription billing platform fees, AR try-on service licensing, standard Shopify Plus platform costs.

## 20.6.13 Risks

Attribution window disputes (multiple influencers claiming credit for one conversion — Chapter 5.8.20); involuntary subscription churn from failed payments (Chapter 5.13.20); expiry-date inventory write-offs if replenishment forecasting is inaccurate.

## 20.6.14 Best Practices Applied

Clear, documented attribution window/last-click (or agreed model) policy to resolve multi-influencer disputes; dunning management for subscription payment failures (Chapter 4.7.6); FEFO inventory discipline for expiry-sensitive cosmetics.

## 20.6.15 Chapter Summary

This case study combines Chapter 5.8's beauty-specific patterns (shade-matching, expiry) with Chapter 4.7's subscription/loyalty and Chapter 5.8's affiliate-attribution mechanics into one architecture.

## 20.6.16 Interview Questions

1. How would you resolve an attribution dispute when a customer clicks two different influencers' links before purchasing?
2. Design a dunning schedule specifically tuned for a subscription beauty box business balancing recovery rate against subscriber goodwill.

## 20.6.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design the affiliate commission calculation logic for a scenario with a 30-day last-click attribution window, specifying exactly which influencer gets credit when a customer clicks influencer A on day 1 and influencer B on day 25, then purchases on day 28.

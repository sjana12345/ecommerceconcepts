# Chapter 20.8 — Case Study: Multi-Vendor Marketplace

## 20.8.1 Business Requirements

**"BazaarConnect"** is a vertical marketplace for home decor/handmade goods, onboarding thousands of independent sellers, requiring seller KYC/onboarding, multi-party settlement, order splitting across sellers, and dispute resolution.

## 20.8.2 Functional Modules

Seller onboarding/KYC (Chapter 8.1), multi-seller catalog with de-duplication, order splitting, commission/settlement engine (Chapter 8.2), dispute resolution workflow, seller performance tiering.

## 20.8.3 Architecture Diagram

```mermaid
flowchart TB
    SELLERS[Thousands of Sellers] --> ONBOARD[Onboarding/KYC Service]
    ONBOARD --> CAT[Multi-Seller Catalog]
    CAT --> WEB[Marketplace Storefront]
    WEB --> ORD[Order Service]
    ORD --> SPLIT[Order Splitting Engine]
    SPLIT --> SUBORD1[Seller A Sub-order]
    SPLIT --> SUBORD2[Seller B Sub-order]
    SUBORD1 --> LEDGER[Seller Ledger/Settlement]
    SUBORD2 --> LEDGER
    LEDGER --> PAYOUT[Scheduled Payouts]
    ORD --> DISPUTE[Dispute Resolution Service]
```

## 20.8.4 Database Design

```sql
-- Reuses sellers, seller_ledger, payouts from Chapter 8.1.4/8.2.3

CREATE TABLE marketplace_orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id),
    total_amount DECIMAL(12,2)
);

CREATE TABLE seller_sub_orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    marketplace_order_id UUID REFERENCES marketplace_orders(id),
    seller_id UUID REFERENCES sellers(id),
    subtotal DECIMAL(12,2),
    status VARCHAR(20) DEFAULT 'pending' -- pending, shipped, delivered, disputed
);
```

## 20.8.5 API Flow — Multi-Seller Checkout

```mermaid
sequenceDiagram
    participant C as Customer
    participant CO as Checkout
    participant ORD as Order Service
    participant SPLIT as Order Splitting Engine
    participant S1 as Seller A
    participant S2 as Seller B

    C->>CO: Checkout with items from 2 sellers
    CO->>ORD: Create marketplace order
    ORD->>SPLIT: Split into sub-orders
    SPLIT->>S1: Sub-order notification
    SPLIT->>S2: Sub-order notification
    S1-->>C: Tracking for Seller A items
    S2-->>C: Tracking for Seller B items
    C->>ORD: Views unified order (both sub-orders)
```

## 20.8.6 Customer / Admin / Seller Journey

**Customer:** Single checkout across multiple sellers → unified order view showing separate tracking per seller → single support contact point for disputes regardless of which seller is involved.
**Platform Admin:** Monitors seller performance tiers (Chapter 8.1.4), resolves escalated disputes, manages payout scheduling.
**Seller:** Onboards via KYC, lists products (bulk feed or manual), manages own fulfillment, views ledger/payout dashboard (row-level scoped, Chapter 4.6.6).

## 20.8.7 Warehouse / Inventory / Payment / Shipping / Return Flow

Each seller manages their own inventory/fulfillment (Chapter 5.11.7); payment collected once from customer, split via multi-party payment processing (Chapter 8.2.4); shipping is seller-fulfilled with platform-negotiated courier rate options; returns/disputes route through platform-mediated resolution (Chapter 8.2.7).

## 20.8.8 Technology Stack

Custom-built marketplace core (or Mirakl/CommerceTools-based) with Razorpay Route or Stripe Connect for payment splitting, a dedicated dispute-resolution ticketing system, seller-facing dashboard application with strict row-level data scoping.

## 20.8.9 Scalability Strategy

Expand seller acquisition/category breadth; invest in trust signals (verified badges, ratings) as seller count scales into the thousands (Chapter 5.11.11); introduce platform-fulfillment services for top sellers wanting delivery consistency.

## 20.8.10 Security

Row-level scoping for seller dashboards to prevent IDOR (Chapter 4.6.6 — the single most critical marketplace security control); KYC/fraud prevention at onboarding (Chapter 8.1.7); secure multi-party payment splitting.

## 20.8.11 Monitoring

GMV and take rate (Chapter 8.1.9), seller performance tier distribution, dispute rate and resolution time, order-splitting accuracy (no lost/duplicated sub-orders).

## 20.8.12 Estimated Cost Profile

Payment processing/splitting fees, dispute-resolution operational staffing cost, seller onboarding/KYC verification cost, platform infrastructure cost scaling with seller and order count.

## 20.8.13 Risks

IDOR vulnerabilities exposing one seller's data to another (Chapter 4.6.6's top marketplace risk); payout clawback complexity when disputes resolve after payout (Chapter 8.2.12); catalog moderation bottlenecks as seller onboarding scales (Chapter 8.1.11).

## 20.8.14 Best Practices Applied

Payout holding period matched to return/dispute window (Chapter 8.2.13); automated KYC verification and catalog moderation to avoid onboarding bottlenecks (Chapter 8.1.12); append-only seller ledger for audit and dispute investigation (Chapter 8.2.13).

## 20.8.15 Chapter Summary

This case study applies the full marketplace architecture from Part VII/VIII — onboarding, order splitting, settlement, and dispute resolution — at multi-thousand-seller scale.

## 20.8.16 Interview Questions

1. Why is row-level data scoping the single most critical security control in a multi-vendor marketplace architecture?
2. Design the order-splitting logic ensuring a customer's single payment correctly reconciles against multiple sellers' individual ledgers with no discrepancy.

## 20.8.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a dispute resolution SLA policy (response time, evidence requirements, escalation path) for a marketplace handling "item not as described" disputes, balancing buyer trust against seller fairness.

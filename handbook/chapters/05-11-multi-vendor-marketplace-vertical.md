# Chapter 5.11 — Multi-Vendor Marketplace (Vertical Application)

*(Business model in Chapter 2.2; full operational deep-dive in Part VII/VIII. This chapter applies the vertical template.)*

## 5.11.1 Business Overview

A multi-vendor marketplace aggregates many independent sellers under one platform, spanning general marketplaces (Amazon-style), vertical/niche marketplaces (Etsy-style handmade goods), and B2B marketplaces (industrial supply aggregators).

## 5.11.2 Industry Challenges

Seller quality control at scale, complex multi-party settlement/tax, catalog duplication (many sellers listing the "same" product with different quality/price), and trust/dispute resolution between buyer and seller with the platform as intermediary.

## 5.11.3 Business Workflow

See Chapter 2.2.1 marketplace operational flow diagram — seller onboarding → catalog listing/approval → order → routing to seller → fulfillment → commission deduction → payout.

## 5.11.4 Customer Journey

Search/browse across all sellers' combined catalog → compare offers for the "same" product from multiple sellers (Buy Box-style ranking) → purchase → order may ship from a specific seller (not the platform) → dispute/return routed through platform mediation if needed.

## 5.11.5 Merchant/Seller Journey

Sellers register (KYC/onboarding), list products (individually or via bulk feed), manage their own inventory/pricing within platform rules, fulfill orders (or use platform fulfillment services), and receive periodic payouts net of commission.

## 5.11.6 Order Flow

Order splitting: a single customer cart may span multiple sellers, requiring the order to split into multiple seller-specific sub-orders for fulfillment and settlement purposes while presenting as one checkout to the buyer.

## 5.11.7 Inventory Flow

Each seller owns and manages their own inventory; the marketplace platform typically only tracks quantity/availability signals, not full inventory management, unless offering a fulfillment service (like Amazon FBA).

## 5.11.8 Pricing, Tax, Discount, Shipping, Returns

Full detail in Chapter 8.2 (Commission, Settlement, Payout, Disputes) — each seller may have different tax jurisdiction/registration, different shipping rates, and different return policies within platform-mandated minimums.

## 5.11.9 Integrations

Seller onboarding/KYC verification services, multi-party payment splitting (Razorpay Route, Stripe Connect), tax calculation per seller jurisdiction, dispute resolution/chat tooling.

## 5.11.10 Recommended Platform(s)

CommerceTools or Elastic Path for composable enterprise marketplaces; Arcadier, Sharetribe, or custom-built stacks for SMB/mid-market marketplaces; Mirakl for large enterprise marketplace deployments (retailers adding marketplace capability to an existing storefront).

## 5.11.11 Scaling Strategy

Expand seller acquisition and category breadth, invest in trust/quality signals (ratings, verified badges) as seller count grows, introduce platform-fulfillment services to improve delivery consistency across sellers.

## 5.11.12 Security

Multi-party payment security (Chapter 13), seller identity verification/fraud prevention, row-level data scoping for seller dashboards (Chapter 4.6.6 — IDOR risk is especially acute here).

## 5.11.13 Analytics & KPIs

GMV, take rate, seller retention rate, buyer-seller dispute rate, average seller rating, marketplace-wide fill rate.

## 5.11.14 Case Study

See **Chapter 20.8 — Marketplace Case Study**.

## 5.11.15 Architecture

Full architecture diagram in Chapter 8.1.

## 5.11.16 Required Modules

Seller onboarding/KYC, Multi-seller catalog with de-duplication/Buy-Box ranking, Order splitting, Commission/settlement engine, Dispute resolution workflow.

## 5.11.17 Sample Store Walkthrough

Search results showing offers from multiple sellers for the same product → seller selection (or auto-selected "best offer") → cart spanning 2 sellers → single checkout, two sub-orders created → separate tracking/delivery per seller → unified order history view for the buyer.

## 5.11.18 Testing Strategy

Test order-splitting logic across multi-seller carts, commission calculation accuracy across different seller commission tiers, payout timing/reconciliation, and seller-scoped data access (IDOR testing).

## 5.11.19 Chapter Summary

- Multi-vendor marketplaces require order-splitting, multi-party settlement, and strong seller-side data scoping.
- Trust and quality control mechanisms become more critical as seller count scales.
- This vertical's technical depth is covered fully in Part VII/VIII.

## 5.11.20 Interview Questions

1. How would you design order splitting for a cart containing items from 3 different sellers, while keeping the checkout experience unified for the buyer?
2. What "Buy Box" ranking factors would you use when multiple sellers list the same product?

## 5.11.21 Hands-On Exercise

> 🧪 **Try It Yourself** — Design the sub-order data model needed to support one buyer-facing order that splits into multiple seller-facing fulfillment orders, while keeping a single payment/refund reconciliation view for support agents.

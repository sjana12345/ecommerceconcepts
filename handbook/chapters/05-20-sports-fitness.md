# Chapter 5.20 — Sports & Fitness

## 5.20.1 Business Overview

Sports and fitness e-commerce sells equipment, apparel, nutrition/supplements, and increasingly bundled digital fitness content/memberships, blending physical retail with subscription/community engagement models.

## 5.20.2 Industry Challenges

- **Seasonality** tied to sport calendars (ski gear in winter, swim gear in summer) and fitness resolution cycles (January surge).
- **Sizing complexity** for apparel/footwear (similar to Fashion, Chapter 5.1) plus equipment-fit complexity (bike sizing, racket grip size).
- **Expertise-driven purchase decisions** — customers often need technical guidance (which running shoe for pronation type, which bike frame size) that's hard to replicate online.
- **Supplement/nutrition regulatory compliance** (labeling, health claims restrictions).

## 5.20.3 Business Workflow

Standard retail workflow (Chapter 4) with technical fit-guidance content and increasingly a subscription layer (supplement replenishment, fitness membership/content bundling).

## 5.20.4 Customer Journey

Research-heavy for equipment (technical spec comparison, expert reviews) → fit-guidance tools (shoe finder quizzes, bike size calculators) → purchase → for supplements, subscription/replenishment enrollment → for fitness content bundles, ongoing engagement similar to Chapter 5.17 (Digital Products/Courses).

## 5.20.5 Merchant Journey

Merchants manage seasonal buying/markdown cycles (similar to Fashion, Chapter 5.1.11), curate expert content/guides to replace in-store expertise, and increasingly build hybrid product+membership offerings (equipment + app-based training content).

## 5.20.6 Order Flow & Inventory Flow

Standard flow; equipment sizing (Chapter 5.1's variant model) applies to apparel/footwear; nutrition/supplements follow expiry-aware inventory similar to Chapter 5.2's FEFO pattern.

## 5.20.7 Pricing, Tax, Discount, Shipping, Returns

| Area | Sports/Fitness-Specific Practice |
|---|---|
| Discount | Seasonal clearance, bundle pricing (equipment + accessories), membership-tier pricing |
| Returns | Used/tested equipment (e.g., worn shoes) often has stricter return conditions than unworn apparel |

## 5.20.8 Integrations

Fit-guidance/sizing quiz tools, subscription billing for supplements, fitness app/content platform integration for hybrid physical+digital offerings.

## 5.20.9 Recommended Platform(s)

Shopify (dominant for D2C sports/fitness brands) with subscription apps for supplements and fit-quiz apps for equipment sizing guidance.

## 5.20.10 Scaling Strategy

Expand into hybrid product+membership models (equipment purchase unlocking app-based coaching content) to build recurring revenue beyond one-time equipment sales, and build expert content/community to replace in-store guidance.

## 5.20.11 Security

Standard e-commerce security; health-related supplement data claims must be compliance-reviewed content, not a security concern per se but a legal-risk consideration.

## 5.20.12 Analytics & KPIs

Seasonal sell-through rate, fit-quiz completion-to-purchase conversion, subscription attach rate (supplements), return rate by category (equipment vs. apparel).

## 5.20.13 Case Study

Sports/fitness follows patterns established in the Fashion (Chapter 20.1) and Subscription Business (Chapter 20.13) case studies for its apparel/equipment and supplement/membership lines respectively.

## 5.20.14 Architecture

Combines the Fashion architecture (Chapter 5.1.15) for apparel/equipment with the Subscription architecture (Chapter 4.7.3) for supplements/memberships.

## 5.20.15 Required Modules

Catalog with technical spec attributes, Fit-guidance quiz/tool integration, Subscription/replenishment for supplements, Expert content/CMS for buying guides.

## 5.20.16 Sample Store Walkthrough

Category browse (running, cycling, strength) → fit-quiz tool ("find your running shoe") → PDP with technical specs and expert review content → checkout → for supplements, subscribe-and-save option → post-purchase training content/app access if bundled.

## 5.20.17 Testing Strategy

Test fit-quiz recommendation accuracy and completion tracking, seasonal markdown cascade logic (Chapter 5.1.18 pattern), subscription replenishment timing for supplements, and technical spec filter accuracy.

## 5.20.18 Chapter Summary

- Sports/fitness commerce blends fashion-like sizing/seasonality challenges with an emerging hybrid product+membership/content model.
- Fit-guidance tools substitute for lost in-store expert advice, directly affecting conversion and return rates.
- Supplement subscription/replenishment is a strong recurring-revenue lever within this vertical.

## 5.20.19 Interview Questions

1. How would you design a fit-guidance quiz system that recommends products and tracks its own recommendation-to-purchase conversion rate for continuous improvement?
2. Why might a sports/fitness brand want to bundle physical equipment purchases with ongoing digital content/coaching access, and what commerce module changes does that require?

## 5.20.20 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a fit-guidance quiz (5-7 questions) for running shoe recommendations, and map each possible answer combination to a specific product recommendation logic (rule-based, not ML) that a small merchant could realistically implement.

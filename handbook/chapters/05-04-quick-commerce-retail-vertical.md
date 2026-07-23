# Chapter 5.4 — Quick Commerce (Retail Vertical)

*(Business model in Chapter 2.3; full operational deep-dive in Part VI/VII. This chapter applies the vertical template.)*

## 5.4.1 Business Overview

Quick commerce (Q-commerce) retailers sell a curated catalog of grocery, convenience, electronics accessories, and pharmacy items via 10–30 minute delivery from hyperlocal dark stores.

## 5.4.2 Industry Challenges

Extremely thin delivery-cost margins, dark store real estate/labor cost scaling with density (not just volume), demand volatility by hour/weather, and rider availability/routing at peak times.

## 5.4.3 Business Workflow

See Chapter 2.3.4 sequence diagram — order → nearest dark store routing → pick (target <3 min) → pack → rider dispatch → delivery.

## 5.4.4 Customer Journey

App opened with intent already high (replacing "I need milk now" with a tap) — minimal browsing, heavy reliance on reorder/favorites, real-time rider tracking is a core trust/engagement feature (map view, ETA countdown).

## 5.4.5 Merchant Journey

Dark store managers focus on hourly demand micro-forecasting, picker productivity (items picked per minute), and rider fleet utilization; category managers curate the tight 2,000–5,000 SKU catalog for maximum velocity per square foot.

## 5.4.6 Order Flow

Order → dark store selection by geofence + stock availability → picker assignment (via handheld device) → rider assignment (often algorithmic, balancing proximity and current load) → delivery confirmation (OTP or photo proof).

## 5.4.7 Inventory Flow

Real-time, per-dark-store inventory (not pooled regionally) since delivery radius constrains fulfillment to a single specific dark store per order — see Chapter 7.1 for full dark store operations detail.

## 5.4.8 Pricing, Tax, Discount, Shipping, Returns

Small basket surcharges/delivery fees below a minimum order value; surge pricing during peak demand; near-instant refund for missing/damaged items (no formal "return" — customer keeps or discards low-value items rather than shipping back).

## 5.4.9 Integrations

Real-time mapping/routing (Google Maps Platform, Mapbox), rider fleet management, hyperlocal demand forecasting ML services, payment (UPI-heavy in India for speed).

## 5.4.10 Recommended Platform(s)

Mostly custom-built platforms (Blinkit, Zepto, Getir-style) due to the specialized real-time routing/inventory needs; smaller players may adapt Shopify + custom dark-store inventory middleware for an MVP.

## 5.4.11 Scaling Strategy

Dark store network densification (more, smaller nodes rather than fewer large ones) as the primary growth lever, category expansion within SKU constraints, private-label margin improvement.

## 5.4.12 Security

Real-time location data (customer + rider) requires careful privacy handling; payment fraud monitoring given high transaction velocity.

## 5.4.13 Analytics & KPIs

Order-to-delivery time, order density per dark store per hour, picker productivity, rider utilization rate, cost-per-delivery vs. AOV.

## 5.4.14 Case Study

See Chapter 20.3 (combined with Grocery).

## 5.4.15 Architecture

See Chapter 7.1's dark store operations architecture diagram (Part VI/VII).

## 5.4.16 Required Modules

Real-time geofenced inventory, order routing engine, rider dispatch/tracking, hyperlocal demand forecasting.

## 5.4.17 Sample Store Walkthrough

App home with "delivery in 12 minutes" banner → curated category grid → product page with minimal description (speed over content) → cart → one-tap checkout with saved payment → live rider tracking map.

## 5.4.18 Testing Strategy

Load test for lunch/evening demand spikes, geofence boundary accuracy testing, rider assignment fairness/efficiency testing, real-time inventory consistency testing across concurrent orders at the same dark store.

## 5.4.19 Chapter Summary

- Quick commerce is grocery/convenience retail re-architected around dark-store density and sub-30-minute delivery.
- Per-dark-store (not pooled) real-time inventory is a defining technical requirement.
- Unit economics hinge on order density and delivery cost control more than product margin.

## 5.4.20 Interview Questions

1. Why can't quick commerce use pooled regional inventory the way traditional e-commerce does?
2. What operational metric would you optimize first to improve unit economics: order density, basket size, or delivery cost per order? Justify your answer.

## 5.4.21 Hands-On Exercise

> 🧪 **Try It Yourself** — Given a dark store's average order value, delivery cost per order, and product margin %, calculate the minimum order density (orders/hour) needed to break even on delivery cost alone.

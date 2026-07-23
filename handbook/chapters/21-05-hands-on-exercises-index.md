# Chapter 21.5 — Hands-On Exercises Index

Every chapter includes at least one hands-on exercise. This index groups them by skill area so readers can practice a specific competency across multiple contexts without reading linearly.

## 21.5.1 Database & Schema Design Exercises

- Design a catalog schema supporting both simple and configurable products (Ch. 4.1)
- Design a reorder point formula given sales velocity and lead time (Ch. 4.2)
- Design a database schema for date-range rental booking with overlap prevention (Ch. 5.14, 20.14)
- Design fitment data schema for fast vehicle-compatibility queries (Ch. 5.10, 20.11)
- Design a batch/lot-tracked inventory schema supporting FEFO queries (Ch. 5.2)
- Design a schema extension adding serial-number-level tracking to standard inventory (Ch. 5.5, 20.4)
- Design a Work/Edition catalog schema separating shared content from format-specific fulfillment (Ch. 5.15, 20.7)
- Design a provider-availability schema supporting skill-based, conflict-free service bookings (Ch. 5.18)

## 21.5.2 Algorithm & Logic Design Exercises

- Design an idempotency key scheme preventing duplicate order creation (Ch. 4.4)
- Design discount stacking policy covering at least 4 combination scenarios (Ch. 4.3)
- Design a dunning retry schedule balancing recovery rate against customer goodwill (Ch. 4.7, 5.13, 20.13)
- Design a routing algorithm selecting the optimal fulfillment node under distance/cost/inventory constraints (Ch. 6.3)
- Design an order-routing decision tree for quick commerce covering fallback to neighboring dark stores (Ch. 7.1)
- Design a fraud-scoring rule set with auto-approve/review/decline thresholds (Ch. 18.1, 20.4)
- Design a markdown cadence schedule and calculate blended gross margin (Ch. 5.1)
- Calculate minimum order density needed for delivery-cost breakeven in quick commerce (Ch. 5.4)

## 21.5.3 API & Integration Design Exercises

- Write a webhook receiver verifying HMAC signatures with idempotent processing (Ch. 9.5, 21.3)
- Design the normalized internal order schema unifying Amazon, Flipkart, and WhatsApp order formats (Ch. 6.2)
- Design the field mapping between a Shopify order object and a generic ERP Sales Order schema (Ch. 15.1)
- Design a Metaobject + Metafield reference schema for reusable size-guide content (Ch. 9.7)
- Map a Shopify catalog to the ONDC `on_search` schema (Ch. 11.1)

## 21.5.4 Security & Compliance Exercises

- Design a permission matrix (roles × resources × actions) with explicit exclusions per role (Ch. 4.6)
- Design a data map template across commerce/CRM/ERP/marketing systems for GDPR/DPDP deletion requests (Ch. 18.1)
- Design the order state machine gating Rx fulfillment on pharmacist approval (Ch. 5.9, 20.10)
- Design a return-authentication workflow preventing switch fraud on high-value returns (Ch. 5.7, 20.12)

## 21.5.5 Testing & QA Exercises

- Write a Playwright/Selenium test outline for concurrent last-unit checkout (Ch. 4.2, 19.1)
- Design a load-testing plan for a flash-sale/Launchpad event (Ch. 9.8, 19.1)
- Design a monitoring dashboard spec for an at-risk quick-commerce order approaching its SLA (Ch. 7.1)

## 21.5.6 Business & Financial Modeling Exercises

- Calculate correct refund amount for a partial return with order-level discount and shipping (Ch. 4.5)
- Calculate the margin impact of a 3% vs. 1% shrinkage/wastage rate in grocery (Ch. 5.2)
- Design a payout scheduling policy balancing seller cash flow against clawback risk (Ch. 8.2, 20.8)
- Design a credit risk scoring model for auto-approving Net 30 terms (Ch. 5.12, 20.9)
- Recommend a platform for three hypothetical businesses using at least 3 comparison dimensions (Ch. 10.1)

## 21.5.7 Architecture & Systems Design Exercises

- Design an event schema for `inventory.updated` propagating to multiple channel consumers (Ch. 6.1, 17.1, 20.15)
- Design a phased rollout plan for migrating a multi-store retailer to full unified commerce (Ch. 20.15)
- Design the sub-order data model for a multi-seller marketplace cart with unified buyer-facing order history (Ch. 5.11, 20.8)
- Design the virtual-brand allocation logic for a new cloud kitchen location (Ch. 20.2)

## 21.5.8 How to Use This Index

Work through exercises in a skill area sequentially for progressive difficulty, or pick exercises from a specific case-study chapter (Part XX) for an integrated, multi-skill challenge combining schema design, business logic, and architecture in one scenario.

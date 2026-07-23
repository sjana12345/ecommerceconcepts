# Chapter 1.5 — Customer Journey & Merchant Journey

Every chapter in Part V analyzes both journeys for a specific industry. This chapter establishes the generic templates.

## 1.5.1 The Generic Customer Journey

```mermaid
flowchart LR
    A[Awareness] --> B[Discovery/Search]
    B --> C[Consideration -\nProduct Page, Reviews]
    C --> D[Cart]
    D --> E[Checkout]
    E --> F[Payment]
    F --> G[Order Confirmation]
    G --> H[Fulfillment/Shipping]
    H --> I[Delivery]
    I --> J{Satisfied?}
    J -->|Yes| K[Retention / Repeat Purchase]
    J -->|No| L[Return / Refund / Support]
    K --> M[Loyalty / Advocacy]
```

| Stage | Customer Question | System Touchpoints |
|---|---|---|
| Awareness | "Does this exist?" | Ads, SEO, social, marketplace listing |
| Discovery | "Where do I find it?" | Search, category navigation, filters |
| Consideration | "Is this right for me?" | PDP (Product Detail Page), reviews, recommendations, comparison |
| Cart | "Am I ready to commit?" | Cart page, saved items, price/stock validation |
| Checkout | "How do I pay & receive it?" | Address, shipping method, payment method |
| Payment | "Is this transaction safe?" | Payment gateway, 3DS/OTP, trust badges |
| Confirmation | "Did it work?" | Order confirmation page/email/SMS |
| Fulfillment | "Where is my order?" | Order tracking, notifications |
| Post-purchase | "What if something's wrong?" | Returns, support, ticketing |
| Retention | "Why come back?" | Loyalty, personalized offers, re-engagement marketing |

## 1.5.2 The Generic Merchant Journey

```mermaid
flowchart LR
    A[Business Registration] --> B[Platform Selection]
    B --> C[Store Setup - Catalog, Payments, Shipping]
    C --> D[Go Live]
    D --> E[Marketing & Customer Acquisition]
    E --> F[Order Processing & Fulfillment]
    F --> G[Customer Service & Returns]
    G --> H[Analytics & Optimization]
    H --> I[Scaling - New Channels, Markets, SKUs]
    I --> E
```

| Stage | Merchant Question | System Touchpoints |
|---|---|---|
| Platform Selection | "What platform fits my business model, budget, and growth plan?" | Platform comparison (Part IX, X) |
| Store Setup | "How do I configure catalog, payments, tax, shipping?" | Admin/back-office configuration |
| Go Live | "Is everything tested and compliant?" | QA, legal/compliance checks |
| Marketing | "How do I acquire customers profitably?" | CRM, marketing automation, ad integrations |
| Order Processing | "How do I fulfill reliably at scale?" | OMS, WMS, 3PL integration |
| Customer Service | "How do I resolve issues without eroding margin?" | Support ticketing, returns workflows |
| Analytics | "What's working? What isn't?" | Dashboards, cohort analysis, KPI tracking |
| Scaling | "How do I grow without breaking operations?" | Multi-warehouse, new channels, internationalization |

## 1.5.3 Mapping Journeys to Modules

Every stage of both journeys maps to one or more business modules covered in Part IV:

| Journey Stage | Primary Module(s) (Part IV reference) |
|---|---|
| Discovery/Search | Catalog, AI Search (4.1, 4.8) |
| Cart/Checkout | Cart, Checkout (4.4) |
| Payment | Payment (4.5) |
| Fulfillment | Inventory, Warehouse, Shipping (4.2, 4.5) |
| Returns | Returns, Refunds, Exchange (4.5) |
| Retention | Loyalty, CRM, Marketing (4.7, 4.10) |
| Merchant Setup | Admin, Role Management (4.6) |
| Merchant Analytics | Analytics, CRM (4.10) |

## 1.5.4 Chapter Summary

- Every industry and case study chapter in this book instantiates these two generic journeys with industry-specific detail.
- Journeys are not just UX artifacts — each stage maps directly to a system module, which is how business requirements translate into architecture.

## 1.5.5 Interview Questions

1. Walk through the customer journey for an unfamiliar industry (e.g., B2B industrial supplies) and identify which generic stages look different from D2C fashion.
2. What merchant journey stage is most commonly under-invested in by early-stage founders, and what breaks as a result?

## 1.5.6 Hands-On Exercise

> 🧪 **Try It Yourself** — Complete an actual purchase (or as far as checkout, without paying) on three different platforms (e.g., a Shopify store, a marketplace, and a quick commerce app). Note where the customer journey diverges from the generic template above.

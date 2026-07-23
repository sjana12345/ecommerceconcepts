# Chapter 2.2 — Marketplace, Aggregator & Inventory Models

## 2.2.1 Marketplace Model

Already introduced in Chapter 1.2; here we detail the operational and architectural mechanics.

**Operational flow:**
```mermaid
flowchart TD
    A[Seller Onboarding & KYC] --> B[Catalog Listing]
    B --> C[Product Approval/Moderation]
    C --> D[Live on Marketplace]
    D --> E[Customer Places Order]
    E --> F[Order Routed to Seller]
    F --> G[Seller Fulfills / Marketplace Fulfills]
    G --> H[Delivery]
    H --> I[Commission Deducted]
    I --> J[Seller Payout - T+N days]
```

- **Advantages:** Scales catalog breadth without owning inventory; network effects (more sellers → more selection → more buyers → more sellers).
- **Disadvantages:** Quality control challenges, complex settlement/tax (each seller may have different tax jurisdiction), trust/dispute overhead.
- **Suitable businesses:** Amazon/Flipkart-style general marketplaces, vertical marketplaces (Etsy for handmade, fashion resale platforms).
- **Revenue model:** Commission (take rate) per transaction, subscription/listing fees, advertising (sponsored listings).

## 2.2.2 Aggregator Model

An **aggregator** curates and resells (or facilitates ordering from) multiple third-party providers under one brand, often taking on more operational control than a pure marketplace (e.g., food delivery aggregators like Swiggy/Zomato control delivery logistics even though restaurants own the food product).

| Marketplace | Aggregator |
|---|---|
| Facilitates transaction; seller usually handles fulfillment | Often controls fulfillment/logistics directly |
| Seller brand is visible | Aggregator brand can dominate the experience |
| Example: Etsy, Amazon Marketplace | Example: Swiggy, Uber, Zomato, Ola |

## 2.2.3 Inventory Model (First-Party / Retail Model)

The classic model: the retailer buys inventory from suppliers/manufacturers and sells it under its own operational control, bearing inventory risk.

- **Advantages:** Full control over quality, pricing, and customer experience; ability to bundle/discount aggressively.
- **Disadvantages:** Capital tied up in inventory; demand forecasting risk (overstock/understock).
- **Suitable businesses:** Traditional D2C retail, private-label brands.

## 2.2.4 Hyperlocal Model

Fulfillment from a very local node (dark store, local kirana/partner store) serving a small delivery radius — the operational foundation of quick commerce (Chapter 2.3, Part VI).

## 2.2.5 Comparison Table

| Model | Inventory Ownership | Capital Intensity | Control Over CX | Scalability |
|---|---|---|---|---|
| Marketplace | Seller | Low (for platform) | Low–Medium | High (network effects) |
| Aggregator | Varies (often not owned) | Medium (owns logistics) | High (owns delivery experience) | Medium–High |
| Inventory (1P) | Retailer | High | High | Medium (capital-bound) |
| Hyperlocal | Retailer/dark store operator | Medium–High (many small nodes) | High | Medium (node-by-node scaling) |

## 2.2.6 Decision Framework

```mermaid
flowchart TD
    A{Do you want to own\ninventory risk?}
    A -->|No| B{Do you need to control\nfulfillment quality directly?}
    B -->|Yes| C[Aggregator model]
    B -->|No| D[Marketplace model]
    A -->|Yes| E{Delivery speed\nrequirement?}
    E -->|Sub-30 min| F[Hyperlocal/Quick Commerce]
    E -->|Standard 1-7 days| G[Traditional Inventory/1P model]
```

## 2.2.7 Chapter Summary

- Marketplace, aggregator, inventory (1P), and hyperlocal models differ primarily in inventory ownership and operational control, which cascades into capital intensity and CX control.
- Aggregators sit between pure marketplaces and 1P retail — they don't own product inventory but do own the delivery/fulfillment layer.
- The choice of model is a capital and control decision as much as a technology decision.

## 2.2.8 Interview Questions

1. Why do food delivery "aggregators" typically control logistics directly while product marketplaces (Amazon/Flipkart) usually don't?
2. What's the core capital trade-off between a 1P inventory model and a marketplace model?

## 2.2.9 Hands-On Exercise

> 🧪 **Try It Yourself** — Classify five apps on your phone (shopping/food/services) into marketplace, aggregator, 1P inventory, or hyperlocal. Justify each classification using evidence from the app (who ships it, who's named on the invoice, delivery time).

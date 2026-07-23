# Chapter 9.8 — Shopify Plus: B2B, Launchpad, Scripts (Legacy) & Bundles

## 9.8.1 Shopify Plus Overview

Shopify Plus is the enterprise tier, unlocking: Checkout Extensibility depth, Functions, Flow, unlimited staff accounts, multi-store **Organizations**, dedicated Merchant Success support, higher API rate limits, and native **B2B** capability — directly serving the enterprise store types from Chapter 3.1.5.

## 9.8.2 Shopify B2B

Native B2B functionality (Chapter 5.12's requirements implemented on-platform) — **Company** accounts with multiple **Locations** and **Contacts**, each with role-based ordering permissions, custom price lists, payment terms (Net 30/60), and quantity rules/MOQs — all on the same underlying storefront as the B2C business.

```mermaid
erDiagram
    COMPANY ||--o{ COMPANY_LOCATION : has
    COMPANY_LOCATION ||--o{ COMPANY_CONTACT : has
    COMPANY ||--|| PRICE_LIST : "assigned"
    COMPANY ||--|| PAYMENT_TERMS : "assigned"

    COMPANY {
        string name
        string external_id
    }
    COMPANY_CONTACT {
        string email
        string role
    }
```

### B2B Checkout Flow Distinctive Elements
- Buyer logs in as a **Company Contact**, sees company-specific catalog/pricing.
- Checkout supports **Net terms** (order placed, invoice due later) instead of immediate payment.
- Purchase Order (PO) number capture as a required checkout field.
- Quantity rules enforce MOQs and increment-of-case-size ordering.

## 9.8.3 Shopify Organizations (Multi-Store Enterprise Management)

For merchants running multiple stores (Chapter 3.1.3 — multi-brand), a Shopify Plus **Organization** provides centralized user/permission management, shared billing, and cross-store reporting from one control plane.

## 9.8.4 Launchpad

**Launchpad** automates time-boxed campaign events (flash sales, product drops) — scheduling automatic price changes, inventory publishing, and theme changes to go live/revert at precise times without manual merchant intervention at midnight.

```mermaid
flowchart TD
    A[Merchant Schedules Launchpad Event] --> B[Set Start Time - e.g. Midnight]
    B --> C[Configure Actions:\nPublish Sale Prices, Enable Products]
    C --> D[Event Triggers Automatically at Start Time]
    D --> E[Sale Runs]
    E --> F[Auto-Revert at End Time]
```

## 9.8.5 Scripts (Legacy) → Functions Migration

**Scripts** (Ruby-based checkout customization) were Shopify Plus's original checkout customization mechanism, now deprecated in favor of **Functions** (Chapter 9.5.1) as part of the Checkout Extensibility migration (Chapter 9.7.1). Merchants still on legacy Scripts must migrate to Functions/UI Extensions as Shopify sunsets the older `checkout.liquid`-based checkout entirely.

> 📝 **Note** — This migration (Scripts → Functions) is one of the most significant Shopify Plus platform transitions in recent years — any handbook reader auditing an existing Shopify Plus store should check whether it's still running legacy Scripts/checkout.liquid, as these have defined deprecation timelines.

## 9.8.6 Bundles

Native **Bundles** functionality lets merchants sell multiple products/variants as a single purchasable unit with combined inventory deduction — e.g., a "Starter Kit" that deducts inventory from each of its 3 component products upon sale, rather than requiring the merchant to maintain a separate bundle SKU with its own independent stock count.

```json
{
  "bundle": {
    "title": "Skincare Starter Kit",
    "components": [
      { "productVariantId": "gid://shopify/ProductVariant/1001", "quantity": 1 },
      { "productVariantId": "gid://shopify/ProductVariant/1002", "quantity": 1 },
      { "productVariantId": "gid://shopify/ProductVariant/1003", "quantity": 2 }
    ]
  }
}
```

## 9.8.7 Security Considerations

B2B Company/Contact access must be tightly scoped (Chapter 4.6.6) so one company's contacts cannot see another company's pricing/order history; Launchpad-scheduled actions should have a review/approval step to prevent accidental sitewide price changes going live unattended.

## 9.8.8 Scalability Considerations

Launchpad events are specifically designed to handle the traffic/inventory-update surge of flash sales reliably — merchants should still load-test high-demand Launchpad events (Chapter 18) given extreme concurrent-checkout risk (Chapter 5.19.7's inventory-hold concepts apply to flash sales too).

## 9.8.9 KPIs & Analytics

B2B self-service order share vs. sales-assisted, Net terms DSO (Days Sales Outstanding), Launchpad event conversion rate and inventory sell-through, Bundle attach rate vs. individual component purchases.

## 9.8.10 Testing Scenarios & Edge Cases

Bundle inventory deduction when one component is out of stock (should the bundle become unavailable, or partially substitute — a merchant policy decision requiring explicit system support); Launchpad event triggering with a misconfigured revert time (must not accidentally leave sale pricing live indefinitely); B2B quantity rule validation (rejecting orders not matching case-size increments).

## 9.8.11 Common Production Issues

> ⚠️ **Warning** — Merchants still running legacy Scripts/checkout.liquid risk a hard cutover disruption if they don't proactively migrate to Functions/Checkout Extensibility before Shopify's deprecation deadline — this should be an explicit audit item for any Shopify Plus health check.

## 9.8.12 Best Practices

- Proactively audit for legacy Scripts/checkout.liquid usage and migrate to Functions/UI Extensions ahead of deprecation deadlines.
- Use Bundles' native inventory-linked functionality rather than a manually-maintained separate bundle SKU to avoid stock-count drift.
- Load-test Launchpad flash-sale events at expected peak concurrency before go-live.

## 9.8.13 Chapter Summary

- Shopify Plus's B2B, Organizations, Launchpad, and Bundles features directly implement enterprise store-type and B2B commerce-model concepts (Chapters 3.1, 5.12) natively on-platform.
- The Scripts-to-Functions migration is a critical, time-sensitive platform transition for existing Plus merchants.
- Native Bundles avoid the inventory-drift risk of manually-maintained bundle SKUs.

## 9.8.14 Interview Questions

1. How does Shopify B2B's Company/Location/Contact model map to the multi-user approval hierarchy concepts from Chapter 5.12.6?
2. Why did Shopify deprecate Scripts in favor of Functions, and what risk does a merchant face if they haven't migrated?
3. What's the inventory-management advantage of native Bundles over a manually-created "bundle" product with its own separate stock count?

## 9.8.15 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a B2B quantity rule (e.g., "must order in multiples of 12, minimum 24") and describe how you'd validate and communicate this constraint to a buyer attempting to order 15 units.

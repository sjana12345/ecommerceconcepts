# Chapter 3.1 — Store Types

This chapter catalogs the structural "shapes" a commerce deployment can take — orthogonal to business model (Part II) and industry (Part V). A single business model (e.g., D2C) can be deployed as any of these store types.

## 3.1.1 Single Store

One storefront, one brand, one catalog, one set of operational settings. The default and simplest deployment — most Shopify SMB merchants start here.

## 3.1.2 Multi-Store

Multiple distinct storefronts (different domains/URLs) operated by the same company, often for different regions, brands, or channels, but sharing some backend infrastructure.

```mermaid
flowchart TB
    HQ[Shared Backend / ERP] --> S1[store-us.com]
    HQ --> S2[store-uk.com]
    HQ --> S3[b2b.store.com]
```

## 3.1.3 Multi-Brand

A parent company operates several distinct brands (each with its own identity/positioning), which may or may not share underlying product sourcing or infrastructure.

- **Architecture implication:** Each brand often needs its own storefront theme/domain, but can share catalog/inventory/ERP backend for efficiency (e.g., a fashion holding company running 4 brand websites off one Shopify Plus Organization with shared apps and a common OMS).

## 3.1.4 Multi-Vendor / Marketplace

Covered extensively in Chapter 2.2 and Part VII — many independent sellers list on shared infrastructure.

## 3.1.5 Enterprise Store

A large-scale deployment characterized by high SKU counts, high traffic, multiple integrations (ERP, CRM, PIM, tax engines), multiple regions/currencies, and dedicated platform tiers (Shopify Plus, Adobe Commerce, SAP Commerce, SFCC).

## 3.1.6 Franchise Store

Covered in Chapter 2.4 — centrally managed brand/catalog with distributed, independently operated outlets, each often needing localized inventory/pricing within a shared brand shell.

## 3.1.7 International Store

A store deployment explicitly designed to serve multiple countries with localized currency, language, tax, and often separate legal/warehousing operations (Chapter 2.6).

## 3.1.8 Country-Specific Store

A dedicated, standalone store instance for a single country/market — often used instead of one global "international store" when regulatory, catalog, or operational differences are too large to reconcile in a single instance (e.g., a brand runs entirely separate Shopify instances for India vs. UAE due to different product compliance and payment method requirements).

## 3.1.9 White-Label Store

A store platform built by one company but branded and resold under other companies' names — the underlying platform provider is invisible to the end customer. Common in B2B2C SaaS commerce platforms (e.g., a POS/e-commerce vendor whose resellers deploy branded storefronts for their own clients).

## 3.1.10 Headless Store

A store where the frontend presentation layer is decoupled from the commerce backend via APIs (Chapter 1.2.6) — orthogonal to all the above; any store type can be implemented headlessly.

## 3.1.11 Comparison Table

| Store Type | Defining Trait | Typical Platform Choice |
|---|---|---|
| Single Store | One brand, one catalog | Shopify, WooCommerce, BigCommerce |
| Multi-Store | Multiple storefronts, shared backend | Shopify (multiple stores + Matrixify/ERP sync), BigCommerce Multi-Storefront |
| Multi-Brand | Distinct brand identities | Shopify Plus Organization, Adobe Commerce multi-site |
| Multi-Vendor/Marketplace | Many independent sellers | CommerceTools, custom marketplace stack, Arcadier |
| Enterprise | High scale + deep integrations | Shopify Plus, SAP Commerce, SFCC, Adobe Commerce |
| Franchise | Centralized brand, distributed outlets | Shopify Plus + POS, Ginesys, Petpooja (F&B) |
| International | Multi-region/currency/tax | Shopify Markets, BigCommerce, SFCC |
| Country-Specific | Standalone per-market instance | Any platform, deployed per-market |
| White-Label | Reseller-branded | Custom/headless, Elastic Path, CommerceTools |
| Headless | Decoupled frontend/backend | Hydrogen, Medusa, Saleor, CommerceTools, Elastic Path |

## 3.1.12 Decision Tree

```mermaid
flowchart TD
    A{Multiple independent\nsellers?} -->|Yes| B[Multi-Vendor/Marketplace]
    A -->|No| C{Multiple distinct\nbrands?}
    C -->|Yes| D[Multi-Brand]
    C -->|No| E{Multiple regions with\nsignificant local differences?}
    E -->|Yes, reconcilable in one platform| F[International/Multi-Store]
    E -->|Yes, too different| G[Country-Specific Instances]
    E -->|No| H{Franchised outlet model?}
    H -->|Yes| I[Franchise Store]
    H -->|No| J{Reselling the platform\nunder others' brands?}
    J -->|Yes| K[White-Label]
    J -->|No| L[Single Store]
```

## 3.1.13 Chapter Summary

- Store type is an orthogonal dimension to business model and industry — it describes the *shape* of the deployment, not what's sold or how it's sold.
- Enterprise, franchise, and multi-brand deployments all share the challenge of balancing centralized control with localized flexibility.
- Headless capability is available across nearly all store types as an implementation choice, not a store type itself.

## 3.1.14 Interview Questions

1. What's the architectural difference between a "multi-store" and a "multi-brand" deployment, and when would a company need both simultaneously?
2. Why might a global brand choose completely separate country-specific store instances instead of one international store with localization?

## 3.1.15 Hands-On Exercise

> 🧪 **Try It Yourself** — Identify a company operating a multi-brand portfolio (e.g., a fashion or FMCG conglomerate). Visit each brand's website and note shared infrastructure clues (same checkout provider, same shipping partner disclosed at checkout, similar site structure) that suggest a shared backend.

# Chapter 9.3 — Shopify: Discounts, Shipping & Apps

## 9.3.1 Discounts in Shopify

Shopify supports both **code-based** and **automatic** discounts (Chapter 4.3), plus Shopify Plus **Discount Functions** enabling fully custom discount logic beyond the native UI's rule builder (e.g., "buy 3 from Collection A, get the cheapest item free" — a combination not expressible in the standard discount UI).

```javascript
// Simplified Shopify Function (Rust/WASM in production; conceptual JS shown for clarity)
export function run(input) {
  const cart = input.cart;
  const eligibleLines = cart.lines.filter(l => l.merchandise.product.hasTag("summer"));
  if (eligibleLines.length >= 3) {
    return {
      discounts: [{
        targets: [{ productVariant: { id: eligibleLines[0].merchandise.id } }],
        value: { percentage: { value: 100 } }
      }]
    };
  }
  return { discounts: [] };
}
```

## 9.3.2 Discount Combination Rules

Shopify groups discounts into three classes that can be configured to combine or not: **Product discounts**, **Order discounts**, **Shipping discounts** — directly implementing the stacking-rule concept from Chapter 4.3.8.

## 9.3.3 Shipping Configuration

- **Shipping zones/rates** — manual flat/weight/price-based rates per zone.
- **Carrier-calculated shipping** — real-time rate quotes from carriers (Shopify Shipping, or third-party via Carrier API — Part XIV).
- **Shopify Shipping** — native label purchasing at negotiated carrier rates (available in supported countries).

```graphql
query {
  shop {
    shippingZones: deliveryProfiles(first: 5) {
      edges {
        node {
          name
          profileLocationGroups {
            locationGroupZones(first: 10) {
              edges { node { zone { name } } }
            }
          }
        }
      }
    }
  }
}
```

## 9.3.4 The Shopify App Ecosystem

Apps extend Shopify's core functionality without custom development — spanning marketing (Klaviyo), subscriptions (Recharge), reviews (Judge.me), inventory/PIM (Shopify's own or third-party), and more. Apps integrate via:

| Integration Surface | Purpose |
|---|---|
| Admin API (REST/GraphQL) | Read/write store data |
| Webhooks | React to store events in real time |
| App Bridge | Embed app UI within Shopify Admin |
| Theme App Extensions | Inject app UI blocks into storefront themes without theme code edits |
| Checkout UI Extensions | Add app UI to Checkout Extensibility surfaces (Chapter 9.7) |

## 9.3.5 App Architecture Pattern

```mermaid
flowchart TB
    MERCH[Merchant Installs App] --> OAUTH[OAuth Authorization]
    OAUTH --> APP[App Backend]
    APP --> ADMIN[Admin API - Read/Write Store Data]
    STORE[Shopify Store Events] -->|Webhooks| APP
    APP --> UI[Embedded Admin UI / Theme Extension]
```

## 9.3.6 Security Considerations

Apps request OAuth scopes (Chapter 4.6/Chapter 17) — merchants should audit installed apps' permission scopes periodically; webhook payloads must be HMAC-signature-verified to prevent spoofed events (Chapter 6.2.7).

## 9.3.7 Scalability Considerations

High app-install-count stores should monitor cumulative API rate-limit consumption across apps (Shopify uses a "leaky bucket" rate limit model per API client) since one poorly-optimized app can throttle others' API calls indirectly through shared store-level limits in some API contexts.

## 9.3.8 KPIs & Analytics

Discount redemption rate and margin impact (Chapter 4.3.10), shipping cost accuracy (quoted vs. actual carrier cost), app performance impact on storefront page speed (Theme App Extensions can materially affect Core Web Vitals if poorly built).

## 9.3.9 Testing Scenarios & Edge Cases

Discount Function conflicting with a native automatic discount (combination rule testing); carrier-calculated shipping rate API timeout at checkout (must have a fallback flat rate, not block checkout); app webhook delivery failure/retry handling.

## 9.3.10 Common Production Issues

> ⚠️ **Warning** — Poorly optimized Theme App Extensions (heavy JS injected by installed apps) are a common, hard-to-diagnose cause of storefront slowdowns — audit installed apps' storefront performance impact regularly using Shopify's theme performance reports.

## 9.3.11 Best Practices

- Use Shopify Functions for discount logic that exceeds the native rule builder's capability rather than building an entirely custom checkout.
- Audit installed app OAuth scopes and storefront performance impact quarterly.
- Always provide a shipping rate fallback in case carrier-calculated rate APIs are slow/unavailable at checkout.

## 9.3.12 Chapter Summary

- Shopify Functions extend native discount/shipping/checkout logic for Plus merchants beyond the standard rule builder.
- The app ecosystem extends Shopify via Admin API, webhooks, and UI extension surfaces — each carrying its own security and performance considerations.
- App-induced storefront slowdowns and shipping-rate-API timeouts are common, testable production risks.

## 9.3.13 Interview Questions

1. When would you use a Shopify Function instead of the native discount rule builder?
2. What OAuth scopes would a review-collection app need, and why should merchants audit installed app permissions periodically?
3. How should checkout handle a carrier-calculated shipping rate API timeout?

## 9.3.14 Hands-On Exercise

> 🧪 **Try It Yourself** — Design (in pseudocode) a Shopify Function implementing "buy 2 get 1 free" limited to a specific product tag, specifying exactly which line item receives the discount when more than 3 eligible items are in the cart.

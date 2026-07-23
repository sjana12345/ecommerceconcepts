# Chapter 9.2 — Shopify: Markets, Payments, Checkout & POS

## 9.2.1 Shopify Markets

**Shopify Markets** manages multi-region/multi-currency selling from a single store instance — grouping countries into "markets" each with their own currency, domain/subfolder strategy, pricing rules, and duty/tax settings (Chapter 2.6's international commerce patterns implemented natively).

```mermaid
flowchart TB
    STORE[Single Shopify Store] --> M1[Market: North America\nUSD, .com domain]
    STORE --> M2[Market: European Union\nEUR, /eu subfolder]
    STORE --> M3[Market: India\nINR, .in domain]
```

## 9.2.2 Shopify Payments

Shopify's native payment processing (built on Stripe infrastructure) reduces PCI scope for merchants and avoids third-party gateway fees. Supports major cards, Shop Pay (accelerated/saved checkout), and region-specific methods.

### Transaction Flow
```mermaid
sequenceDiagram
    participant C as Customer
    participant CO as Shopify Checkout
    participant SP as Shopify Payments
    participant Bank as Issuing Bank

    C->>CO: Enters payment details
    CO->>SP: Tokenize + authorize
    SP->>Bank: Authorization request
    Bank-->>SP: Approved
    SP-->>CO: Payment authorized
    CO-->>C: Order confirmed
```

## 9.2.3 Third-Party Payment Gateways

Where Shopify Payments isn't available (certain countries/business types) or a merchant needs a specific processor, Shopify supports 100+ third-party gateways (Razorpay, PayU, Cashfree for India — Part XIII) via the Payments API framework.

## 9.2.4 Checkout Architecture

Standard Shopify Checkout is a highly optimized, Shopify-hosted checkout page; **Checkout Extensibility** (Chapter 9.7) allows Shopify Plus merchants to customize checkout via Functions/UI Extensions without ejecting from Shopify's optimized, PCI-compliant checkout core.

## 9.2.5 Shopify POS

Shopify POS unifies in-store and online operations (Chapter 6.1) — shared catalog, shared customer profiles, shared inventory across POS and online channels in real time.

```mermaid
flowchart LR
    POS[Shopify POS - In Store] --> CORE[Shopify Core Platform]
    WEB[Online Store] --> CORE
    CORE --> INV[Unified Inventory]
    CORE --> CUST[Unified Customer Profiles]
    CORE --> ORD[Unified Order History]
```

POS supports: barcode scanning, split tender payments, local delivery/pickup order creation, staff PIN-based access control (Chapter 4.6), and offline mode with local transaction queuing during connectivity loss (synced upon reconnection — Chapter 6.1.7's split-brain risk applies here and Shopify POS's offline mode is designed to minimize it).

## 9.2.6 API Example — Creating a Draft Order (B2B/Custom Checkout Scenario)

```graphql
mutation draftOrderCreate($input: DraftOrderInput!) {
  draftOrderCreate(input: $input) {
    draftOrder { id invoiceUrl totalPrice }
    userErrors { field message }
  }
}
```

```json
{
  "input": {
    "lineItems": [{ "variantId": "gid://shopify/ProductVariant/44551122", "quantity": 5 }],
    "customerId": "gid://shopify/Customer/998877",
    "useCustomerDefaultAddress": true
  }
}
```

## 9.2.7 Security Considerations

Shopify Payments handles PCI DSS Level 1 compliance at the platform level, significantly reducing merchant compliance burden (Chapter 17); custom checkout extensions (Functions/UI Extensions) must still avoid handling raw card data directly.

## 9.2.8 Scalability Considerations

Shopify's checkout infrastructure is built to handle extreme traffic bursts (flash sales, Black Friday) natively — a major reason enterprise merchants choose Shopify Plus over self-hosted checkout solutions; merchants should still load-test custom checkout UI Extensions (Chapter 18).

## 9.2.9 KPIs & Analytics

Checkout conversion rate, payment method mix, POS vs. online revenue split, Markets-level conversion rate by region.

## 9.2.10 Testing Scenarios & Edge Cases

Currency conversion rounding edge cases in Markets; POS offline transaction sync conflicts (Chapter 6.1.11); split-tender payment (part gift card, part card) reconciliation.

## 9.2.11 Common Production Issues

> ⚠️ **Warning** — Merchants enabling a new Market without correctly configuring duty/tax settings for that region can expose themselves to under/over-charging customers on landed cost — always test a full checkout in each new market before launch.

## 9.2.12 Best Practices

- Use Shopify Payments where available to minimize PCI scope and gateway complexity.
- Test POS offline mode behavior explicitly before relying on it in low-connectivity retail environments.
- Validate Markets tax/duty configuration per region before launch, not just currency/language.

## 9.2.13 Chapter Summary

- Shopify Markets, Payments, Checkout, and POS together implement this book's omnichannel and international commerce concepts (Chapters 2.6, 6.1) as native platform capabilities.
- Shopify Payments reduces PCI compliance burden significantly compared to third-party gateway integration.
- POS offline mode requires careful testing given the split-brain inventory risk discussed in Chapter 6.1.11.

## 9.2.14 Interview Questions

1. How does Shopify Markets implement the multi-currency/multi-region concepts from Chapter 2.6 at a platform level?
2. What's the PCI compliance advantage of using Shopify Payments over a third-party gateway?
3. How does Shopify POS's offline mode mitigate (but not eliminate) the "split-brain inventory" risk from Chapter 6.1.11?

## 9.2.15 Hands-On Exercise

> 🧪 **Try It Yourself** — In a Shopify development store, configure a second Market (different currency/region) and walk through checkout as a simulated customer from that region, noting what changes (currency display, available payment methods, duty/tax display).

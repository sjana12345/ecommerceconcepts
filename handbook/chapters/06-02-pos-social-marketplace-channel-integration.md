# Chapter 6.2 — Channel Integration: POS, Social, Marketplaces & ONDC

## 6.2.1 Channel Integration Overview

Each external channel (social platform, marketplace, government network like ONDC) requires its own integration adapter translating between the retailer's internal commerce data model and the channel's specific API/schema.

```mermaid
flowchart LR
    CORE[Internal Commerce Core] --> ADPT1[WhatsApp Adapter]
    CORE --> ADPT2[Instagram/Facebook Adapter]
    CORE --> ADPT3[Amazon Adapter]
    CORE --> ADPT4[Flipkart Adapter]
    CORE --> ADPT5[ONDC Adapter]
    ADPT1 --> WA[WhatsApp Business API]
    ADPT2 --> META[Meta Commerce Platform]
    ADPT3 --> AMZ[Amazon Marketplace API]
    ADPT4 --> FK[Flipkart Seller API]
    ADPT5 --> ONDC[ONDC Network - Beckn Protocol]
```

## 6.2.2 WhatsApp Integration

Catalog sync via WhatsApp Business API's product catalog, conversational order-taking (Chapter 2.7.2), and payment via UPI deep-links or WhatsApp Pay where available.

## 6.2.3 Instagram & Facebook (Meta Commerce)

Product catalog feed (XML/CSV or API-based) synced to Meta Commerce Manager, enabling product tagging in posts/reels/stories; checkout can be native (in-app) or redirect to the brand's site depending on region/eligibility.

## 6.2.4 Amazon & Flipkart Marketplace Integration

```mermaid
sequenceDiagram
    participant Seller as Seller's Commerce Platform
    participant MW as Marketplace Middleware
    participant AMZ as Amazon MWS/SP-API

    Seller->>MW: Product catalog update
    MW->>AMZ: Push listing (mapped to Amazon category/attributes)
    AMZ-->>MW: Listing confirmation
    AMZ->>MW: New order webhook
    MW->>Seller: Create order in internal OMS
    Seller->>MW: Fulfillment update (tracking number)
    MW->>AMZ: Push fulfillment status
```

Key integration challenges: category/attribute mapping (the seller's internal product taxonomy rarely matches the marketplace's required taxonomy exactly), inventory sync frequency (Chapter 6.1.4), and marketplace-specific compliance (packaging, labeling requirements).

## 6.2.5 ONDC Integration (Preview — Full Detail Part XI)

ONDC (Open Network for Digital Commerce) is a government-backed, protocol-based (not platform-based) network standardizing buyer-seller app interoperability in India — a seller integrates once via a Seller App/Network Participant and becomes discoverable across any compliant Buyer App. Full treatment in Part XI.

## 6.2.6 Database Design — Channel Mapping

```sql
CREATE TABLE channel_listings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID REFERENCES products(id),
    channel VARCHAR(30), -- 'amazon', 'flipkart', 'whatsapp', 'ondc'
    external_id VARCHAR(100), -- ASIN, FSN, ONDC item ID, etc.
    channel_category VARCHAR(255),
    sync_status VARCHAR(20), -- synced, pending, error
    last_synced_at TIMESTAMPTZ
);

CREATE TABLE channel_orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders(id),
    channel VARCHAR(30),
    external_order_id VARCHAR(100),
    channel_commission DECIMAL(12,2)
);
```

## 6.2.7 Security Considerations

Secure API credential management per channel (each with different auth mechanisms — OAuth for Meta, API keys for Amazon SP-API, signed requests for ONDC); validate inbound webhook signatures from every channel to prevent spoofed order injection.

## 6.2.8 Scalability Considerations

Channel adapters should be independently deployable/scalable microservices (Chapter 16) so a traffic spike or API slowdown on one channel (e.g., Amazon during a sale event) doesn't impact others.

## 6.2.9 KPIs & Analytics

Per-channel revenue contribution, per-channel commission/take-rate cost, catalog sync success rate per channel, per-channel order fulfillment SLA compliance.

## 6.2.10 Testing Scenarios & Edge Cases

Product rejected by a marketplace due to category/attribute mismatch (must surface a clear error to the merchant, not fail silently); duplicate order webhook delivery from a channel (must be idempotently handled); channel-specific tax/commission calculation differences.

## 6.2.11 Common Production Issues

> ⚠️ **Warning** — Category mapping drift: a marketplace periodically updates its required category taxonomy/attributes, silently breaking previously-working catalog sync until a merchant notices unexplained listing rejections. Monitor sync error rates per channel proactively.

## 6.2.12 Best Practices

- Build each channel integration as an independently versioned, independently deployable adapter.
- Maintain a per-channel sync health dashboard visible to operations teams.
- Normalize all inbound channel orders into one internal order schema immediately at ingestion, rather than carrying channel-specific formats deep into the OMS.

## 6.2.13 Chapter Summary

- Each external channel (WhatsApp, social, marketplaces, ONDC) needs a dedicated adapter translating between internal and channel-specific data models.
- Category/attribute mapping drift and webhook idempotency are the most common integration failure points.
- ONDC represents a fundamentally different, protocol-based integration model compared to platform-specific marketplace APIs — detailed fully in Part XI.

## 6.2.14 Interview Questions

1. Why should channel-specific order formats be normalized into one internal schema immediately at ingestion rather than carried through the OMS?
2. What monitoring would you put in place to catch marketplace category/attribute mapping drift before it causes silent listing failures?
3. How does ONDC's protocol-based integration model fundamentally differ from integrating with a single marketplace like Amazon?

## 6.2.15 Hands-On Exercise

> 🧪 **Try It Yourself** — Design the normalized internal order schema that could represent orders arriving from Amazon, Flipkart, and WhatsApp, each with different native field names/structures, showing the mapping for at least 6 fields (order ID, customer, line items, shipping address, payment status, total).

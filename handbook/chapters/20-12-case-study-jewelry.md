# Chapter 20.12 — Case Study: Jewelry Brand

## 20.12.1 Business Requirements

**"LumiereGems"** sells fine jewelry with heavy customization (metal, stone, size, engraving), requiring live commodity pricing, certification tracking, insured shipping, and return-authentication to prevent switch fraud.

## 20.12.2 Functional Modules

Product configurator (Chapter 5.7), live commodity pricing engine, certification/serial tracking, insured shipping integration, return authentication workflow.

## 20.12.3 Architecture Diagram

```mermaid
flowchart TB
    WEB[Storefront + Configurator] --> PRICE[Live Gold/Silver Price Feed]
    WEB --> ORD[Order Service]
    ORD --> MFG[Custom Manufacturing/Engraving Queue]
    ORD --> CERT[Certification/Serial Tracking]
    ORD --> SHIP[Insured Logistics]
    RETURN[Return Request] --> AUTH[Authentication/Serial Verification]
    AUTH --> REFUND[Refund Processing]
```

## 20.12.4 Database Design

```sql
CREATE TABLE commodity_prices (
    metal VARCHAR(20), -- gold, silver, platinum
    price_per_gram DECIMAL(10,2),
    updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE jewelry_configurations (
    order_line_item_id UUID REFERENCES order_line_items(id),
    metal_type VARCHAR(20),
    metal_weight_grams DECIMAL(6,2),
    stone_type VARCHAR(50),
    ring_size VARCHAR(10),
    engraving_text VARCHAR(100)
);

CREATE TABLE certificates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    unit_serial VARCHAR(50) UNIQUE,
    order_line_item_id UUID REFERENCES order_line_items(id),
    certificate_number VARCHAR(50),
    issued_at TIMESTAMPTZ
);
```

## 20.12.5 API Flow — Live Price Calculation at Configuration

```mermaid
sequenceDiagram
    participant C as Customer
    participant CFG as Configurator
    participant PRICE as Commodity Price Service
    participant CART as Cart

    C->>CFG: Selects 18k gold, 5g, size 7, engraving "Forever"
    CFG->>PRICE: Fetch current gold rate/gram
    PRICE-->>CFG: $68.50/gram (cached, 15-min refresh)
    CFG->>CFG: price = (5 * 68.50) + making_charges + stone_cost
    CFG-->>C: Live total: $412.50
    C->>CART: Add to cart (price locked for cart session TTL)
```

> 💡 **Tip** — Commodity price is cached with a short refresh interval (e.g., 15 minutes) rather than fetched on every request, but the cart should lock the price at add-to-cart time for a defined session window to avoid mid-checkout price changes confusing the customer (balancing pricing accuracy against UX stability).

## 20.12.6 Customer / Admin / Seller Journey

**Customer:** Configures metal/stone/size/engraving with live price updates → checkout with insured shipping → receives item with certificate → registers warranty.
**Admin:** Monitors commodity price feed health, manages manufacturing/engraving queue, reviews return authentication requests.
**Customer Support:** Handles return authentication by verifying serial number against the original certificate before approving refund.

## 20.12.7 Warehouse / Inventory / Payment / Shipping / Return Flow

Made-to-order items enter a manufacturing/engraving queue (no traditional inventory); in-stock items are individually serialized; shipping is insured with signature + ID verification; returns require serial-number/certificate verification before refund is issued to prevent switch fraud (Chapter 5.7.8).

## 20.12.8 Technology Stack

Shopify Plus with a custom product configurator app, a live commodity price feed API integration, insured logistics carrier integration, a certification database linked to serial numbers.

## 20.12.9 Scalability Strategy

Expand virtual consultation/live-chat sales capability for high-value custom orders (Chapter 5.7.11); build robust authentication-on-return processes as volume grows; introduce financing/EMI options for high-value pieces.

## 20.12.10 Security

Strong fraud detection for high-value orders (Chapter 18.1.6); secure certificate/serial number data; return authentication as a dedicated anti-fraud control (Chapter 5.7.19).

## 20.12.11 Monitoring

AOV and configuration completion rate, return authentication failure rate (potential fraud signal), price-feed-driven margin variance tracking.

## 20.12.12 Estimated Cost Profile

Insured shipping premium, commodity price feed API licensing, manufacturing/engraving partner cost, certification/grading service fees.

## 20.12.13 Risks

Commodity price feed staleness causing margin erosion (selling below current material cost) or customer complaints (overcharging relative to public rates); switch fraud on returns if authentication isn't rigorously enforced; engraving errors requiring costly rework given the customization's irreversibility.

## 20.12.14 Best Practices Applied

Live price calculation with a bounded cache refresh interval balancing accuracy and stability (Chapter 5.7.21); mandatory serial/certificate verification before any return refund is issued; clear engraving-text confirmation step before order finalization to reduce costly customization errors.

## 20.12.15 Chapter Summary

This case study applies Chapter 5.7's jewelry-specific configuration, live pricing, and return-authentication patterns into a complete high-value D2C architecture.

## 20.12.16 Interview Questions

1. How would you balance live commodity price accuracy against a stable customer checkout experience?
2. Design the return authentication workflow that prevents a customer from returning a counterfeit/swapped item for a refund on the genuine original.

## 20.12.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design the full pricing formula and caching strategy for a gold ring configurator, specifying exactly when the price is locked (add-to-cart vs. checkout vs. order confirmation) and how you'd handle a significant gold-price swing between those points.

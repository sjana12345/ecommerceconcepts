# Chapter 20.7 — Case Study: Books Retailer (Physical + Digital Hybrid)

## 20.7.1 Business Requirements

**"PageTurner"** sells physical and digital books, needing publisher feed integration, print-on-demand for long-tail titles, instant e-book delivery, and an institutional (library/school) B2B channel.

## 20.7.2 Functional Modules

ISBN/format-variant catalog (Chapter 5.15), digital delivery/DRM, print-on-demand integration, publisher feed sync, B2B institutional ordering (Chapter 5.12 patterns).

## 20.7.3 Architecture Diagram

```mermaid
flowchart TB
    PUB[Publisher ONIX Feeds] --> SYNC[Feed Sync Service]
    SYNC --> CAT[Catalog - Work/Edition Model]
    CAT --> ORD[Order Service]
    ORD --> FORMAT{Format?}
    FORMAT -->|Physical, in stock| WH[Warehouse]
    FORMAT -->|Physical, long-tail| POD[Print-on-Demand Vendor]
    FORMAT -->|Digital| DRM[DRM/Download Service]
    ORD --> B2B[Institutional Ordering Portal]
```

## 20.7.4 Database Design

```sql
CREATE TABLE works (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(500),
    author VARCHAR(255),
    description TEXT
);

CREATE TABLE editions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    work_id UUID REFERENCES works(id),
    format VARCHAR(20), -- hardcover, paperback, ebook, audiobook
    isbn VARCHAR(20) UNIQUE,
    price DECIMAL(10,2),
    fulfillment_type VARCHAR(20) -- warehouse, pod, digital
);
```

## 20.7.5 API Flow — Digital Delivery

```mermaid
sequenceDiagram
    participant C as Customer
    participant ORD as Order Service
    participant PAY as Payment
    participant DRM as DRM/Delivery Service

    C->>ORD: Purchases e-book edition
    ORD->>PAY: Process payment
    PAY-->>ORD: Confirmed
    ORD->>DRM: Generate license + download link
    DRM-->>C: Instant email with access link
```

## 20.7.6 Customer / Admin / Seller Journey

**Customer:** Searches by title/author → selects format (physical/digital) → for physical long-tail titles, sees "printed on demand, ships in 3-5 days" messaging → for digital, gets instant access.
**Admin:** Manages publisher feed sync health, monitors POD vendor fulfillment SLA, oversees institutional account pricing.
**Institutional Buyer (B2B):** Places bulk orders via a dedicated portal with negotiated pricing and PO-based invoicing (Chapter 5.12.17).

## 20.7.7 Warehouse / Inventory / Payment / Shipping / Return Flow

Bestsellers stocked in warehouse; long-tail titles routed to POD vendor per order (Chapter 2.4.3); digital formats bypass fulfillment entirely; institutional orders follow Net-terms invoicing (Chapter 5.12.8); physical returns follow standard flow, digital purchases are generally non-returnable once downloaded.

## 20.7.8 Technology Stack

Shopify or BigCommerce core, ONIX feed parser/sync service, POD vendor API integration (e.g., a print-on-demand book manufacturer), DRM/e-book delivery platform, a B2B portal module for institutional buyers.

## 20.7.9 Scalability Strategy

Expand digital catalog share for margin improvement (Chapter 5.15.10); grow institutional/B2B channel with dedicated account management; expand POD vendor relationships for broader long-tail coverage without inventory risk.

## 20.7.10 Security

DRM licensing security to prevent unauthorized e-book redistribution (Chapter 5.17.12's principles apply); institutional account access control.

## 20.7.11 Monitoring

Format mix revenue split (physical vs. digital), publisher feed sync error rate, POD vendor fulfillment SLA compliance, institutional order volume trend.

## 20.7.12 Estimated Cost Profile

POD per-unit cost (higher than bulk-printed but zero inventory risk), DRM/digital delivery platform fees, publisher feed integration/licensing cost, standard warehousing for bestseller stock.

## 20.7.13 Risks

Publisher feed sync errors creating duplicate/incorrect catalog entries (Chapter 5.15.18); POD vendor fulfillment delays affecting customer trust on long-tail titles; DRM restrictions creating legitimate customer friction (device limits, etc.).

## 20.7.14 Best Practices Applied

Work/Edition catalog model separating shared content metadata from format-specific fulfillment logic (Chapter 5.15.20); POD for long-tail coverage without inventory risk; clear customer messaging distinguishing in-stock vs. print-on-demand fulfillment timing.

## 20.7.15 Chapter Summary

This case study applies Chapter 5.15's physical/digital format duality and long-tail POD strategy combined with Chapter 5.12's B2B institutional ordering patterns.

## 20.7.16 Interview Questions

1. Why does separating "Work" (content) from "Edition" (format-specific SKU) in the catalog model simplify supporting both physical and digital formats?
2. What customer communication is needed to set correct expectations for a print-on-demand order versus an in-stock order?

## 20.7.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design the publisher ONIX feed sync logic to detect and handle a title with an updated price or a newly available format (e.g., audiobook added) without creating a duplicate catalog entry.

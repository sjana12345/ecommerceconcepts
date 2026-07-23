# Chapter 20.4 — Case Study: Electronics Retailer

## 20.4.1 Business Requirements

**"CircuitHub"** sells consumer electronics via its own site plus Amazon/Flipkart marketplaces, requiring serial-number-level inventory traceability, EMI/BNPL financing, robust RMA/warranty management, and fraud detection given high transaction values.

## 20.4.2 Functional Modules

Catalog with rich spec-comparison PDPs (Chapter 5.5), serial-number-level inventory, EMI/BNPL payment integration, warranty registration + RMA workflow, fraud detection engine, marketplace channel integration (Chapter 6.2).

## 20.4.3 Architecture Diagram

```mermaid
flowchart TB
    WEB[Storefront] --> CAT[Catalog + Spec Comparison]
    CAT --> ORD[Order Service]
    ORD --> SERIAL[Serial/IMEI Capture]
    ORD --> FRAUD[Fraud Scoring Engine]
    ORD --> EMI[EMI/BNPL Gateway Integration]
    SERIAL --> WARR[Warranty Registration]
    WARR --> RMA[RMA/Service Center Routing]
    ORD --> MW[Marketplace Middleware] --> AMZ[Amazon] & FK[Flipkart]
```

## 20.4.4 Database Design

```sql
CREATE TABLE unit_serials (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    variant_id UUID REFERENCES variants(id),
    serial_number VARCHAR(50) UNIQUE,
    status VARCHAR(20) DEFAULT 'in_stock', -- in_stock, sold, rma_returned, defective
    order_id UUID REFERENCES orders(id)
);

CREATE TABLE warranty_registrations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    unit_serial_id UUID REFERENCES unit_serials(id),
    customer_id UUID REFERENCES customers(id),
    warranty_end_date DATE
);

CREATE TABLE rma_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    unit_serial_id UUID REFERENCES unit_serials(id),
    issue_type VARCHAR(30), -- 'doa', 'defect', 'physical_damage'
    status VARCHAR(20) DEFAULT 'requested',
    service_center_id UUID
);
```

## 20.4.5 API Flow — DOA (Dead-on-Arrival) Replacement

```mermaid
sequenceDiagram
    participant C as Customer
    participant RMA as RMA Service
    participant WH as Warehouse
    participant WARR as Warranty System

    C->>RMA: Reports DOA within 48hrs of delivery
    RMA->>WARR: Verify purchase + warranty status
    WARR-->>RMA: Verified, eligible for DOA replacement
    RMA->>WH: Dispatch replacement unit (new serial)
    WH-->>C: Replacement shipped, pickup of defective unit scheduled
    RMA->>RMA: Close DOA case, log defective unit for manufacturer claim
```

## 20.4.6 Customer / Admin / Seller Journey

**Customer:** Compares specs across models → EMI calculator at PDP → checkout with signature-on-delivery → warranty registration prompt → RMA portal for post-purchase issues.
**Admin:** Monitors fraud queue for high-value orders, manages marketplace listing sync, tracks RMA/service center SLA.
**Marketplace Seller Ops:** Manages Amazon/Flipkart-specific category compliance and commission reconciliation (Chapter 8.2).

## 20.4.7 Warehouse / Inventory / Payment / Shipping / Return Flow

Serial-level inventory tracked from receipt through sale to potential RMA (Chapter 5.5.7); EMI/BNPL processed via financing partner integration at checkout; shipping requires signature/high-value insurance; DOA replacement is a distinct fast-path workflow from standard returns (Chapter 5.5.8).

## 20.4.8 Technology Stack

BigCommerce or Adobe Commerce core (rich catalog/spec management), dedicated fraud detection service (Chapter 18.1.6), EMI/BNPL provider integration, RMA/service-center management system, marketplace connector middleware (Chapter 6.2).

## 20.4.9 Scalability Strategy

Expand EMI/financing partnerships to increase AOV accessibility (Chapter 5.5.11); strengthen fraud model with more transaction history over time; expand service center network alongside sales volume growth.

## 20.4.10 Security

Fraud detection tuned for high-value transaction risk signals (Chapter 18.1.6); secure serial number/warranty PII handling.

## 20.4.11 Monitoring

DOA/defect rate by SKU (identifies manufacturer quality issues early), RMA cycle time, fraud false-positive rate impact on legitimate high-value sales.

## 20.4.12 Estimated Cost Profile

Marketplace commission (Amazon/Flipkart take rates), EMI/BNPL provider fees, insured shipping cost premium, service center network operating cost.

## 20.4.13 Risks

Fraud false-positives blocking legitimate high-value customers (Chapter 18.1.13); serial-number data integrity gaps causing warranty disputes; marketplace MAP policy violations risking brand relationship damage (Chapter 5.5.8).

## 20.4.14 Best Practices Applied

Serial-number-level traceability enabling precise warranty/RMA handling (Chapter 5.5.20); DOA replacement as a distinct fast-path from standard returns; fraud detection tuned against both catch-rate and false-positive cost (Chapter 18.1.13).

## 20.4.15 Chapter Summary

This case study applies Chapter 5.5's electronics-specific patterns (serial tracking, EMI, RMA) combined with Chapter 18's fraud detection and Chapter 6.2's marketplace integration into a complete architecture.

## 20.4.16 Interview Questions

1. Why does a DOA replacement workflow need to be architecturally distinct from the standard return/refund flow?
2. Design the serial-number lifecycle state machine from warehouse receipt through potential RMA.

## 20.4.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a fraud-scoring rule set specific to electronics (e.g., high-value + new customer + rush shipping + mismatched billing/shipping address) and specify the score thresholds for auto-approve, manual review, and auto-decline.

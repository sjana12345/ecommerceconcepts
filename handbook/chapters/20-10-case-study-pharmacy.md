# Chapter 20.10 — Case Study: Pharmacy (Prescription + OTC Hybrid)

## 20.10.1 Business Requirements

**"MediQuick"** sells prescription and OTC medications online, requiring licensed pharmacist verification gating, batch/expiry-controlled inventory with recall capability, cold chain logistics, and strict health-data privacy compliance.

## 20.10.2 Functional Modules

Prescription upload/verification workflow (Chapter 5.9.3), batch/expiry inventory with recall capability, cold chain logistics integration, compliance/audit logging, refill/subscription management.

## 20.10.3 Architecture Diagram

```mermaid
flowchart TB
    WEB[Storefront] --> CART[Cart - Mixed OTC/Rx]
    CART --> RXUP[Prescription Upload]
    RXUP --> PHARM[Pharmacist Verification Queue]
    PHARM --> GATE{Approval Gate}
    GATE -->|OTC items| WMS[Batch/Expiry WMS]
    GATE -->|Rx items, approved| WMS
    GATE -->|Rx items, pending| HOLD[Held - Not Fulfilled]
    WMS --> COLD[Cold Chain Logistics]
    WMS --> COMPLY[Compliance/Audit Log]
```

## 20.10.4 Database Design

```sql
-- Reuses inventory_movements pattern from Chapter 4.2.6 with expiry fields

CREATE TABLE prescriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id),
    image_url TEXT,
    status VARCHAR(20) DEFAULT 'pending_review', -- pending_review, approved, rejected
    reviewed_by UUID, -- pharmacist staff ID
    reviewed_at TIMESTAMPTZ
);

CREATE TABLE order_line_item_rx_gate (
    order_line_item_id UUID REFERENCES order_line_items(id),
    prescription_id UUID REFERENCES prescriptions(id),
    fulfillment_gated BOOLEAN DEFAULT true
);

CREATE TABLE inventory_batches (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    variant_id UUID REFERENCES variants(id),
    batch_number VARCHAR(50),
    expiry_date DATE,
    quantity INT,
    recalled BOOLEAN DEFAULT false
);
```

## 20.10.5 API Flow — Order Gating on Prescription Approval

```mermaid
sequenceDiagram
    participant C as Customer
    participant CART as Cart (Mixed Order)
    participant RX as Prescription Service
    participant PHARM as Pharmacist
    participant WMS as Warehouse

    C->>CART: Checkout with OTC + Rx items
    CART->>RX: Rx items flagged, require prescription
    C->>RX: Uploads prescription image
    RX->>PHARM: Queued for review
    PHARM->>RX: Approved
    RX->>WMS: Release Rx line items for fulfillment
    Note over WMS: OTC line items may have already<br/>begun fulfillment independently
```

## 20.10.6 Customer / Admin / Seller Journey

**Customer:** Browses OTC freely; Rx items require prescription upload before order confirmation completes for those specific items; refill reminders for chronic medications.
**Pharmacist (Admin):** Reviews queued prescriptions against order line items, approves/rejects with reason.
**Compliance Officer:** Audits prescription review turnaround time and batch recall response readiness.

## 20.10.7 Warehouse / Inventory / Payment / Shipping / Return Flow

Batch/expiry-tracked inventory with FEFO allocation and recall capability (Chapter 5.9.7); cold chain segregation for temperature-sensitive medications; payment captured at order placement but Rx fulfillment gated on pharmacist approval; returns are generally disallowed for dispensed medication except verified quality defects (Chapter 5.9.8).

## 20.10.8 Technology Stack

Specialized pharmacy management system integrated with a commerce front-end (or heavily customized Adobe Commerce/Shopify Plus deployment), e-prescription verification middleware, cold chain logistics provider integration, compliance audit logging service.

## 20.10.9 Scalability Strategy

Scale licensed pharmacist staffing capacity in lockstep with order volume (a genuine operational, not just technical, bottleneck — Chapter 5.9.11); build chronic-condition refill/subscription programs; pursue insurance/claims integration for reimbursement-eligible categories.

## 20.10.10 Security

Health data encryption and strict access control (highest privacy tier in this book, Chapter 5.9.12); prescription image data handled per HIPAA/DPDP-equivalent requirements; compliance audit trails for every dispensing decision.

## 20.10.11 Monitoring

Prescription verification turnaround time (a direct customer-experience and compliance metric), order rejection rate, refill adherence rate, cold-chain excursion incident tracking.

## 20.10.12 Estimated Cost Profile

Licensed pharmacist staffing (a significant, volume-scaling operational cost distinct from most e-commerce cost structures), cold chain logistics premium, compliance/audit infrastructure, standard e-commerce platform costs.

## 20.10.13 Risks

Dispensing expired/recalled medication due to inventory system failure (a legal, not just financial, risk — Chapter 5.9.7); prescription verification bottleneck delaying urgent medication access; health data breach given the heightened regulatory/reputational stakes.

## 20.10.14 Best Practices Applied

Hard system-level gating of Rx fulfillment on pharmacist approval (not just a UI warning) — Chapter 5.9.20's interview question directly addresses this; batch recall capability built into the inventory model from day one, not retrofitted; compliance audit logging for every dispensing decision.

## 20.10.15 Chapter Summary

This case study applies Chapter 5.9's pharmacy-specific prescription-gating, batch/expiry, and compliance patterns into a complete, legally-compliant architecture.

## 20.10.16 Interview Questions

1. How would you enforce prescription-approval gating at the system level so it cannot be bypassed by any code path (not just the primary checkout UI)?
2. Design a batch recall workflow that identifies and contacts all affected customers within a defined compliance SLA.

## 20.10.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design the order state machine for a cart containing both OTC and Rx items where the OTC portion should be fulfillable immediately while the Rx portion waits on pharmacist approval, without blocking either unnecessarily.

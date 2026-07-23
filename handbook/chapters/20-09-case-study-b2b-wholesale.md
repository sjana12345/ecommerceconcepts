# Chapter 20.9 — Case Study: B2B Wholesale Distributor

## 20.9.1 Business Requirements

**"IndustrialSupplyCo"** distributes industrial consumables to garages, factories, and retailers, needing customer-specific pricing, punchout/EDI integration with large buyers' procurement systems, multi-user approval workflows, and Net-terms invoicing.

## 20.9.2 Functional Modules

Customer-specific price lists (Chapter 4.3), multi-user account with approval hierarchy (Chapter 5.12.6), punchout/EDI integration, credit/AR management, MOQ/bulk-unit catalog handling.

## 20.9.3 Architecture Diagram

```mermaid
flowchart TB
    BUYER1[Small Buyer - Self-Service Portal] --> CAT[B2B Catalog + Price Lists]
    BUYER2[Enterprise Buyer - Punchout/cXML] --> CAT
    CAT --> ORD[Order Service + Approval Workflow]
    ORD --> CREDIT[Credit/AR Check]
    CREDIT --> ERP[ERP - Invoicing, Net Terms]
    ORD --> FREIGHT[Freight/Bulk Shipping]
```

## 20.9.4 Database Design

```sql
-- Reuses price_lists, price_list_entries from Chapter 4.3.5
-- and the approval hierarchy pattern from Chapter 5.12.21

CREATE TABLE companies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255),
    credit_limit DECIMAL(12,2),
    payment_terms VARCHAR(20), -- 'net_30', 'net_60'
    price_list_id UUID REFERENCES price_lists(id)
);

CREATE TABLE company_users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id UUID REFERENCES companies(id),
    role VARCHAR(20), -- 'buyer', 'approver', 'admin'
    approval_limit DECIMAL(12,2)
);

CREATE TABLE draft_orders_pending_approval (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id UUID REFERENCES companies(id),
    created_by UUID REFERENCES company_users(id),
    total DECIMAL(12,2),
    status VARCHAR(20) DEFAULT 'pending_approval'
);
```

## 20.9.5 API Flow — Approval Workflow

```mermaid
sequenceDiagram
    participant Buyer as Junior Buyer
    participant ORD as Order Service
    participant Appr as Approval Engine
    participant Mgr as Manager (Approver)
    participant ERP as ERP

    Buyer->>ORD: Creates draft order ($8,000)
    ORD->>Appr: Check against buyer's approval limit ($1,000)
    Appr->>Mgr: Route for approval (exceeds limit)
    Mgr->>Appr: Approves
    Appr->>ORD: Confirm order
    ORD->>ERP: Generate invoice with Net 30 terms
```

## 20.9.6 Customer / Admin / Seller Journey

**Buyer (Junior):** Creates draft orders from saved templates within their catalog view (custom pricing applied automatically).
**Approver (Manager):** Reviews and approves/rejects orders exceeding the junior buyer's limit.
**Enterprise Buyer:** Orders directly from their own procurement system via punchout, never visiting IndustrialSupplyCo's site directly.
**Sales/Admin:** Manages credit limits, negotiates contract pricing, monitors AR aging.

## 20.9.7 Warehouse / Inventory / Payment / Shipping / Return Flow

Bulk/pallet-level inventory with MOQ enforcement at cart (Chapter 5.12.7); payment via invoicing with Net 30/60 terms rather than checkout-time capture; freight/LTL for bulk shipments; returns require RMA authorization before acceptance (Chapter 5.12.8).

## 20.9.8 Technology Stack

Adobe Commerce (strong native B2B) or Shopify B2B (Chapter 9.8.2), punchout/cXML integration middleware, ERP integration for credit/AR management (Chapter 15.1), freight carrier API.

## 20.9.9 Scalability Strategy

Expand punchout/EDI coverage with major accounts (Chapter 5.12.11); build self-service reorder tooling to reduce sales-assisted order overhead for smaller accounts; introduce tiered account management.

## 20.9.10 Security

Buyer/approver role scoping (Chapter 4.6), secure punchout credential management, credit data handling compliance.

## 20.9.11 Monitoring

Days Sales Outstanding (DSO), quote-to-order conversion rate, self-service vs. assisted order mix, approval workflow bottleneck detection (orders stuck pending approval too long).

## 20.9.12 Estimated Cost Profile

ERP/credit management system licensing, punchout integration development/maintenance per major account, freight cost for bulk shipments, sales team cost for assisted/negotiated accounts.

## 20.9.13 Risks

Credit risk from extending Net terms to buyers who default; punchout integration breaking silently when a buyer's procurement system updates its schema; approval workflow bottlenecks slowing order fulfillment and damaging buyer relationships.

## 20.9.14 Best Practices Applied

Explicit approval-limit-based workflow (Chapter 5.12.20) preventing unauthorized large purchases; customer-specific pricing cleanly separated from public list pricing (Chapter 5.12.16); credit checks integrated before order confirmation, not after.

## 20.9.15 Chapter Summary

This case study applies Chapter 5.12's full B2B wholesale patterns — pricing, approval workflows, punchout, and credit management — in a complete distributor architecture.

## 20.9.16 Interview Questions

1. Design the approval workflow logic for a company with 3 approval tiers based on order value.
2. Why does punchout integration require ongoing maintenance attention beyond initial setup?

## 20.9.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a credit risk scoring model (factors + thresholds) determining which companies are auto-approved for Net 30 terms versus requiring manual credit review.

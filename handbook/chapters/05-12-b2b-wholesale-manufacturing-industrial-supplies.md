# Chapter 5.12 — B2B, Wholesale, Manufacturing & Industrial Supplies

## 5.12.1 Business Overview

This vertical covers businesses selling to other businesses: wholesale distribution, manufacturing input supply, and industrial equipment/consumables — high AOV, contractual/negotiated pricing, and procurement-driven buying (Chapter 2.1.2).

## 5.12.2 Industry Challenges

- **Complex, negotiated pricing** varying by customer, volume, and contract terms.
- **Long sales cycles** with multi-stakeholder approval (procurement, finance, technical evaluation).
- **Credit/payment terms** (Net 30/60/90) rather than upfront payment.
- **Punchout/EDI integration** — large buyers often require the seller's catalog to integrate directly into their own procurement system (SAP Ariba, Coupa) rather than buyers visiting the seller's site.
- **MOQ and packaging unit complexity** (sold by pallet, case, or bulk unit, not individual pieces).

## 5.12.3 Business Workflow

```mermaid
flowchart TD
    A[Buyer Requests Quote - RFQ] --> B[Sales Negotiation]
    B --> C[Contract/Price List Agreed]
    C --> D[Buyer Places Order - Portal or Punchout]
    D --> E[Internal Approval Workflow at Buyer]
    E --> F[Purchase Order Confirmed]
    F --> G[Invoice Generated - Net Terms]
    G --> H[Fulfillment]
    H --> I[Payment per Terms - Net 30/60]
```

## 5.12.4 Customer (Buyer) Journey

Request quote → negotiate → receive customer-specific price list/catalog access → place recurring/repeat orders (often via saved order templates) → internal multi-user approval before order confirms → receive invoice with payment terms rather than paying at checkout.

## 5.12.5 Merchant Journey

Sales teams manage account-based pricing and relationships (often hybrid self-service + assisted sales model), credit risk assessment for extending payment terms, and catalog/punchout integration with large buyers' procurement systems.

## 5.12.6 Order Flow

Multi-user buyer accounts with role-based approval hierarchies (a junior buyer creates a draft order, a manager approves above a threshold) — a workflow entirely absent from B2C commerce.

## 5.12.7 Inventory Flow

Bulk/pallet-level inventory tracking, MOQ enforcement at cart level, and often available-to-promise (ATP) calculations that factor in production lead time for manufactured/made-to-order goods, not just current stock.

## 5.12.8 Pricing, Tax, Discount, Shipping, Returns

| Area | B2B-Specific Practice |
|---|---|
| Pricing | Customer-specific price lists, volume/tiered pricing, contract pricing |
| Tax | B2B transactions often require tax-exemption certificate handling (reseller exemption) |
| Discount | Volume discounts, early-payment discounts (e.g., 2/10 net 30) |
| Shipping | Freight/LTL common for bulk orders; drop-ship-to-jobsite common in industrial supply |
| Returns | Restocking fees standard; return authorization (RMA) process required before any return is accepted |

## 5.12.9 Integrations

EDI (Electronic Data Interchange) for large retail/industrial buyers, Punchout catalog integration (cXML/OCI standards) with buyer procurement systems (SAP Ariba, Coupa, Oracle Procurement), ERP for credit/AR management.

## 5.12.10 Recommended Platform(s)

Shopify B2B (on Shopify Plus) for mid-market wholesale; Adobe Commerce (strong native B2B module) and SAP Commerce for large enterprise B2B with deep ERP/punchout integration; CommerceTools for composable B2B needing highly custom workflows.

## 5.12.11 Scaling Strategy

Expand punchout/EDI integration coverage with major accounts, build self-service reorder tooling to reduce sales-assisted order overhead, introduce tiered account management (self-service for small accounts, dedicated reps for key accounts).

## 5.12.12 Security

Buyer account/role management (Chapter 4.6) for multi-user companies, secure EDI/punchout credential management, credit data handling compliance.

## 5.12.13 Analytics & KPIs

Average order value, days sales outstanding (DSO), quote-to-order conversion rate, self-service vs. assisted order mix, customer credit utilization.

## 5.12.14 Case Study

See **Chapter 20.9 — B2B Wholesale Case Study**.

## 5.12.15 Architecture

```mermaid
flowchart TB
    BUYER[Buyer Procurement System] -->|Punchout/cXML| CAT[B2B Catalog + Price Lists]
    CAT --> ORD[Order Service + Approval Workflow]
    ORD --> CREDIT[Credit/AR Check]
    CREDIT --> ERP[ERP - Invoicing, Net Terms]
    ORD --> FREIGHT[Freight/Bulk Shipping]
```

## 5.12.16 Required Modules

Customer-specific pricing/price lists, Multi-user account with approval hierarchy, Punchout/EDI integration, Credit/AR management, MOQ/bulk unit catalog handling.

## 5.12.17 Sample Store Walkthrough

Buyer logs into account-specific portal showing negotiated prices → reorders from saved order template → submits for internal approval → approved order becomes a confirmed PO → invoice generated with Net 30 terms → payment reconciled in ERP.

## 5.12.18 Testing Strategy

Test customer-specific price list application (correct price for correct account), approval workflow enforcement (order blocked until approved above threshold), MOQ validation at cart level, and punchout catalog data accuracy.

## 5.12.19 Chapter Summary

- B2B/wholesale commerce requires negotiated pricing, multi-user approval workflows, and credit-term invoicing entirely distinct from B2C checkout.
- Punchout/EDI integration is often a hard requirement for selling to large enterprise buyers.
- MOQ and bulk-unit catalog handling are structural, not optional, features.

## 5.12.20 Interview Questions

1. Design a multi-user approval workflow where orders above $5,000 require manager approval before becoming a confirmed order.
2. What is punchout catalog integration, and why do large enterprise buyers require it instead of using the seller's normal storefront?
3. How would you model customer-specific pricing so the same catalog serves both list-price B2C customers and negotiated-price B2B accounts?

## 5.12.21 Hands-On Exercise

> 🧪 **Try It Yourself** — Design the database schema and workflow for an order approval hierarchy supporting: buyer creates draft → auto-approved if under $1,000 → manager approval required $1,000-$10,000 → director approval required above $10,000.

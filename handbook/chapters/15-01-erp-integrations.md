# Chapter 15.1 — ERP Integrations

## 15.1.1 Why Commerce Platforms Need ERP Integration

E-commerce platforms excel at customer-facing transaction capture; ERPs (Enterprise Resource Planning systems) are the system of record for finance, accounting, procurement, and often core inventory — Chapter 4.10.4 introduced this integration; this chapter covers it in full depth.

## 15.1.2 Major ERP Systems Compared

| ERP | Strength | Typical User |
|---|---|---|
| **SAP** | Deepest enterprise finance/supply-chain depth | Large global enterprises |
| **Oracle ERP** | Strong financials + supply chain, especially Oracle-ecosystem enterprises | Large enterprises |
| **Microsoft Dynamics 365** | Strong Microsoft-ecosystem integration (Office, Power BI) | Mid-to-large enterprises on Microsoft stack |
| **Zoho** | Affordable, fast-to-implement, good SMB/mid-market fit | SMB/mid-market, especially India |
| **Odoo** | Open-source, modular, highly customizable at lower cost | SMB/mid-market wanting customization without SAP/Oracle cost |
| **NetSuite** | Cloud-native, strong for scaling D2C/subscription businesses | Mid-market to enterprise, especially US-based scaling brands |
| **Tally** | Dominant in India for accounting/GST compliance | Indian SMB (accounting-first, not full ERP) |

## 15.1.3 Integration Architecture

```mermaid
flowchart TB
    COMMERCE[Commerce Platform\ne.g. Shopify] -->|Orders, Customers| MW[Integration Middleware / iPaaS]
    MW --> ERP[ERP System]
    ERP -->|Inventory, Pricing, Financial Data| MW
    MW --> COMMERCE
    MW --> LOGS[Sync Logs & Error Queue]
```

Middleware/iPaaS (integration Platform as a Service — e.g., Celigo, Workato, MuleSoft, or custom-built) is commonly used rather than direct point-to-point integration, since ERP data models rarely match commerce platform data models exactly and need transformation logic.

## 15.1.4 Inventory Sync (ERP as Source of Truth)

In many enterprise architectures, the ERP (not the commerce platform) is the authoritative source of truth for inventory, especially when inventory is shared across e-commerce, wholesale, and physical retail — the commerce platform then becomes a *consumer* of ERP inventory data (near-real-time sync) rather than the master record, a distinct pattern from the commerce-platform-centric model assumed in Chapter 4.2.

## 15.1.5 Purchase Order Sync

```mermaid
sequenceDiagram
    participant ERP as ERP System
    participant MW as Middleware
    participant COMM as Commerce Platform

    ERP->>MW: Purchase Order created (new stock incoming)
    MW->>COMM: Update "incoming inventory" / expected restock date
    Note over ERP: Goods received at warehouse
    ERP->>MW: Inventory receipt confirmed
    MW->>COMM: Update on-hand inventory (Chapter 4.2)
```

## 15.1.6 Sales Order & Invoice Sync

Every commerce-platform order typically creates a corresponding Sales Order and Invoice in the ERP for financial reconciliation, tax reporting (Chapter 4.10.7), and accounting close processes — this sync must be reliable and auditable, since finance teams depend on it for period-end closing.

## 15.1.7 Finance & Accounting Sync

Revenue recognition, COGS (Cost of Goods Sold) calculation, and tax remittance data flow from commerce + ERP jointly into the accounting close process — discrepancies here (e.g., a refund not properly reflected in both systems) create real audit/compliance risk.

## 15.1.8 Database Design — Sync Tracking

```sql
CREATE TABLE erp_sync_log (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    entity_type VARCHAR(30), -- 'order', 'inventory', 'customer', 'invoice'
    entity_id UUID,
    direction VARCHAR(10), -- 'to_erp', 'from_erp'
    status VARCHAR(20), -- pending, success, failed, retrying
    error_message TEXT,
    attempted_at TIMESTAMPTZ DEFAULT now()
);
```

## 15.1.9 Security Considerations

ERP systems hold highly sensitive financial data — integration credentials must be tightly scoped and rotated regularly; sync middleware should log data access/transformation for audit trails (many ERPs are subject to financial audit/compliance requirements like SOX in public companies).

## 15.1.10 Scalability Considerations

High-order-volume businesses should batch ERP sync operations (e.g., hourly batch of new orders) rather than a synchronous per-order API call to the ERP, since many legacy ERPs (especially on-prem SAP/Oracle deployments) were not designed for high-frequency real-time API traffic.

## 15.1.11 KPIs & Analytics

Sync success rate and average sync latency, reconciliation discrepancy rate (orders in commerce platform without a matching ERP record, or vice versa), time-to-close for financial periods (directly impacted by sync reliability).

## 15.1.12 Testing Scenarios & Edge Cases

Order with a partial refund — must correctly reflect in both commerce platform and ERP without double-counting or under-counting revenue; ERP downtime during a high-volume sale event (orders must queue for later sync, not be lost); currency/tax field mapping mismatches between commerce platform and ERP schemas.

## 15.1.13 Common Production Issues

> ⚠️ **Warning** — Silent sync failures are the most dangerous ERP integration issue — an order that fails to sync to the ERP may never be invoiced/recognized as revenue, and without proactive reconciliation monitoring (Chapter 4.10.13), this can go unnoticed for an entire financial period.

## 15.1.14 Best Practices

- Build reconciliation reporting (commerce platform records vs. ERP records) as a standing, automated, alerting job — not a manual quarterly audit.
- Use middleware/iPaaS for schema transformation rather than embedding ERP-specific logic directly in the commerce platform's codebase.
- Batch high-frequency writes to legacy on-prem ERPs rather than assuming they can handle real-time API load.

## 15.1.15 Chapter Summary

- ERP integration connects commerce's transaction-capture strength with the ERP's system-of-record role for finance, inventory, and procurement.
- In many enterprise architectures, the ERP — not the commerce platform — is the authoritative inventory source, inverting the pattern assumed in Part IV's generic model.
- Silent sync failures pose real financial/compliance risk and require proactive, automated reconciliation monitoring.

## 15.1.16 Interview Questions

1. In what scenario would the ERP, rather than the commerce platform, be the authoritative source of truth for inventory, and how does that change system architecture?
2. Why should high-volume commerce platforms batch ERP writes rather than sync every order in real time?
3. Design a reconciliation job that detects orders present in the commerce platform but missing from the ERP within a given time window.

## 15.1.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design the field mapping between a Shopify order object (Chapter 9.6.2) and a generic ERP Sales Order schema, identifying at least 3 fields that require transformation logic (not a direct 1:1 copy) such as tax breakdown or multi-currency conversion.

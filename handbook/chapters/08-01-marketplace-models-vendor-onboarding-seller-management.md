# Chapter 8.1 — Marketplace Models, Vendor Onboarding & Seller Management

## 8.1.1 Marketplace Style Comparison

| Style | Description | Example |
|---|---|---|
| **Amazon-style** | General marketplace, own + third-party inventory mixed, platform-controlled fulfillment option (FBA) | Amazon, Flipkart |
| **Etsy-style** | Vertical/niche marketplace for a specific category (handmade, vintage) with strong seller-brand identity | Etsy |
| **Vendor-onboarded B2B** | Enterprise procurement marketplace connecting verified business buyers/sellers | IndiaMART, Alibaba |

## 8.1.2 Vendor Onboarding Workflow

```mermaid
flowchart TD
    A[Seller Applies] --> B[KYC/Business Verification]
    B --> C{Approved?}
    C -->|Yes| D[Seller Agreement Signed]
    C -->|No| E[Rejected with Reason]
    D --> F[Catalog Onboarding\n- manual or bulk feed]
    F --> G[Product Moderation/Approval]
    G --> H[Seller Goes Live]
    H --> I[Ongoing Performance Monitoring]
```

## 8.1.3 KYC & Verification Requirements

Business registration documents, tax ID/GST registration, bank account verification (for payout), identity verification of the business owner/authorized signatory — required both for legal compliance and fraud prevention.

## 8.1.4 Seller Management

### Database Design
```sql
CREATE TABLE sellers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    business_name VARCHAR(255),
    kyc_status VARCHAR(20) DEFAULT 'pending', -- pending, verified, rejected, suspended
    tax_id VARCHAR(50),
    bank_account_id UUID,
    commission_rate DECIMAL(5,2),
    rating DECIMAL(3,2),
    joined_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE seller_performance_metrics (
    seller_id UUID REFERENCES sellers(id),
    period DATE,
    order_defect_rate DECIMAL(5,2),
    late_shipment_rate DECIMAL(5,2),
    cancellation_rate DECIMAL(5,2),
    on_time_delivery_rate DECIMAL(5,2)
);
```

### Performance-Based Seller Tiers

| Tier | Criteria | Benefits |
|---|---|---|
| Top-rated | Rating > 4.5, defect rate < 1%, on-time > 97% | Lower commission, featured placement, faster payout |
| Standard | Meets minimum SLAs | Standard commission, standard placement |
| At-risk | Below minimum SLA thresholds | Warning notices, reduced visibility |
| Suspended | Repeated violations or fraud | Delisted pending review |

## 8.1.5 API Example — Seller Product Feed Submission

```json
POST /marketplace/v1/sellers/{seller_id}/products/bulk
{
  "products": [
    {
      "seller_sku": "SEL-8821-BLK",
      "title": "Handmade Ceramic Mug",
      "category": "Home & Kitchen > Drinkware",
      "price": 24.99,
      "quantity": 15,
      "images": ["https://cdn.seller.com/mug1.jpg"]
    }
  ]
}
```

```json
{
  "results": [
    { "seller_sku": "SEL-8821-BLK", "status": "approved", "marketplace_product_id": "MP-991234" }
  ]
}
```

## 8.1.6 Sequence Diagram: Seller Onboarding to First Sale

```mermaid
sequenceDiagram
    participant S as Seller
    participant PLAT as Marketplace Platform
    participant KYC as KYC Verification Service
    participant MOD as Catalog Moderation

    S->>PLAT: Submit application + documents
    PLAT->>KYC: Verify business/tax/bank details
    KYC-->>PLAT: Verified
    PLAT-->>S: Approved, dashboard access granted
    S->>PLAT: Upload catalog (bulk feed)
    PLAT->>MOD: Queue for moderation
    MOD-->>PLAT: Approved
    PLAT-->>S: Products live on marketplace
```

## 8.1.7 Security Considerations

Row-level data scoping for seller dashboards (Chapter 4.6.6 — critical IDOR risk in marketplaces), secure bank account verification (micro-deposit or API-based instant verification), fraud detection for fake/shell seller accounts.

## 8.1.8 Scalability Considerations

Bulk catalog feed processing (potentially millions of SKUs across thousands of sellers) needs asynchronous, queued processing with clear per-item success/failure reporting back to sellers, not synchronous bulk-upload API calls.

## 8.1.9 KPIs & Analytics

Seller onboarding funnel conversion (applied → verified → first listing → first sale), seller retention rate, average time-to-first-sale, seller performance tier distribution.

## 8.1.10 Testing Scenarios & Edge Cases

Duplicate seller applications from the same business entity (fraud/gaming multiple accounts for benefits); bulk catalog feed with partial failures (some SKUs rejected, others approved — must report per-item, not fail the whole batch); seller attempting to access another seller's dashboard data (IDOR test).

## 8.1.11 Common Production Issues

> ⚠️ **Warning** — Catalog moderation bottlenecks: manual review queues that can't scale with seller growth cause onboarding delays that directly hurt marketplace growth (sellers churn if it takes weeks to go live). Invest in automated moderation (rule-based + ML) with manual review only for flagged edge cases.

## 8.1.12 Best Practices

- Automate KYC verification via API-based providers rather than manual document review where regulation permits.
- Provide sellers with clear, per-item feedback on catalog feed rejections, not opaque batch failures.
- Continuously monitor seller performance metrics and communicate tier changes transparently.

## 8.1.13 Chapter Summary

- Vendor onboarding spans KYC/verification, catalog onboarding, and moderation before a seller can go live.
- Performance-based seller tiering (commission, visibility) creates incentive alignment for service quality.
- Row-level data scoping is a critical, marketplace-specific security requirement.

## 8.1.14 Interview Questions

1. Design a seller performance tiering system and the metrics/thresholds that would move a seller between tiers.
2. How would you architect bulk catalog feed processing to handle partial success/failure gracefully at scale?
3. What KYC verification steps are both a legal requirement and a fraud-prevention measure in marketplace seller onboarding?

## 8.1.15 Hands-On Exercise

> 🧪 **Try It Yourself** — Design the seller performance dashboard: list the 5 most important metrics a seller should see about their own performance, and explain how each connects to a tier or incentive.

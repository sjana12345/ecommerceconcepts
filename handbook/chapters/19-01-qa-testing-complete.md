# Chapter 19.1 — QA & Testing Complete

## 19.1.1 Testing Pyramid for E-Commerce

```mermaid
flowchart TB
    E2E["End-to-End Tests\n(Checkout flows, critical journeys)\nFewest, slowest, highest confidence"]
    INT["Integration Tests\n(API contracts, service interactions)"]
    UNIT["Unit Tests\n(Business logic - pricing, tax, discounts)\nMost numerous, fastest"]
    E2E --- INT --- UNIT
```

## 19.1.2 Functional Testing Scope

Functional testing across this book's modules (Part IV) should cover: catalog/variant display accuracy, cart/checkout flow completion, payment processing, inventory accuracy, discount/pricing calculation, and order lifecycle state transitions — each module chapter in Part IV includes module-specific testing scenarios as a reference.

## 19.1.3 Regression Testing

Given how interconnected commerce modules are (a pricing engine change can silently affect tax calculation, which affects order totals, which affects refund calculations — Chapter 4.3, 4.5, 4.10), regression test suites should cover cross-module scenarios explicitly, not just isolated module tests.

## 19.1.4 Checkout & Cart Testing (Deep Dive)

| Test Category | Example Scenarios |
|---|---|
| Happy path | Standard single-item purchase, guest and logged-in |
| Multi-item/mixed cart | Digital + physical items, multiple shipping methods |
| Discount interaction | Multiple discounts applied simultaneously (Chapter 4.3.8) |
| Payment failure/retry | Declined card, retry with different method |
| Concurrency | Two customers checking out the last unit simultaneously (Chapter 4.2.13) |
| Session/cart persistence | Cart survives across devices for logged-in users |

## 19.1.5 Inventory Testing

Test available-to-sell calculation accuracy under concurrent orders (Chapter 4.2.13), multi-location routing correctness (Chapter 6.3), and reservation timeout/release logic (Chapter 4.4.11's "zombie cart" scenario).

## 19.1.6 Payment Testing

Test across all supported payment methods (Chapter 13.1.1) in sandbox/test mode, including decline scenarios, webhook idempotency (Chapter 9.5.10), and refund/chargeback flows (Chapter 13.1.4) — payment testing should always use gateway-provided test card numbers/sandbox environments, never live payment credentials.

## 19.1.7 Performance Testing

```mermaid
flowchart LR
    A[Define Load Profile\n- e.g. 5000 concurrent users, Black Friday scale] --> B[Load Test Tool\nk6/JMeter]
    B --> C[Execute Against Staging Environment]
    C --> D[Measure: Response Time, Error Rate, Throughput]
    D --> E{Meets SLA?}
    E -->|No| F[Identify Bottleneck\n- DB, cache, external API]
    F --> G[Optimize + Retest]
    E -->|Yes| H[Sign off for Peak Event]
```

**k6 example script (conceptual):**
```javascript
import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  stages: [
    { duration: '2m', target: 1000 },
    { duration: '5m', target: 5000 },
    { duration: '2m', target: 0 },
  ],
};

export default function () {
  const res = http.get('https://store.example.com/products/tshirt');
  check(res, { 'status is 200': (r) => r.status === 200 });
  sleep(1);
}
```

## 19.1.8 Accessibility Testing

WCAG 2.1 AA compliance is both a legal requirement (in many jurisdictions) and a conversion-impacting UX concern — test keyboard navigation, screen reader compatibility, color contrast, and form label association across catalog, cart, and checkout flows specifically (the highest-stakes flows for a customer with accessibility needs to complete independently).

## 19.1.9 SEO Testing

Structured data validation (Chapter 4.9.5), canonical tag correctness on faceted/filtered URLs, sitemap accuracy, and Core Web Vitals (Chapter 9.4.7) — often automated via tools like Lighthouse/Google Search Console integration in CI.

## 19.1.10 Security Testing

Penetration testing for IDOR vulnerabilities (Chapter 4.6.6), webhook signature verification bypass attempts (Chapter 9.5.4), payment flow security (never allowing client-side price manipulation, Chapter 4.4.8), and dependency/vulnerability scanning as part of CI/CD.

## 19.1.11 Test Automation Frameworks

| Tool | Use Case |
|---|---|
| **Playwright** | Modern E2E browser automation, strong for checkout/cart flow testing, multi-browser support |
| **Selenium** | Established E2E browser automation, broad legacy tooling/integration support |
| **API Testing (Postman/Newman, REST-assured)** | Contract/integration testing for Admin/Storefront APIs (Chapter 9.6) |
| **JMeter** | Load/performance testing, especially for complex multi-step scenarios |
| **k6** | Modern, developer-friendly load testing, scriptable in JavaScript |

## 19.1.12 Example Playwright Test — Checkout Flow

```javascript
import { test, expect } from '@playwright/test';

test('customer can complete checkout with a discount code', async ({ page }) => {
  await page.goto('/products/mens-crew-neck-tshirt');
  await page.click('text=Add to Cart');
  await page.goto('/cart');
  await page.fill('#discount-code', 'SUMMER25');
  await page.click('text=Apply');
  await expect(page.locator('.discount-line')).toContainText('-25%');
  await page.click('text=Checkout');
  // ... fill address, payment, confirm order
  await expect(page.locator('.order-confirmation')).toBeVisible();
});
```

## 19.1.13 Testing Strategy by Environment

| Environment | Purpose |
|---|---|
| Local/Dev | Unit + component tests, fast feedback |
| Staging | Full integration/E2E tests against production-like data and integrations |
| Production (canary/smoke) | Post-deploy smoke tests confirming critical paths (checkout, payment) work before full rollout |

## 19.1.14 Security Considerations for QA

Test environments must never use real customer PII or live payment credentials (use anonymized/synthetic test data); test/staging environments should have equivalent access controls to production given they often contain realistic (if not real) sensitive data structures.

## 19.1.15 Scalability Considerations

Performance/load testing should simulate realistic peak-event traffic patterns (Black Friday, flash sales, Launchpad events — Chapter 9.8.8) well before the actual event, with enough lead time to address discovered bottlenecks.

## 19.1.16 KPIs & Analytics

Test coverage (%, by module), defect escape rate (bugs found in production vs. caught in testing), mean time to detect (MTTD) and mean time to resolve (MTTR) for production incidents, checkout flow test pass rate as a release gate.

## 19.1.17 Common Production Issues Found via Testing

> ⚠️ **Warning** — Many severe production incidents in e-commerce (overselling, double-charging, incorrect tax) are exactly the scenarios each Part IV module chapter's "Testing Scenarios & Edge Cases" section calls out — treating those sections as a QA checklist, not just reading material, substantially reduces production risk.

## 19.1.18 Best Practices

- Maintain a regression suite covering cross-module interactions (pricing → tax → refund), not just isolated unit tests.
- Load-test at realistic peak-event scale with sufficient lead time before actual peak events.
- Use canary/smoke tests immediately post-deploy on production to catch issues before full traffic rollout.
- Treat each Part IV/V chapter's edge-case list as a living test-case source.

## 19.1.19 Chapter Summary

- E-commerce QA spans functional, regression, performance, accessibility, SEO, and security testing, each with commerce-specific nuances beyond generic software testing.
- Playwright/Selenium (E2E), Postman/REST-assured (API), and JMeter/k6 (performance) form the core automation toolkit.
- The edge cases documented throughout Parts IV-V of this book are directly usable as a QA test-case source.

## 19.1.20 Interview Questions

1. Why should checkout/cart concurrency scenarios (e.g., two customers buying the last unit) be part of a standard regression suite rather than an occasional manual check?
2. Design a load testing plan for an upcoming flash-sale event, specifying load profile, tools, and success criteria.
3. Why is accessibility testing particularly important for checkout flows specifically, beyond general site-wide compliance?

## 19.1.21 Hands-On Exercise

> 🧪 **Try It Yourself** — Write a Playwright (or Selenium) test script outline for the following scenario: a customer adds an out-of-stock item's last available unit to cart from two separate browser sessions simultaneously, and only one checkout should succeed.

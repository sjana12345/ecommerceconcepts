# Chapter 18.1 — Security Complete

## 18.1.1 Authentication & Authorization

**Authentication** (who are you) and **Authorization** (what can you do) are distinct concerns (Chapter 4.6.12) implemented via:

| Mechanism | Purpose |
|---|---|
| **OAuth 2.0** | Delegated authorization — apps/third parties access resources on a user's behalf without handling raw credentials (Chapter 9.3.6) |
| **SSO (Single Sign-On)** | One identity provider authenticates across multiple systems (common in enterprise B2B contexts, Chapter 5.12) |
| **JWT (JSON Web Tokens)** | Compact, signed tokens carrying identity/claims, commonly used for stateless API authentication |

```mermaid
sequenceDiagram
    participant U as User
    participant APP as Application
    participant IDP as Identity Provider (SSO/OAuth)
    participant API as Protected API

    U->>APP: Login request
    APP->>IDP: Redirect for authentication
    IDP-->>APP: Authorization code / token
    APP->>API: Request with JWT/access token
    API->>API: Validate token signature + claims
    API-->>APP: Authorized response
```

## 18.1.2 PCI DSS (Cross-Reference)

Fully covered in Chapter 13.1.6 — the payment card data security standard governing card data handling, primarily addressed architecturally via tokenization and hosted payment fields to minimize scope.

## 18.1.3 GDPR & Data Privacy Regulations

**GDPR** (EU), **DPDP Act** (India), **CCPA** (California) and similar regulations grant customers rights over their personal data: access, correction, deletion ("right to be forgotten"), and portability, plus requirements around consent for data collection/processing (Chapter 9.9.2).

| Right | System Implication |
|---|---|
| Right to access | Must be able to export all data held about a customer on request |
| Right to deletion | Must support hard/soft deletion of customer data across all systems (including backups, analytics, CRM — a genuinely hard distributed-systems problem) |
| Right to portability | Data export in a machine-readable format |
| Consent management | Explicit opt-in tracking for marketing communications and non-essential cookies/tracking (Chapter 9.9.3) |

> ⚠️ **Warning** — "Right to deletion" is deceptively difficult in a modern commerce architecture with data replicated across the commerce platform, CRM (Chapter 16), ERP (Chapter 15), analytics/CDP, email marketing platform, and backups. A genuine compliance program needs a data map identifying every system holding customer PII, not just deletion logic in the primary database.

## 18.1.4 SOC 2 Compliance

A common enterprise vendor-trust framework (especially relevant for B2B SaaS commerce platforms and their integrations) assessing security, availability, processing integrity, confidentiality, and privacy controls via independent audit — often a prerequisite for enterprise customers evaluating a platform/vendor.

## 18.1.5 Encryption

| Layer | Practice |
|---|---|
| In transit | TLS 1.2+ for all API/web traffic |
| At rest | Database/storage-level encryption for PII and financial data |
| Application-level | Field-level encryption for especially sensitive data (health data in Chapter 5.9, financial account details) |

## 18.1.6 Fraud Detection

```mermaid
flowchart TD
    A[Order Placed] --> B[Fraud Scoring Engine]
    B --> C{Risk Signals}
    C --> D[Velocity: many orders/short time from same card/device]
    C --> E[Mismatch: billing vs. shipping address/geolocation]
    C --> F[High-value + new customer + rush shipping combo]
    B --> G{Risk Score}
    G -->|Low| H[Auto-approve]
    G -->|Medium| I[Manual review queue]
    G -->|High| J[Auto-decline/hold]
```

Common fraud patterns to detect: card testing (many small transactions rapidly, Chapter 13.1.9), account takeover (login from new device/location followed by address change and large order), and return fraud/wardrobing (Chapter 4.5.10).

## 18.1.7 Bot Protection

CAPTCHA/challenge mechanisms and behavioral analysis (mouse movement, request timing patterns) protect against automated abuse: inventory hoarding bots (especially damaging for limited-drop products, Chapter 5.1), credential-stuffing login attempts, and scraping.

## 18.1.8 Rate Limiting

Protects APIs from abuse and cascading overload (Chapter 9.6.4's Shopify-specific rate limiting is one instance of this general pattern) — applied at API Gateway (Chapter 17.1.3), per-endpoint, and often per-user/per-IP granularity.

```python
# Simplified token bucket rate limiter concept
class TokenBucket:
    def __init__(self, capacity, refill_rate):
        self.capacity = capacity
        self.tokens = capacity
        self.refill_rate = refill_rate  # tokens per second

    def allow_request(self):
        self.refill()
        if self.tokens >= 1:
            self.tokens -= 1
            return True
        return False
```

## 18.1.9 Security Considerations Summary Table

| Threat | Primary Mitigation | Related Chapter |
|---|---|---|
| Card data breach | Tokenization, hosted fields (never touch raw card data) | 13.1.6 |
| IDOR (unauthorized data access) | Row-level scoping, not just role-based checks | 4.6.6 |
| Webhook spoofing | HMAC signature verification | 9.5.4 |
| XSS via CMS/reviews | Input sanitization | 4.9.7, 4.8.1 |
| Account takeover | MFA, anomaly detection on login | 4.6.7 |
| Inventory hoarding bots | CAPTCHA, purchase limits, behavioral analysis | 18.1.7 |
| Data privacy violation | Data mapping, deletion workflows across all systems | 18.1.3 |

## 18.1.10 Scalability Considerations

Fraud scoring and rate limiting must operate at low latency (sub-100ms typically) to avoid adding perceptible checkout delay — usually implemented via in-memory/edge-computed rules with heavier ML-based scoring running asynchronously post-authorization for continuous risk-model improvement.

## 18.1.11 KPIs & Analytics

Fraud detection precision/recall (false positive rate blocking legitimate customers vs. false negative rate letting fraud through), chargeback rate (Chapter 13.1.11), security incident response time, PII data-map completeness/audit pass rate.

## 18.1.12 Testing Scenarios & Edge Cases

Legitimate customer flagged as fraudulent due to a shared-IP false positive (e.g., corporate NAT/VPN); GDPR deletion request for a customer with an active subscription/pending order (deletion must be deferred or partial pending legal/financial retention requirements); rate limiter incorrectly blocking a legitimate high-frequency B2B integration partner.

## 18.1.13 Common Production Issues

> ⚠️ **Warning** — Overly aggressive fraud rules that generate high false-positive rates directly cost revenue by blocking legitimate customers — fraud detection tuning should be continuously measured against both fraud-caught and legitimate-orders-blocked metrics, not optimized for fraud-prevention alone.

## 18.1.14 Best Practices

- Maintain an explicit data map of every system holding customer PII to support privacy compliance requests reliably.
- Tune fraud detection against both precision and recall, reviewing false-positive impact on legitimate revenue regularly.
- Enforce MFA for all staff accounts with financial/payout/PII access (Chapter 4.6.7).
- Treat security as a continuous program (regular audits, dependency scanning, penetration testing) rather than a one-time implementation.

## 18.1.15 Chapter Summary

- Commerce security spans authentication/authorization, PCI/privacy compliance, encryption, fraud detection, bot protection, and rate limiting — each addressing a distinct threat category.
- Data privacy regulations' "right to deletion" is a genuinely hard distributed-systems problem requiring a full data map across commerce, CRM, ERP, and analytics systems.
- Fraud detection must be tuned against false-positive cost (blocked legitimate revenue), not just fraud-catch rate.

## 18.1.16 Interview Questions

1. Why is "right to deletion" under GDPR/DPDP particularly difficult in a modern, multi-system commerce architecture?
2. Design a fraud-scoring rule set covering at least 3 distinct risk signal categories, and explain how you'd tune it to minimize false positives.
3. Why must fraud detection and rate limiting operate at very low latency, and what architecture achieves this without slowing checkout?

## 18.1.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a data map template (systems × PII data types held) for a mid-size e-commerce business using Shopify + a CRM + an ERP + an email marketing platform, identifying which systems would need to act on a customer's deletion request.

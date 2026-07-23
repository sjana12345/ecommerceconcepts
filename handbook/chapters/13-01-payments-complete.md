# Chapter 13.1 — Payments Complete

## 13.1.1 Payment Method Landscape

| Method | Description | Region Emphasis |
|---|---|---|
| **Cards** | Credit/debit, processed via card networks (Visa/Mastercard/RuPay) | Global |
| **UPI** | Real-time bank-account-to-account transfer via a unified protocol | India |
| **Net Banking** | Direct bank portal redirect payment | India and other markets |
| **Wallets** | Stored-value digital wallets (Paytm, PhonePe, Apple Pay, Google Pay) | Global, especially mobile-first markets |
| **COD (Cash on Delivery)** | Payment collected physically at delivery | High in India/emerging markets, declining as digital trust grows |
| **EMI** | Converts a purchase into fixed installments, often card-issuer-facilitated | India, global for high-value items |
| **BNPL (Buy Now, Pay Later)** | Third-party-facilitated deferred/installment payment (Klarna, Affirm, Simpl) | Global, high growth |
| **Subscriptions** | Recurring/tokenized card billing (Chapter 4.7.3) | Global |

## 13.1.2 Payment Gateway Architecture

```mermaid
sequenceDiagram
    participant C as Customer
    participant CO as Checkout
    participant GW as Payment Gateway
    participant NET as Card Network / Bank
    participant M as Merchant Account

    C->>CO: Submits payment details
    CO->>GW: Tokenize + authorize request
    GW->>NET: Authorization request
    NET-->>GW: Approved/Declined
    GW-->>CO: Result
    CO-->>C: Order confirmed / retry prompt
    Note over GW,M: Settlement batch processes later,\ncrediting merchant account
```

## 13.1.3 Major Gateway Comparison

| Gateway | Strength | Region |
|---|---|---|
| **Razorpay** | Strong UPI/India payment method breadth, developer-friendly APIs | India |
| **Cashfree** | Payouts + collections, strong for marketplace split payments (Chapter 8.2.4) | India |
| **PayU** | Broad emerging-market payment method coverage | India, LatAm, CEE |
| **Stripe** | Best-in-class developer experience, global card/wallet coverage | Global |
| **PayPal** | Broad consumer trust/recognition, buyer protection features | Global |
| **PhonePe** | UPI-native, strong India mobile payment integration | India |

## 13.1.4 Refunds & Chargebacks

Refund flow was covered from the commerce-module perspective in Chapter 4.5.1; from the payments perspective, refunds must route back through the *same* gateway/method used originally (a card refund cannot be redirected to a bank account, for example, under most card network rules).

**Chargebacks** occur when a cardholder disputes a transaction directly with their bank rather than the merchant — a materially more costly outcome than a standard refund (chargeback fees, potential account-standing risk with the payment processor if chargeback rate exceeds network thresholds).

```mermaid
flowchart TD
    A[Cardholder Disputes Charge with Bank] --> B[Chargeback Filed]
    B --> C[Merchant Notified via Gateway]
    C --> D{Merchant Contests?}
    D -->|Yes| E[Submit Evidence\n- delivery proof, order details]
    D -->|No| F[Chargeback Accepted, Funds Reversed + Fee]
    E --> G{Bank Rules in Merchant's Favor?}
    G -->|Yes| H[Chargeback Reversed]
    G -->|No| F
```

## 13.1.5 Settlement

Funds authorized/captured are settled to the merchant's bank account on a schedule (T+1, T+2, T+7 depending on gateway/region/risk profile) — an important cash-flow planning consideration for merchants, especially at higher volumes (Chapter 1.4.2's contribution margin calculations should account for settlement timing, not just gateway fee %).

## 13.1.6 PCI DSS Compliance

**PCI DSS (Payment Card Industry Data Security Standard)** governs how card data must be handled, stored, and transmitted. Compliance levels depend on transaction volume; most merchants achieve compliance by **never touching raw card data directly** — using gateway-hosted fields/iframes/tokenization so card data never traverses the merchant's own servers (Chapter 4.4.8, Chapter 9.2.7).

| PCI Scope Reduction Technique | How It Works |
|---|---|
| Hosted payment fields (iframe) | Card input fields are rendered by the gateway inside an iframe on the merchant's page — card data never touches merchant's DOM/JS context |
| Tokenization | Gateway returns a non-sensitive token representing the card for future use (recurring billing) instead of storing the card number |
| Redirect-based checkout | Customer is redirected entirely to the gateway's hosted payment page |

## 13.1.7 Database Design — Payment Records

```sql
CREATE TABLE payment_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders(id),
    gateway VARCHAR(30),
    gateway_transaction_id VARCHAR(100),
    amount DECIMAL(12,2),
    currency VARCHAR(3),
    status VARCHAR(20), -- authorized, captured, failed, refunded, charged_back
    method VARCHAR(30), -- card, upi, wallet, cod, emi, bnpl
    created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE chargebacks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    payment_transaction_id UUID REFERENCES payment_transactions(id),
    reason_code VARCHAR(20),
    status VARCHAR(20), -- filed, evidence_submitted, won, lost
    amount DECIMAL(12,2),
    filed_at TIMESTAMPTZ
);
```

## 13.1.8 API Example — Razorpay Order + Payment Capture (Conceptual)

```json
POST /v1/orders
{ "amount": 249900, "currency": "INR", "receipt": "order_rcpt_1" }
```
```json
POST /v1/payments/{payment_id}/capture
{ "amount": 249900, "currency": "INR" }
```

## 13.1.9 Security Considerations

Never log raw card numbers/CVV anywhere, including debug logs (a common, serious PCI violation); implement 3D Secure (3DS)/OTP verification for card transactions to shift fraud liability and reduce chargeback risk; monitor for card-testing fraud patterns (many small transactions rapidly testing stolen card numbers).

## 13.1.10 Scalability Considerations

Payment gateway calls should never block core order-creation logic synchronously beyond the authorization step — use webhooks for asynchronous settlement/status updates rather than polling (Chapter 9.5.4's webhook patterns apply directly here).

## 13.1.11 KPIs & Analytics

Payment success rate (by method), chargeback rate (must stay below network thresholds, typically ~1%, to avoid processor penalties/account risk), average settlement time, COD-to-prepaid conversion trend, payment method mix by region/AOV tier.

## 13.1.12 Testing Scenarios & Edge Cases

Payment authorized but capture fails due to a subsequent network timeout (must reconcile, not silently lose the payment); duplicate webhook delivery for the same payment event (idempotency, Chapter 9.5.10); currency rounding edge cases in multi-currency transactions (Chapter 9.2.10).

## 13.1.13 Common Production Issues

> ⚠️ **Warning** — A payment authorized on the gateway side but the order-creation webhook/callback failing to process (due to a bug or timeout) results in a "ghost charge" — the customer is charged but sees no order. Always reconcile gateway transaction records against internal order records on a scheduled job to catch and resolve these automatically.

## 13.1.14 Best Practices

- Use tokenization and hosted payment fields to minimize PCI compliance scope.
- Reconcile gateway transaction records against internal orders on a recurring automated job, not just relying on real-time webhooks.
- Monitor chargeback rate continuously — approaching network thresholds risks processor account suspension.

## 13.1.15 Chapter Summary

- The payment method landscape spans cards, UPI, wallets, COD, EMI, and BNPL, with distinct regional emphasis (India vs. global).
- PCI DSS compliance is best achieved by architecturally avoiding raw card data exposure via tokenization/hosted fields, not by building custom secure storage.
- Chargebacks are materially more costly than standard refunds and require active rate monitoring to avoid processor-level penalties.

## 13.1.16 Interview Questions

1. Why is tokenization preferable to encrypting and storing card numbers directly, from a PCI compliance perspective?
2. What causes a "ghost charge" (customer charged, no order created) and how would you design reconciliation to catch it automatically?
3. Why does a rising chargeback rate pose a business risk beyond the direct cost of the disputed transactions?

## 13.1.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a scheduled reconciliation job (pseudocode) that compares gateway-reported successful transactions against internal order records over the last 24 hours, flagging any payment with no corresponding order for manual investigation.

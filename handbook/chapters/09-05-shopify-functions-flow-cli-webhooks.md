# Chapter 9.5 — Shopify: Functions, Flow, CLI & Webhooks

## 9.5.1 Shopify Functions

**Functions** let Shopify Plus merchants inject custom logic (compiled to WASM, commonly written in Rust or AssemblyScript/JS) directly into core Shopify processes — discounts (Chapter 9.3.1), shipping rate customization, payment method customization, and validation rules — without a full custom checkout build.

| Function Type | Use Case |
|---|---|
| Discount Functions | Custom discount logic beyond native rule builder |
| Shipping Discount Functions | Conditional free/discounted shipping logic |
| Payment Customization Functions | Hide/reorder payment methods based on cart contents |
| Delivery Customization Functions | Hide/reorder shipping methods based on conditions |
| Validation Functions | Block checkout completion based on custom business rules |
| Cart/Checkout Transform Functions | Modify cart line items (e.g., bundle expansion) |

## 9.5.2 Shopify Flow — Automation Engine

**Flow** is Shopify Plus's no-code automation tool: trigger → condition → action workflows for operational automation without custom code.

```mermaid
flowchart LR
    TRIGGER["Trigger:\nOrder Created"] --> COND{"Condition:\nOrder total > $500?"}
    COND -->|Yes| ACT1["Action:\nAdd tag 'high-value'"]
    COND -->|Yes| ACT2["Action:\nNotify Slack channel"]
    COND -->|No| ACT3["Action:\nNo action"]
```

Common Flow use cases: fraud-risk order tagging, automatic inventory reorder alerts, customer tagging for segmentation, automated approval workflows for B2B orders (Chapter 5.12.6).

## 9.5.3 Shopify CLI

The **Shopify CLI** is the primary developer tool for scaffolding and developing apps, themes, and Hydrogen storefronts locally, with live-reload against a connected development store.

```bash
# Scaffold a new app
shopify app init

# Start local development with live preview
shopify app dev

# Deploy a theme
shopify theme push

# Generate a new Function extension
shopify app generate extension --type=order_discounts
```

## 9.5.4 Webhooks

Webhooks notify external systems of store events in real time — the backbone of custom integrations (Chapter 6.2) and app architectures (Chapter 9.3.5).

```json
// Example: orders/create webhook payload (abridged)
{
  "id": 820982911946154508,
  "email": "customer@example.com",
  "total_price": "398.00",
  "line_items": [
    { "variant_id": 44551122, "quantity": 2, "price": "199.00" }
  ],
  "financial_status": "paid"
}
```

### Webhook Signature Verification (Security-Critical)

```python
import hmac, hashlib, base64

def verify_webhook(data, hmac_header, secret):
    digest = hmac.new(secret.encode('utf-8'), data, hashlib.sha256).digest()
    computed_hmac = base64.b64encode(digest)
    return hmac.compare_digest(computed_hmac, hmac_header.encode('utf-8'))
```

> ⚠️ **Warning** — Never process a webhook without verifying its HMAC signature first — an unverified webhook endpoint is a direct injection vector for spoofed orders, fraudulent refunds, or fake inventory updates (Chapter 6.2.7, Chapter 17).

## 9.5.5 Sequence Diagram: Function + Flow + Webhook Working Together

```mermaid
sequenceDiagram
    participant C as Customer
    participant CO as Checkout
    participant FN as Shopify Function
    participant ORD as Order Created
    participant FLOW as Shopify Flow
    participant APP as External App (via Webhook)

    C->>CO: Applies discount at checkout
    CO->>FN: Evaluate custom discount logic
    FN-->>CO: Discount applied
    CO->>ORD: Order created
    ORD->>FLOW: Trigger: Order Created
    FLOW->>FLOW: Evaluate conditions
    FLOW->>APP: Webhook fired to external system
    APP->>APP: Verify HMAC, process order
```

## 9.5.6 Security Considerations

Functions run in a sandboxed WASM runtime with strict execution time/resource limits (preventing a poorly-written Function from degrading checkout performance platform-wide); webhook endpoints must verify HMAC signatures and should be idempotent (Chapter 4.4.6) to handle Shopify's at-least-once delivery guarantee (duplicate webhook deliveries are possible and expected).

## 9.5.7 Scalability Considerations

Functions have strict execution time budgets (typically low milliseconds) enforced by Shopify — complex logic must be pre-computed/cached rather than performing heavy computation inline during checkout.

## 9.5.8 KPIs & Analytics

Function execution success/error rate, Flow automation trigger volume and failure rate, webhook delivery success rate and average processing latency on the receiving end.

## 9.5.9 Testing Scenarios & Edge Cases

Function timeout under complex cart conditions (must fail gracefully, not block checkout); duplicate webhook delivery (idempotency test); Flow condition logic with edge-case order data (e.g., $0 orders, fully-discounted orders).

## 9.5.10 Common Production Issues

> ⚠️ **Warning** — Webhook endpoints that aren't idempotent will process a duplicate delivery as a second event (e.g., double-counting an order in an external analytics system) since Shopify's webhook delivery is at-least-once, not exactly-once.

## 9.5.11 Best Practices

- Always verify webhook HMAC signatures before processing.
- Design webhook receivers to be idempotent using the event/order ID as a deduplication key.
- Keep Function logic lightweight and side-effect-free (pure computation) given strict execution time limits.

## 9.5.12 Chapter Summary

- Functions, Flow, CLI, and Webhooks together form Shopify Plus's extensibility and automation toolkit, covering custom business logic, no-code automation, developer tooling, and real-time event integration respectively.
- Webhook signature verification and idempotent processing are non-negotiable security/reliability requirements.
- Functions' strict execution limits require lightweight, pre-computed logic rather than heavy inline computation.

## 9.5.13 Interview Questions

1. Why must webhook receivers be idempotent, and how would you implement deduplication using the order/event ID?
2. What's the difference between what a Shopify Function and a Shopify Flow automation can each accomplish?
3. Why do Shopify Functions run in a sandboxed WASM runtime with strict time limits, and what design constraint does that impose on Function logic?

## 9.5.14 Hands-On Exercise

> 🧪 **Try It Yourself** — Write a webhook receiver (in any language) that verifies the HMAC signature of an incoming `orders/create` webhook payload and rejects unverified requests with a 401 response.

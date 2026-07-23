# Chapter 4.11 — Notifications, Customer Support, Ticketing & Chat

## 4.11.1 Notifications

### What Is It / Why Needed
Transactional and marketing notifications (email, SMS, push, WhatsApp) keep customers informed at every order lifecycle stage and are a major driver of trust and reduced support ticket volume.

### Core Notification Events

| Event | Channel(s) | Timing |
|---|---|---|
| Order confirmation | Email, SMS | Immediate |
| Payment failed | Email, SMS | Immediate |
| Shipment dispatched | Email, SMS, Push | On fulfillment |
| Out for delivery | SMS, Push | Day of delivery |
| Delivered | Email, Push | On delivery confirmation |
| Return/refund status updates | Email | On each status change |
| Abandoned cart | Email, SMS | 1hr, 24hr, 72hr (typical cadence) |
| Back-in-stock alert | Email, Push | When restocked |

### Architecture
```mermaid
flowchart LR
    A[Domain Event\ne.g. order.created] --> B[Notification Service]
    B --> C{Channel Router}
    C --> D[Email Provider\nSendGrid/Postmark]
    C --> E[SMS Provider\nTwilio/local gateway]
    C --> F[Push Notification Service]
    C --> G[WhatsApp Business API]
```

### Database Design
```sql
CREATE TABLE notification_templates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_type VARCHAR(50), -- 'order_confirmed', 'shipment_dispatched'
    channel VARCHAR(20),    -- 'email', 'sms', 'push', 'whatsapp'
    template_body TEXT
);

CREATE TABLE notification_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id),
    event_type VARCHAR(50),
    channel VARCHAR(20),
    status VARCHAR(20), -- sent, delivered, failed, bounced
    sent_at TIMESTAMPTZ DEFAULT now()
);
```

### Best Practices & Common Issues
> ⚠️ **Warning** — Notification storms: a bulk order-status update job (e.g., correcting 10,000 orders) firing individual customer notifications can look like a fraud/error event to email/SMS providers and get the sending domain/number flagged or rate-limited. Batch-corrections should suppress customer-facing notifications or use dedicated bulk-safe templates.

## 4.11.2 Customer Support & Ticketing

### What Is It / Why Needed
A structured system for logging, routing, and resolving customer issues (order problems, product questions, complaints) tied to order/customer context.

### Workflow
```mermaid
flowchart TD
    A[Customer contacts support\n- email/chat/phone] --> B[Ticket created]
    B --> C{Auto-categorization}
    C --> D[Routed to appropriate team/agent]
    D --> E[Agent responds - linked to order/customer history]
    E --> F{Resolved?}
    F -->|Yes| G[Ticket closed + CSAT survey]
    F -->|No| H[Escalated to senior agent/manager]
```

### Database Design
```sql
CREATE TABLE support_tickets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id),
    order_id UUID REFERENCES orders(id),
    subject VARCHAR(255),
    category VARCHAR(50), -- 'shipping_delay', 'product_defect', 'refund_request'
    priority VARCHAR(10), -- low, medium, high, urgent
    status VARCHAR(20) DEFAULT 'open',
    assigned_agent_id UUID,
    created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE ticket_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ticket_id UUID REFERENCES support_tickets(id),
    sender_type VARCHAR(10), -- 'customer', 'agent', 'system'
    body TEXT,
    created_at TIMESTAMPTZ DEFAULT now()
);
```

## 4.11.3 Live Chat & Chatbots

Real-time chat (human or AI-assisted) reduces resolution time for straightforward queries (order status, return eligibility) and can escalate complex issues to human agents.

```mermaid
sequenceDiagram
    participant C as Customer
    participant BOT as Chatbot
    participant AGENT as Human Agent

    C->>BOT: "Where is my order #1234?"
    BOT->>BOT: Intent recognition + order lookup
    BOT-->>C: "Your order is out for delivery, expected today by 6 PM"
    C->>BOT: "I want a refund instead"
    BOT->>BOT: Detects complex/negative intent
    BOT->>AGENT: Escalate with full conversation context
    AGENT-->>C: Takes over conversation
```

## 4.11.4 Security Considerations

- Verify customer identity before disclosing order/PII details in chat/support (a common social engineering vector — attackers impersonate customers to extract address/payment info or hijack orders).
- Encrypt ticket attachments (e.g., photos of damaged products) at rest, and restrict access to assigned agents only.

## 4.11.5 Scalability Considerations

- Route notification sending through a queue (not synchronous inline sending during checkout) so a slow email/SMS provider never blocks order placement.
- Support ticketing systems should index by customer/order for fast historical lookup as ticket volume grows into the millions.

## 4.11.6 KPIs & Analytics

- **First Response Time (FRT)** and **Average Resolution Time**
- **CSAT (Customer Satisfaction Score)** and **NPS**
- **Ticket volume by category** (identifies systemic product/process issues)
- **Notification delivery rate** and **bounce/failure rate**
- **Self-service deflection rate** (% of queries resolved by bot/FAQ without human agent)

## 4.11.7 Testing Scenarios & Edge Cases

- Notification failure (bounced email) — must be logged and, where critical (e.g., order confirmation), retried via fallback channel (SMS).
- Ticket created for an order that was later cancelled/refunded — context must remain consistent and accessible.
- Chatbot escalation losing conversation context when handed to a human agent (common and frustrating failure mode).
- High-priority ticket (e.g., "wrong item + already charged twice") not being correctly auto-prioritized.

## 4.11.8 Common Production Issues

> ⚠️ **Warning** — Support agents needing to log into multiple disconnected systems (OMS, payment gateway, shipping carrier) to resolve one ticket, dramatically increasing resolution time. Best-in-class support tooling surfaces order/payment/shipping status directly within the ticket view via API integration.

## 4.11.9 Best Practices

- Auto-attach relevant order/customer context to every ticket at creation to minimize agent lookup time.
- Use a tiered notification retry/fallback strategy (email fails → try SMS) for critical transactional messages.
- Continuously feed support ticket category trends back into product/ops teams as a quality signal.

## 4.11.10 Chapter Summary

- Notifications, support ticketing, and chat form the customer-facing safety net around the order lifecycle.
- Notification sending must be asynchronous/queued and protected against "notification storms" from bulk operations.
- Support tooling effectiveness is largely determined by how much order/customer context is automatically surfaced to agents.

## 4.11.11 Interview Questions

1. Why should transactional notifications be sent via an asynchronous queue rather than synchronously during checkout?
2. Design a fallback strategy for critical notifications (e.g., order confirmation) when the primary channel (email) fails.
3. What identity verification steps would you require before an agent discloses order details in a support chat, and why?

## 4.11.12 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a notification template and channel-routing policy for the "shipment delayed" event, including what information to include, which channels to use, and how to avoid notification fatigue if the delay updates multiple times.

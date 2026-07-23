# Chapter 4.4 — Cart, Wishlist & Checkout

## 4.4.1 What Are Cart, Wishlist & Checkout?

- **Cart** — a temporary, mutable collection of items a customer intends to purchase.
- **Wishlist** — a persistent, non-transactional collection of items a customer wants to save for later (no inventory commitment).
- **Checkout** — the guided process converting a cart into a confirmed, paid order.

## 4.4.2 Business Problem Solved

Cart and checkout are the highest-leverage conversion points in the entire customer journey — even small friction (extra form fields, slow load times, unexpected costs) causes measurable revenue loss. Cart abandonment averages 60–80% industry-wide, making this the most scrutinized module for CRO (conversion rate optimization).

## 4.4.3 Workflow

```mermaid
flowchart TD
    A[Add to Cart] --> B[Cart Page - Review/Edit Quantities]
    B --> C[Proceed to Checkout]
    C --> D[Contact Info + Shipping Address]
    D --> E[Shipping Method Selection]
    E --> F[Payment Method Selection]
    F --> G[Order Review]
    G --> H[Place Order]
    H --> I{Payment Success?}
    I -->|Yes| J[Order Created + Confirmation]
    I -->|No| K[Retry / Alternate Payment]
```

## 4.4.4 Database Design

```sql
CREATE TABLE carts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES customers(id), -- nullable for guest
    session_token VARCHAR(255),
    currency VARCHAR(3),
    created_at TIMESTAMPTZ DEFAULT now(),
    expires_at TIMESTAMPTZ
);

CREATE TABLE cart_line_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cart_id UUID REFERENCES carts(id) ON DELETE CASCADE,
    variant_id UUID REFERENCES variants(id),
    quantity INT NOT NULL CHECK (quantity > 0),
    price_at_add DECIMAL(12,2) NOT NULL -- price snapshot to detect changes
);

CREATE TABLE wishlists (
    customer_id UUID REFERENCES customers(id),
    variant_id UUID REFERENCES variants(id),
    added_at TIMESTAMPTZ DEFAULT now(),
    PRIMARY KEY (customer_id, variant_id)
);

CREATE TABLE checkouts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cart_id UUID REFERENCES carts(id),
    shipping_address JSONB,
    billing_address JSONB,
    shipping_method_id UUID,
    payment_status VARCHAR(20) DEFAULT 'pending',
    order_id UUID REFERENCES orders(id)
);
```

## 4.4.5 API Example — Shopify Storefront API: Cart Creation

```graphql
mutation cartCreate($input: CartInput!) {
  cartCreate(input: $input) {
    cart {
      id
      checkoutUrl
      totalQuantity
      cost { totalAmount { amount currencyCode } }
    }
    userErrors { field message }
  }
}
```

```json
{
  "input": {
    "lines": [
      { "merchandiseId": "gid://shopify/ProductVariant/44551122", "quantity": 2 }
    ]
  }
}
```

## 4.4.6 Sequence Diagram: Add-to-Cart Through Order Placement

```mermaid
sequenceDiagram
    participant C as Customer
    participant WEB as Storefront
    participant CART as Cart Service
    participant CO as Checkout Service
    participant PAY as Payment Gateway
    participant OMS as Order Service

    C->>WEB: Add to cart
    WEB->>CART: createOrUpdateCart(variant, qty)
    CART-->>WEB: Cart state + totals
    C->>WEB: Proceed to checkout
    WEB->>CO: Initialize checkout (address, shipping)
    CO-->>WEB: Available shipping methods + totals
    C->>WEB: Select payment, place order
    WEB->>PAY: Authorize payment
    PAY-->>WEB: Payment result
    WEB->>OMS: Create order (idempotency key)
    OMS-->>C: Order confirmation
```

> 💡 **Tip** — Order creation from checkout must be **idempotent** (using an idempotency key tied to the checkout session) so that a network retry or double-click on "Place Order" does not create duplicate orders/charges.

## 4.4.7 Guest vs. Account Checkout

| Mode | Pros | Cons |
|---|---|---|
| Guest checkout | Lower friction, higher conversion | No saved data, harder retention/remarketing |
| Account-required | Enables saved addresses/payment, order history, loyalty | Adds signup friction, can increase abandonment |
| Account creation post-purchase (Shopify default pattern) | Best of both — low friction + retention opportunity | Requires well-timed prompt, not mandatory |

## 4.4.8 Security Considerations

- PCI DSS scope — card data must never touch merchant servers directly; use gateway-hosted fields/tokens (Chapter 13).
- Cart/checkout APIs must validate price and stock server-side at order placement, not just at add-to-cart time (prices/stock can change between cart creation and checkout completion).
- Protect against cart manipulation (e.g., tampering with quantity or price parameters in API requests).

## 4.4.9 Scalability & Performance

- Carts should be stored in a fast key-value store (Redis) for guest sessions, with periodic persistence to durable storage for logged-in customers.
- Checkout page performance directly impacts conversion — target sub-2-second load times; this is a top Core Web Vitals concern (Chapter 18, QA).

## 4.4.10 KPIs & Analytics

- **Cart abandonment rate**
- **Checkout completion rate** (checkout started → order placed)
- **Average time-to-checkout**
- **Step-by-step funnel drop-off** (address → shipping → payment → confirm)
- **Wishlist-to-purchase conversion rate**

## 4.4.11 Testing Scenarios & Edge Cases

- Price change between add-to-cart and checkout (should reflect current price, with clear messaging to the customer).
- Item goes out of stock while in another customer's cart (must be caught at checkout, not just add-to-cart).
- Double-submit of "Place Order" button (network retry, double-click) must not create duplicate orders.
- Cart with mixed shippable and digital (non-shippable) items — shipping method selection logic must adapt.
- Currency/locale switch mid-session — cart totals must recalculate correctly.

## 4.4.12 Common Production Issues

> ⚠️ **Warning** — **Zombie carts**: abandoned carts holding soft inventory reservations indefinitely, artificially suppressing available-to-sell stock. Mitigate with cart expiration and reservation TTLs (Chapter 4.2).

## 4.4.13 Best Practices

- Persist wishlists server-side for logged-in users (not just local storage) so they sync across devices.
- Show shipping cost and estimated delivery date as early as possible (ideally on the cart page) to reduce surprise-cost abandonment — the single largest reported cause of cart abandonment in industry surveys.
- Auto-save cart contents across sessions/devices for logged-in customers.

## 4.4.14 Chapter Summary

- Cart and wishlist differ fundamentally: cart implies inventory intent/soft reservation, wishlist does not.
- Checkout must always re-validate price and stock server-side and use idempotent order creation.
- Cart abandonment is most often driven by unexpected costs revealed late in checkout — surface shipping/tax early.

## 4.4.15 Interview Questions

1. Why should wishlist additions never trigger an inventory reservation, while cart additions might?
2. How would you design idempotent order creation to survive a customer double-clicking "Place Order" on a slow connection?
3. What's the single most impactful UX change most stores could make to reduce cart abandonment, based on industry data?

## 4.4.16 Hands-On Exercise

> 🧪 **Try It Yourself** — Build a simple idempotency key scheme: given a checkout session ID, design the request/response contract so that submitting "Place Order" twice with the same session never creates two orders. Test it by simulating two rapid duplicate requests.

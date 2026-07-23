# Chapter 6.3 — Inventory Sync, Order Routing, Click & Collect, Ship-from-Store & Endless Aisle

## 6.3.1 Inventory Synchronization Patterns

See Chapter 6.1.4 for sync latency tiers. This chapter covers the specific omnichannel fulfillment patterns those sync mechanisms enable.

## 6.3.2 Order Routing

**Order routing** determines which fulfillment node (warehouse, store, dark store) should fulfill a given order, optimizing for cost, speed, and inventory availability.

```mermaid
flowchart TD
    A[Order Placed] --> B[Routing Engine Evaluates]
    B --> C{Nearest node with stock?}
    C -->|Store within delivery radius| D[Ship-from-Store]
    C -->|No nearby store stock| E[Regional Warehouse]
    C -->|Neither available| F[Backorder / Split Shipment]
    D --> G[Fulfillment]
    E --> G
```

Routing algorithms typically weigh: distance to customer, current inventory level (avoiding depleting a store's walk-in stock too aggressively), fulfillment cost, and promised delivery SLA.

## 6.3.3 Click & Collect (Buy Online, Pick Up In Store — BOPIS)

```mermaid
sequenceDiagram
    participant C as Customer
    participant WEB as Website/App
    participant STORE as Store System
    participant STAFF as Store Staff

    C->>WEB: Order online, select "Pick up at Store X"
    WEB->>STORE: Check real-time store inventory
    STORE-->>WEB: Confirmed available
    WEB-->>C: Order confirmed, ready in 2 hours
    STORE->>STAFF: Pick and stage order
    STAFF->>STORE: Mark "Ready for pickup"
    STORE-->>C: Notification - ready for pickup
    C->>STORE: Arrives, verifies identity/order number
    STAFF->>STORE: Mark "Collected"
```

**Business value:** Drives footfall into physical stores (upsell opportunity), avoids shipping cost, and satisfies same-day need without delivery logistics.

## 6.3.4 Ship-from-Store

Using store inventory (not just warehouse inventory) to fulfill online orders — effectively treating each store as a micro-fulfillment center. Requires real-time store-level inventory visibility and in-store staff trained on pick/pack/ship processes.

> ⚠️ **Warning** — Ship-from-store without careful safety-stock buffers can deplete walk-in customer-facing inventory, causing in-store stockouts and lost in-person sales. Set per-store reserve thresholds before allowing online orders to draw from store stock.

## 6.3.5 Endless Aisle

In-store kiosks/staff tools allowing customers to order out-of-stock (in that specific store) items from the broader online/warehouse catalog for home delivery or in-store pickup — turning a potential lost sale (item not on the shelf) into a captured sale.

```mermaid
flowchart LR
    A[Customer in Store] --> B{Item on shelf?}
    B -->|Yes| C[Standard In-Store Purchase]
    B -->|No| D[Staff Uses Endless Aisle Kiosk/Tablet]
    D --> E[Order from Full Online Catalog]
    E --> F[Ship to Home or Pickup Later]
```

## 6.3.6 Database Design — Fulfillment Node Routing

```sql
CREATE TABLE fulfillment_nodes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255),
    type VARCHAR(20), -- warehouse, store, dark_store
    latitude DECIMAL(9,6),
    longitude DECIMAL(9,6),
    supports_ship_from_store BOOLEAN DEFAULT false,
    supports_click_collect BOOLEAN DEFAULT false
);

CREATE TABLE order_fulfillment_assignments (
    order_id UUID REFERENCES orders(id),
    node_id UUID REFERENCES fulfillment_nodes(id),
    fulfillment_type VARCHAR(20), -- ship_from_warehouse, ship_from_store, click_collect
    assigned_at TIMESTAMPTZ DEFAULT now()
);
```

## 6.3.7 Security Considerations

Click & collect pickup verification (ID/order number check) prevents pickup fraud; ship-from-store staff access to online order details must be scoped (Chapter 4.6) to avoid exposing full customer PII beyond what's needed to fulfill.

## 6.3.8 Scalability & Performance

Order routing decisions must be computed in near-real-time at checkout (to show accurate delivery estimates) — pre-compute/cache node-distance calculations and combine with real-time inventory lookups rather than doing full geo-computation synchronously on every request.

## 6.3.9 KPIs & Analytics

Click & collect conversion/attach rate, ship-from-store fulfillment cost vs. warehouse fulfillment cost, endless aisle capture rate (in-store stockout conversions), average pickup time (order-ready to customer-collected).

## 6.3.10 Testing Scenarios & Edge Cases

Store inventory depleted by ship-from-store orders right before a walk-in customer wants the same item; click & collect order never picked up (needs a restock/expiry policy); endless aisle order placed for an item that's also out of stock online (must gracefully fall back or backorder).

## 6.3.11 Common Production Issues

> ⚠️ **Warning** — Store staff manually double-counting inventory during ship-from-store fulfillment (marking an item "picked" in the online system while it's still physically on the shelf temporarily), causing brief phantom-stock windows exploitable by concurrent orders.

## 6.3.12 Best Practices

- Set explicit safety-stock reserve percentages per store before allowing ship-from-store draw-down.
- Auto-expire unclaimed click & collect orders after a defined window (e.g., 5-7 days) with automatic refund and restock.
- Equip endless aisle kiosks with the same real-time inventory visibility as the main website, not a stale/cached subset.

## 6.3.13 Chapter Summary

- Order routing, click & collect, ship-from-store, and endless aisle are the four core mechanisms turning store inventory into an omnichannel fulfillment asset.
- Each requires real-time, per-location inventory visibility and careful safety-stock management to avoid cannibalizing walk-in sales.
- These capabilities are the primary business case for investing in unified, real-time inventory architecture (Chapter 6.1).

## 6.3.14 Interview Questions

1. How would you set safety-stock thresholds to prevent ship-from-store fulfillment from depleting walk-in customer inventory?
2. Design the order routing decision logic weighing distance, inventory availability, and fulfillment cost for a new order.
3. What happens, system-wise, when a click & collect order is never picked up within the promised window?

## 6.3.15 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a routing algorithm (pseudocode) that, given a customer's address and a list of fulfillment nodes with their inventory levels and distances, selects the optimal fulfillment node balancing delivery speed and cost, with a safety-stock reserve check for store nodes.

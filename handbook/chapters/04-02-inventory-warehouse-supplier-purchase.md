# Chapter 4.2 — Inventory, Warehouse, Supplier & Purchase

## 4.2.1 What Is Inventory Management?

Inventory management tracks the quantity, location, and status of every sellable unit across all fulfillment locations, ensuring the storefront never sells what cannot be delivered.

## 4.2.2 Business Problem Solved

Without accurate, real-time inventory, businesses either **oversell** (accept orders they can't fulfill, damaging trust and incurring refund/logistics cost) or **undersell** (hide available stock, losing revenue due to overly conservative buffers).

## 4.2.3 Core Concepts

| Concept | Definition |
|---|---|
| **On-hand quantity** | Physical stock present at a location |
| **Available-to-sell (ATS)** | On-hand minus reserved/committed minus safety buffer |
| **Reserved/Committed** | Stock allocated to open orders not yet shipped |
| **Safety stock** | Buffer quantity held back from sale to absorb demand variance |
| **Reorder point** | Inventory level triggering a new purchase order |
| **Warehouse/Location** | A physical or virtual node holding inventory |
| **Stock transfer** | Movement of inventory between locations |
| **Cycle count** | Periodic partial physical inventory audit for accuracy |

## 4.2.4 Workflow

```mermaid
flowchart TD
    A[Supplier Purchase Order Created] --> B[Goods Received at Warehouse]
    B --> C[Put-away / Bin Location Assigned]
    C --> D[On-hand Inventory Updated]
    D --> E{Customer Order Placed}
    E --> F[Inventory Reserved/Committed]
    F --> G[Pick, Pack]
    G --> H[Ship - On-hand Decremented]
    H --> I{Return?}
    I -->|Yes| J[Restock or Quarantine]
    I -->|No| K[Cycle Complete]
```

## 4.2.5 Internal Architecture — Multi-Location Inventory

```mermaid
erDiagram
    VARIANT ||--o{ INVENTORY_LEVEL : "tracked at"
    LOCATION ||--o{ INVENTORY_LEVEL : holds
    INVENTORY_LEVEL ||--o{ INVENTORY_MOVEMENT : logs
    SUPPLIER ||--o{ PURCHASE_ORDER : issues
    PURCHASE_ORDER ||--o{ PURCHASE_ORDER_LINE : contains
    PURCHASE_ORDER_LINE }o--|| VARIANT : references

    INVENTORY_LEVEL {
        uuid id PK
        uuid variant_id FK
        uuid location_id FK
        int on_hand
        int reserved
        int safety_stock
        int available_to_sell
    }
    LOCATION {
        uuid id PK
        string name
        string type
    }
    PURCHASE_ORDER {
        uuid id PK
        uuid supplier_id FK
        string status
        date expected_date
    }
```

## 4.2.6 Database Design

```sql
CREATE TABLE locations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255),
    type VARCHAR(30) -- warehouse, dark_store, retail_store
);

CREATE TABLE inventory_levels (
    variant_id UUID REFERENCES variants(id),
    location_id UUID REFERENCES locations(id),
    on_hand INT NOT NULL DEFAULT 0,
    reserved INT NOT NULL DEFAULT 0,
    safety_stock INT NOT NULL DEFAULT 0,
    PRIMARY KEY (variant_id, location_id)
);
-- available_to_sell computed as: on_hand - reserved - safety_stock

CREATE TABLE inventory_movements (
    id BIGSERIAL PRIMARY KEY,
    variant_id UUID REFERENCES variants(id),
    location_id UUID REFERENCES locations(id),
    delta INT NOT NULL,           -- positive = inbound, negative = outbound
    reason VARCHAR(50) NOT NULL,  -- 'sale', 'return', 'transfer', 'adjustment', 'purchase_receipt'
    reference_id UUID,            -- order_id, transfer_id, po_id
    created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE purchase_orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    supplier_id UUID REFERENCES suppliers(id),
    status VARCHAR(20) DEFAULT 'draft', -- draft, submitted, partially_received, received, cancelled
    expected_date DATE
);
```

> 💡 **Tip** — Always model inventory changes as an **append-only movement log** (`inventory_movements`), with the current `on_hand`/`reserved` values derived or cached from it. This gives you a full audit trail for reconciliation, essential when disputes arise ("why does the system say 0 stock when the warehouse team counted 5?").

## 4.2.7 API Example — Inventory Adjustment (Shopify Admin API)

```graphql
mutation inventoryAdjustQuantities($input: InventoryAdjustQuantitiesInput!) {
  inventoryAdjustQuantities(input: $input) {
    inventoryAdjustmentGroup { createdAt reason }
    userErrors { field message }
  }
}
```

```json
{
  "input": {
    "reason": "correction",
    "name": "available",
    "changes": [
      {
        "delta": -3,
        "inventoryItemId": "gid://shopify/InventoryItem/44551122",
        "locationId": "gid://shopify/Location/998877"
      }
    ]
  }
}
```

## 4.2.8 Sequence Diagram: Order Reservation & Fulfillment

```mermaid
sequenceDiagram
    participant C as Customer
    participant OMS as Order Service
    participant INV as Inventory Service
    participant WMS as Warehouse
    participant SHIP as Shipping Carrier

    C->>OMS: Place order (variant X, qty 2)
    OMS->>INV: Reserve(variant X, qty 2, location=nearest)
    INV-->>OMS: Reserved (ATS decremented)
    OMS-->>C: Order confirmed
    OMS->>WMS: Fulfillment request
    WMS->>WMS: Pick & pack
    WMS->>INV: Commit deduction (on_hand -2, reserved -2)
    WMS->>SHIP: Handover package
    SHIP-->>C: Tracking number
```

## 4.2.9 Merchant / Admin Flow

```
Admin → Inventory
   1. View stock levels per location
   2. Create Purchase Order to supplier for low-stock items
   3. Receive shipment → goods marked "received" → on_hand incremented
   4. Transfer stock between locations as needed
   5. Run cycle counts periodically to reconcile system vs. physical counts
```

## 4.2.10 Security Considerations

- Inventory adjustment endpoints must be restricted to authorized roles (warehouse staff, inventory managers) — see Chapter 4.6 (Role Management).
- Log every manual adjustment with user attribution for audit/fraud prevention (e.g., detecting staff manually inflating stock to enable unauthorized sales).

## 4.2.11 Scalability & Performance

- High-velocity SKUs (quick commerce, flash sales) need low-latency, often in-memory (Redis) inventory reservation with periodic reconciliation against the durable database, rather than synchronous DB row-locking on every request.
- Multi-location inventory queries ("nearest location with stock") benefit from geo-indexed caches to avoid expensive joins at request time.

## 4.2.12 KPIs & Analytics

- **Inventory turnover ratio** (COGS ÷ average inventory value)
- **Stockout rate** (% of time a SKU is unavailable when demand exists)
- **Sell-through rate**
- **Inventory accuracy** (system count vs. physical count, from cycle counts)
- **Days of Inventory on Hand (DOH)**

## 4.2.13 Testing Scenarios & Edge Cases

- Two concurrent orders for the last unit of a variant — only one should succeed (race condition test).
- Order cancelled after reservation but before fulfillment — reserved quantity must be released back to ATS.
- Inventory transfer in-transit — stock should be neither at source nor destination's sellable ATS during transit (or explicitly modeled as "in-transit" state depending on business rules).
- Return received but item damaged — should not automatically re-add to sellable inventory.

## 4.2.14 Common Production Issues

> ⚠️ **Warning** — **Oversell due to reservation timeout gaps**: if a cart reservation expires (e.g., after 10 minutes of inactivity) but the release job runs late, ATS can be understated temporarily — but if the release logic double-fires, it can overstate ATS and cause overselling. Idempotent, exactly-once release logic is critical.

> ⚠️ **Warning** — **Multi-channel oversell**: a SKU sold simultaneously on the website, a marketplace, and in-store (POS) requires real-time sync across all three; a 15-minute batch sync window is a common root cause of marketplace overselling penalties.

## 4.2.15 Best Practices

- Treat inventory as an event-sourced ledger, not just a mutable counter.
- Set per-channel safety stock buffers for high-velocity/multi-channel SKUs to absorb sync latency.
- Automate reorder point calculations using historical velocity + lead time, not static thresholds.

## 4.2.16 Chapter Summary

- Inventory management balances on-hand, reserved, and safety stock to compute available-to-sell, the number that actually governs storefront availability.
- An append-only movement log is the most robust design pattern for auditability and reconciliation.
- Multi-channel and multi-location inventory sync latency is the most common real-world cause of overselling.

## 4.2.17 Interview Questions

1. Explain the difference between on-hand, reserved, and available-to-sell quantities, and why conflating them causes bugs.
2. How would you design inventory reservation to prevent overselling under high concurrency (e.g., a flash sale)?
3. Why is an append-only inventory movement log preferable to simply updating a single "quantity" column?
4. What causes marketplace overselling penalties in a multi-channel retail business, and how would you architect a fix?

## 4.2.18 Hands-On Exercises

> 🧪 **Try It Yourself** — Simulate a race condition: write pseudocode for two concurrent "place order" requests for the last unit of stock, and show how a naive (non-transactional) implementation allows both to succeed. Then fix it using row-level locking or an atomic decrement operation.

> 🧪 **Try It Yourself** — Design a reorder point formula given: average daily sales velocity, supplier lead time (days), and desired safety stock (days of cover). Compute it for a SKU selling 20 units/day with a 7-day lead time and a 3-day safety buffer.

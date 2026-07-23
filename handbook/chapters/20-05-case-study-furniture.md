# Chapter 20.5 — Case Study: Furniture Retailer

## 20.5.1 Business Requirements

**"HomeCraft"** sells furniture via showroom + online, requiring freight/LTL shipping integration, AR room-visualization, made-to-order (custom upholstery) manufacturing workflows, and white-glove delivery scheduling.

## 20.5.2 Functional Modules

Catalog with AR/3D assets and dimension specs (Chapter 5.6), freight shipping integration, delivery scheduling, made-to-order manufacturing queue, showroom-online omnichannel inventory (Chapter 6.1).

## 20.5.3 Architecture Diagram

```mermaid
flowchart TB
    WEB[Storefront + AR Viewer] --> ORD[Order Service]
    ORD --> STOCK{In Stock or Made-to-Order?}
    STOCK -->|In stock| WH[Warehouse]
    STOCK -->|Made-to-order| MFG[Manufacturing Queue]
    WH --> FREIGHT[Freight/LTL Carrier API]
    MFG --> FREIGHT
    FREIGHT --> SCHED[Delivery Scheduling Service]
    SCHED --> WG[White-Glove Delivery + Assembly]
    SHOWROOM[Showroom POS] --> ORD
```

## 20.5.4 Database Design

```sql
CREATE TABLE manufacturing_orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_line_item_id UUID REFERENCES order_line_items(id),
    customization_spec JSONB, -- fabric, color, dimensions
    status VARCHAR(20) DEFAULT 'queued', -- queued, in_production, ready_to_ship
    estimated_completion DATE
);

CREATE TABLE delivery_schedules (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders(id),
    scheduled_window_start TIMESTAMPTZ,
    scheduled_window_end TIMESTAMPTZ,
    requires_assembly BOOLEAN DEFAULT false
);
```

## 20.5.5 API Flow — Made-to-Order Fulfillment

```mermaid
sequenceDiagram
    participant C as Customer
    participant ORD as Order Service
    participant MFG as Manufacturing Queue
    participant FREIGHT as Freight Carrier
    participant SCHED as Scheduling

    C->>ORD: Orders custom sofa (fabric, dimensions)
    ORD->>MFG: Create manufacturing order
    MFG-->>C: Estimated completion: 4-6 weeks
    MFG->>MFG: Production complete
    MFG->>FREIGHT: Book freight pickup
    FREIGHT->>SCHED: Coordinate delivery window with customer
    SCHED-->>C: Confirm delivery date/time + white-glove details
```

## 20.5.6 Customer / Admin / Seller Journey

**Customer:** Uses AR "view in room" tool → configures custom upholstery → receives manufacturing timeline estimate (not immediate fulfillment) → schedules delivery window → white-glove delivery/assembly.
**Admin:** Monitors manufacturing queue capacity, coordinates freight carrier relationships, manages showroom-to-online inventory consistency.
**Showroom Staff:** Uses POS integrated with online catalog/inventory (Chapter 6.1) to write up in-showroom orders that may ship from the same warehouse network.

## 20.5.7 Warehouse / Inventory / Payment / Shipping / Return Flow

In-stock items fulfill from warehouse via freight; made-to-order items skip warehouse holding and go directly from manufacturing to freight dispatch; payment typically requires a deposit at order + balance before manufacturing/dispatch for custom orders; returns of minor-defect items often resolved via partial refund rather than costly reverse freight (Chapter 5.6.9).

## 20.5.8 Technology Stack

BigCommerce or Shopify Plus with freight-shipping apps, AR/3D visualization SDK (e.g., a WebAR provider), custom manufacturing-order-queue system integrated with the commerce platform via API/webhooks, freight carrier API integration.

## 20.5.9 Scalability Strategy

Add regional warehouses to reduce freight cost/time as volume grows in new geographies (Chapter 5.6.11); expand manufacturing capacity/partners as made-to-order demand grows; extend AR visualization to more SKUs based on conversion-lift data.

## 20.5.10 Security

Standard e-commerce security; deposit/balance payment flow requires careful reconciliation to avoid double-charging or under-charging on manufacturing completion.

## 20.5.11 Monitoring

Manufacturing queue lead-time accuracy (promised vs. actual), damage-in-transit rate by carrier/route (Chapter 5.6.13), AR engagement-to-conversion correlation.

## 20.5.12 Estimated Cost Profile

Freight/LTL shipping is the dominant logistics cost; manufacturing partner/production cost for made-to-order lines; AR/3D asset creation cost per SKU (a one-time investment amortized over the SKU's catalog lifetime).

## 20.5.13 Risks

Manufacturing lead-time overruns damaging customer trust if not proactively communicated; freight damage claims process friction; showroom-online inventory desync causing a showroom sale to conflict with an online reservation of the same physical unit.

## 20.5.14 Best Practices Applied

Distinct order paths for in-stock vs. made-to-order items (Chapter 5.6.15); AR visualization to reduce pre-purchase uncertainty and returns (Chapter 5.6.19); delivery window scheduling rather than assuming immediate dispatch (Chapter 5.6.21).

## 20.5.15 Chapter Summary

This case study applies Chapter 5.6's furniture-specific freight, AR, and made-to-order patterns into a complete showroom + online omnichannel architecture.

## 20.5.16 Interview Questions

1. How would you design the order state machine to handle both in-stock and made-to-order items within the same customer order?
2. What's the tradeoff between issuing a partial refund versus processing a full freight return for a furniture item with a minor cosmetic defect?

## 20.5.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a customer communication schedule (email/SMS touchpoints) for a made-to-order furniture purchase from order placement through delivery, covering realistic manufacturing delay scenarios.

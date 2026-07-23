# Chapter 9.1 — Shopify: Store Setup, Catalog & Inventory

## 9.1.1 Shopify Plans Overview

| Plan | Target | Key Capability Ceiling |
|---|---|---|
| Basic/Starter | New/small merchants | Core storefront, limited staff accounts |
| Shopify / Grow | Growing SMB | More staff accounts, better rates, reports |
| Advanced | Scaling mid-market | Advanced reporting, third-party calculated shipping rates |
| **Shopify Plus** | Enterprise | Checkout Extensibility, Functions, B2B, multi-store Organization, dedicated support, higher API limits |

## 9.1.2 Store Setup Workflow

```mermaid
flowchart TD
    A[Create Shopify Store] --> B[Configure General Settings\n- currency, timezone, legal pages]
    B --> C[Add Products/Catalog]
    C --> D[Configure Payments\n- Shopify Payments or 3rd-party gateway]
    D --> E[Configure Shipping Zones/Rates]
    E --> F[Configure Taxes]
    F --> G[Choose/Customize Theme]
    G --> H[Set Up Domain]
    H --> I[Test Checkout - Test Mode]
    I --> J[Go Live]
```

## 9.1.3 Catalog in Shopify

Shopify's catalog model matches Chapter 4.1's generic model closely: **Product → Options (up to 3, or 250+ with newer variant limits) → Variants**, plus **Collections** (Manual or Smart/Automated based on rule conditions).

### Smart Collection Rule Example
```json
{
  "title": "Summer Sale",
  "rules": [
    { "column": "tag", "relation": "equals", "condition": "summer" },
    { "column": "variant_price", "relation": "less_than", "condition": "50" }
  ],
  "disjunctive": false
}
```

> 💡 **Tip** — `disjunctive: false` means all rules must match (AND logic); `true` means any rule matching is sufficient (OR logic) — a frequent point of merchant confusion when a Smart Collection includes unexpected products.

## 9.1.4 Inventory in Shopify

Shopify inventory is tracked per **Location** (Chapter 4.2's `locations` table maps directly to Shopify's Location object), with `available`, `committed`, `incoming`, and `on_hand` states.

```graphql
query {
  inventoryItem(id: "gid://shopify/InventoryItem/44551122") {
    inventoryLevels(first: 5) {
      edges {
        node {
          location { name }
          quantities(names: ["available", "committed", "on_hand"]) {
            name
            quantity
          }
        }
      }
    }
  }
}
```

## 9.1.5 Multi-Location Inventory Management

Shopify Plus supports unlimited locations; standard plans have location limits by plan tier. Each location can independently enable/disable fulfillment and POS availability — directly implementing the omnichannel patterns from Chapter 6.1.

## 9.1.6 Product Import/Bulk Management

Shopify supports CSV import/export and the **Bulk Operations API** (GraphQL) for large catalogs:

```graphql
mutation {
  bulkOperationRunMutation(
    mutation: "mutation call($input: ProductInput!) { productCreate(input: $input) { product { id } } }",
    stagedUploadPath: "tmp/bulk-products.jsonl"
  ) {
    bulkOperation { id status }
    userErrors { field message }
  }
}
```

## 9.1.7 Security Considerations

Staff account permissions (Chapter 4.6) map to Shopify's built-in staff permission groups; API access tokens (custom apps) should be scoped to minimum required permissions (`read_products` vs. `write_products`, etc.).

## 9.1.8 Scalability Considerations

Very large catalogs (100K+ SKUs) should use Shopify's Bulk Operations API for imports/exports rather than the standard REST/GraphQL rate-limited endpoints, and consider a dedicated search service (Algolia, Searchspring) rather than relying solely on native Shopify search for advanced filtering (Chapter 4.8).

## 9.1.9 KPIs & Analytics

Catalog completeness (images, descriptions, SEO fields populated), inventory accuracy across locations, sync latency for multi-location updates.

## 9.1.10 Testing Scenarios & Edge Cases

Bulk import with malformed CSV rows (must report per-row errors, not fail the whole import); Smart Collection rule changes unexpectedly altering collection membership (Chapter 4.1.15); location-specific inventory going negative due to overselling across channels (Chapter 4.2.14).

## 9.1.11 Common Production Issues

> ⚠️ **Warning** — Merchants frequently misconfigure Smart Collection rules with `disjunctive: true` when they meant `false` (or vice versa), silently including/excluding unintended products from marketing collections. Always test rule changes against a preview before publishing.

## 9.1.12 Best Practices

- Use Smart Collections with clearly-scoped, unambiguous tag conventions to avoid rule drift (Chapter 4.1.15).
- Use the Bulk Operations API for any catalog operation touching more than a few thousand records.
- Set per-location safety stock buffers for ship-from-store-enabled locations (Chapter 6.3.4).

## 9.1.13 Chapter Summary

- Shopify's catalog and inventory model closely mirrors the generic Product/Variant/Collection/Location model from Part IV, making concepts learned there directly transferable.
- Smart Collections' AND/OR rule logic (`disjunctive`) is a common source of merchant confusion.
- Bulk Operations API is essential for large-catalog operations beyond standard rate-limited endpoints.

## 9.1.14 Interview Questions

1. What's the difference between a Manual and a Smart Collection in Shopify, and when would you choose each?
2. Why would a large catalog migration use the Bulk Operations API instead of the standard REST Admin API?
3. How does Shopify's per-location inventory model support the ship-from-store and click & collect patterns from Chapter 6.3?

## 9.1.15 Hands-On Exercise

> 🧪 **Try It Yourself** — In a free Shopify development store, create a Smart Collection with two AND-combined rules (e.g., tag = "sale" AND price < $30), add products that match only one rule, and verify they're correctly excluded.

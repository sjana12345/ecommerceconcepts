# Chapter 4.1 — Catalog: Product, Variant, Collections, Categories, Brands

## 4.1.1 What Is a Catalog?

The **catalog** is the structured representation of everything a business can sell — products, their variants, how they're grouped (collections/categories), and their attribution (brand). It is the single most foundational module in any commerce platform; nearly every other module (cart, pricing, inventory, search) references it.

## 4.1.2 Why Is It Needed? Business Problem Solved

Without a structured catalog, merchants cannot present products consistently, apply pricing/promotions programmatically, track inventory per sellable unit, or enable search/filtering. The catalog is what turns "a pile of goods" into "a browsable, transactable store."

## 4.1.3 Core Concepts

| Concept | Definition | Example |
|---|---|---|
| **Product** | The conceptual/sellable item, potentially with multiple variants | "Men's Crew Neck T-Shirt" |
| **Variant** | A specific purchasable version of a product distinguished by option values | "T-Shirt / Red / Large" |
| **Option** | A dimension of variation | Color, Size, Material |
| **Collection/Category** | A grouping of products, manual or rule-based | "Summer Collection," "Men's Tops" |
| **Brand** | The manufacturer/label attribution | "Nike," "House Brand" |
| **Attribute** | A descriptive, often filterable property | Material: Cotton; Weight: 200g |

## 4.1.4 Workflow

```mermaid
flowchart TD
    A[Merchant creates Product] --> B[Defines Options - e.g. Size, Color]
    B --> C[System generates Variants]
    C --> D[Merchant sets price/SKU/inventory per variant]
    D --> E[Merchant assigns Product to Collections/Categories]
    E --> F[Merchant assigns Brand + Attributes]
    F --> G[Product published to storefront]
    G --> H[Product indexed for search/filtering]
```

## 4.1.5 Internal Architecture

```mermaid
erDiagram
    PRODUCT ||--o{ VARIANT : has
    PRODUCT ||--o{ PRODUCT_OPTION : has
    PRODUCT }o--o{ COLLECTION : "belongs to"
    PRODUCT }o--|| BRAND : "made by"
    VARIANT ||--o{ VARIANT_OPTION_VALUE : has
    PRODUCT_OPTION ||--o{ PRODUCT_OPTION_VALUE : has
    VARIANT ||--|| INVENTORY_ITEM : tracks
    PRODUCT ||--o{ PRODUCT_IMAGE : has

    PRODUCT {
        uuid id PK
        string title
        string handle
        text description
        uuid brand_id FK
        string status
        timestamp created_at
    }
    VARIANT {
        uuid id PK
        uuid product_id FK
        string sku
        decimal price
        decimal compare_at_price
        decimal weight
        boolean requires_shipping
    }
    PRODUCT_OPTION {
        uuid id PK
        uuid product_id FK
        string name
        int position
    }
    COLLECTION {
        uuid id PK
        string title
        string type
        json rules
    }
    BRAND {
        uuid id PK
        string name
    }
```

## 4.1.6 Database Design (Relational Example)

```sql
CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    handle VARCHAR(255) UNIQUE NOT NULL,
    description TEXT,
    brand_id UUID REFERENCES brands(id),
    status VARCHAR(20) DEFAULT 'draft', -- draft, active, archived
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE product_options (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    name VARCHAR(50) NOT NULL,      -- e.g. 'Size', 'Color'
    position INT NOT NULL
);

CREATE TABLE variants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    sku VARCHAR(64) UNIQUE NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    compare_at_price DECIMAL(12,2),
    weight_grams INT,
    requires_shipping BOOLEAN DEFAULT true,
    option1_value VARCHAR(100),
    option2_value VARCHAR(100),
    option3_value VARCHAR(100)
);

CREATE TABLE collections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    type VARCHAR(20) NOT NULL, -- 'manual' or 'smart'
    rules JSONB              -- e.g. [{"field":"tag","op":"equals","value":"summer"}]
);

CREATE TABLE product_collections (
    product_id UUID REFERENCES products(id),
    collection_id UUID REFERENCES collections(id),
    PRIMARY KEY (product_id, collection_id)
);
```

> 💡 **Tip** — Note the `type` field on `collections`: **manual** collections are curated (merchant explicitly adds products), while **smart/automated** collections use rule engines (e.g., "all products tagged 'summer' AND price < $50"). Shopify calls these "Manual" and "Smart" collections respectively; most platforms have an equivalent (Magento "Category" rules, BigCommerce "Search-based" categories).

## 4.1.7 API Examples

### Shopify Admin GraphQL — Create a Product with Variants

```graphql
mutation productCreate($input: ProductInput!) {
  productCreate(input: $input) {
    product {
      id
      title
      variants(first: 10) {
        edges { node { id sku price } }
      }
    }
    userErrors { field message }
  }
}
```

```json
{
  "input": {
    "title": "Men's Crew Neck T-Shirt",
    "productType": "Apparel",
    "vendor": "House Brand",
    "options": ["Color", "Size"],
    "variants": [
      { "options": ["Red", "M"], "sku": "TS-RED-M", "price": "19.99" },
      { "options": ["Red", "L"], "sku": "TS-RED-L", "price": "19.99" },
      { "options": ["Blue", "M"], "sku": "TS-BLUE-M", "price": "21.99" }
    ]
  }
}
```

### REST Response Example (Product Fetch)

```json
{
  "product": {
    "id": 7891234567,
    "title": "Men's Crew Neck T-Shirt",
    "handle": "mens-crew-neck-tshirt",
    "vendor": "House Brand",
    "product_type": "Apparel",
    "status": "active",
    "variants": [
      {
        "id": 44551122,
        "sku": "TS-RED-M",
        "price": "19.99",
        "inventory_quantity": 42,
        "option1": "Red",
        "option2": "M"
      }
    ],
    "options": [
      { "name": "Color", "values": ["Red", "Blue"] },
      { "name": "Size", "values": ["M", "L"] }
    ]
  }
}
```

## 4.1.8 UI Flow / Merchant Flow

```
Admin → Products → Add Product
   1. Enter title, description, media
   2. Add options (Color, Size) → system generates variant matrix
   3. Fill price/SKU/inventory per variant (or bulk edit)
   4. Assign to collections, set brand/vendor
   5. Set SEO title/description
   6. Publish to sales channels (Online Store, POS, Marketplace)
```

## 4.1.9 Customer Flow

```
Storefront → Category/Collection Page → Product Detail Page (PDP)
   1. Select variant options (color swatch, size dropdown)
   2. System resolves selected combination to a specific variant + price + stock
   3. Add to Cart (variant ID passed, not product ID)
```

> ⚠️ **Warning** — A common bug class: carts, orders, and inventory must always reference the **variant ID**, never the parent product ID. Confusing the two causes wrong-price or wrong-stock bugs when products have multiple variants at different prices.

## 4.1.10 Sequence Diagram: Variant Selection to Cart

```mermaid
sequenceDiagram
    participant U as Customer
    participant PDP as Product Page
    participant API as Storefront API
    participant CART as Cart Service
    participant INV as Inventory Service

    U->>PDP: Selects Color=Red, Size=L
    PDP->>API: Resolve variant for (Red, L)
    API-->>PDP: variant_id=44551123, price=19.99, in_stock=true
    U->>PDP: Click "Add to Cart"
    PDP->>CART: addLineItem(variant_id, qty=1)
    CART->>INV: Check available-to-sell quantity
    INV-->>CART: OK (reserve soft-hold)
    CART-->>PDP: Cart updated
```

## 4.1.11 Security Considerations

- Validate variant IDs server-side on every cart/checkout mutation — never trust client-supplied price.
- Rate-limit product/catalog write APIs to prevent bulk-scraping or automated abuse of draft/unpublished product data.
- Enforce access control so only authorized staff roles can edit price/inventory (Chapter 4.6).

## 4.1.12 Scalability & Performance

- Catalogs with 100K+ SKUs need dedicated search/indexing (Elasticsearch/Algolia) rather than relational LIKE queries.
- Denormalize read-heavy variant/price data into a search index or cache (Redis) to avoid hitting the primary DB on every PDP view.
- Use CDN caching for product images and largely-static PDP content, with client-side hydration for price/stock (which changes more frequently).

## 4.1.13 KPIs & Analytics

- **Catalog completeness rate** (% products with complete metadata/images)
- **PDP conversion rate** per product/category
- **Search-to-purchase rate** for catalog search
- **Out-of-stock rate** at the variant level

## 4.1.14 Testing Scenarios & Edge Cases

- Product with zero variants defined (should not be purchasable, or should auto-create a "default" variant).
- Variant combination not fully populated (e.g., "Red/XL" exists as an option combination but was never created as a variant — storefront must not show it as selectable).
- Simultaneous price update and checkout — ensure checkout uses price at time of cart-lock, not stale cache.
- Product with 100+ variants (e.g., a wallpaper by the roll in 200 patterns) — UI must handle large variant matrices gracefully.
- Duplicate SKU across products — must be prevented at the database constraint level.

## 4.1.15 Common Production Issues

> ⚠️ **Warning** — **Orphaned variants**: deleting a product without cascading properly leaves inventory/cart references pointing to non-existent variants, causing checkout crashes. Always verify cascade behavior in the schema (`ON DELETE CASCADE` or soft-delete pattern).

> ⚠️ **Warning** — **Collection rule drift**: smart/automated collections can silently include unintended products when a shared tag is reused for an unrelated purpose (e.g., tagging a product "sale" for internal reporting accidentally puts it in the public "Sale" collection).

## 4.1.16 Best Practices

- Use a consistent SKU naming convention (e.g., `{category}-{color}-{size}`) for operational traceability across systems (WMS, ERP, marketplace feeds).
- Keep option ordering consistent across the catalog (e.g., always Color before Size) for predictable UI and reporting.
- Maintain a single canonical brand table rather than free-text brand fields to avoid "Nike" / "NIKE" / "Nike Inc." fragmentation.

## 4.1.17 Chapter Summary

- The catalog (Product → Variant → Options → Collections → Brand) is the foundational data model every other commerce module depends on.
- Variants — not products — are the actual unit of sale, pricing, and inventory tracking.
- Manual vs. rule-based (smart) collections trade merchandising control for automation.

## 4.1.18 Interview Questions

1. Why must inventory and cart line items reference variant IDs rather than product IDs?
2. Design a schema extension to support a product with up to 3 options (e.g., Color, Size, Material) without a combinatorial explosion of columns.
3. What's the risk of using free-text brand fields instead of a normalized brand table, and how does it manifest downstream (search, filtering, reporting)?
4. How would you handle a smart/automated collection rule change that unintentionally removes 200 products from a live "Best Sellers" collection?

## 4.1.19 Hands-On Exercises

> 🧪 **Try It Yourself** — In a free Shopify development store, create one product with 2 options (Color × Size, 3 values each = 9 variants). Set different prices for 2 of the variants and observe how the storefront PDP updates price on selection.

> 🧪 **Try It Yourself** — Design (on paper or in a tool like dbdiagram.io) a catalog schema that supports both simple products (no variants) and configurable products (multiple options), without needing two separate code paths in the application layer.

# Chapter 4.8 — Reviews, Ratings, Recommendations & AI Search

## 4.8.1 Reviews & Ratings

### What Is It / Why Needed
Customer-generated reviews and star ratings build social proof, improve SEO (fresh, keyword-rich content), and provide merchandising feedback loops (identifying quality issues early).

### Workflow
```mermaid
flowchart TD
    A[Order delivered] --> B[Review request triggered - e.g. 7 days post-delivery]
    B --> C[Customer submits rating + text + photos]
    C --> D{Moderation}
    D -->|Auto-approved - passes profanity/spam filters| E[Published]
    D -->|Flagged| F[Manual review queue]
    F -->|Approved| E
    F -->|Rejected| G[Hidden, customer notified]
```

### Database Design
```sql
CREATE TABLE reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    product_id UUID REFERENCES products(id),
    customer_id UUID REFERENCES customers(id),
    order_id UUID REFERENCES orders(id), -- verifies "verified purchase"
    rating SMALLINT CHECK (rating BETWEEN 1 AND 5),
    title VARCHAR(255),
    body TEXT,
    status VARCHAR(20) DEFAULT 'pending', -- pending, approved, rejected
    created_at TIMESTAMPTZ DEFAULT now()
);
```

### Security & Trust Considerations
- Restrict review submission to verified purchasers (`order_id` linkage) to reduce fake reviews.
- Rate-limit review submissions per customer/IP to prevent review-bombing.
- Detect and filter incentivized/fake review patterns (e.g., many 5-star reviews from accounts with no other purchase history, submitted in a tight time cluster).

## 4.8.2 Recommendations

### What Is It / Why Needed
Personalized product suggestions ("customers also bought," "recommended for you") increase AOV and discovery, especially for large catalogs.

### Common Approaches

| Approach | Description | Data Needed |
|---|---|---|
| Rule-based | Manual "related products" curation | None (merchant-defined) |
| Collaborative filtering | "Customers who bought X also bought Y" | Purchase/behavior history across customers |
| Content-based | Similar attributes/tags to viewed items | Rich product metadata |
| Hybrid/ML-based | Combines behavioral + content signals, often via a recommendation service | Large behavioral dataset + ML pipeline |

### Sequence Diagram
```mermaid
sequenceDiagram
    participant C as Customer
    participant PDP as Product Page
    participant REC as Recommendation Service
    participant CAT as Catalog Service

    C->>PDP: Views product X
    PDP->>REC: getRecommendations(product_id=X, customer_id)
    REC->>REC: Score candidates (collaborative + content signals)
    REC->>CAT: Fetch details for top N candidates
    CAT-->>REC: Product details
    REC-->>PDP: Ranked recommendation list
    PDP-->>C: "You might also like..."
```

## 4.8.3 AI-Powered Search

### What Is It / Why Needed
Traditional keyword search fails on typos, synonyms, and natural-language queries ("comfortable shoes for standing all day"). AI/semantic search (vector embeddings + LLM-assisted query understanding) closes this gap, directly improving search-to-purchase conversion.

### Architecture
```mermaid
flowchart LR
    Q[Customer Query] --> NLU[Query Understanding\n- intent, entities]
    NLU --> HYBRID{Hybrid Retrieval}
    HYBRID --> KW[Keyword/BM25 Search]
    HYBRID --> VEC[Vector/Semantic Search]
    KW --> RANK[Re-ranking Layer]
    VEC --> RANK
    RANK --> RESULTS[Ranked Results]
```

- **Keyword search** (Elasticsearch/OpenSearch, BM25) handles exact/near-exact matches efficiently.
- **Vector/semantic search** (embeddings stored in a vector DB — Pinecone, pgvector, Weaviate) captures conceptual similarity beyond exact keywords.
- **Hybrid retrieval + re-ranking** combines both, often with a learned re-ranker (or LLM-based re-ranking) for final ordering.

### API Example — Conceptual Semantic Search Request

```json
POST /search
{
  "query": "comfortable shoes for standing all day at work",
  "filters": { "category": "footwear", "price_max": 100 },
  "mode": "hybrid"
}
```

```json
{
  "results": [
    { "product_id": "P1029", "title": "Cushioned Slip-On Work Shoe", "score": 0.91 },
    { "product_id": "P0456", "title": "Memory Foam Nursing Clog", "score": 0.87 }
  ]
}
```

## 4.8.4 Security Considerations (Search & Recommendations)

- Recommendation/search services must not leak unpublished/draft product data or out-of-stock-only products where policy dictates hiding them.
- Guard against prompt-injection style abuse if an LLM is used for query understanding on free-text customer input (sanitize inputs feeding into any downstream system prompts).

## 4.8.5 KPIs & Analytics

- **Review submission rate** (% of orders resulting in a review)
- **Average rating trend** over time (early warning signal for quality issues)
- **Recommendation click-through and conversion rate**
- **Search zero-result rate** (queries returning no results — a direct signal of catalog gaps or search tuning issues)
- **Search-to-purchase conversion rate**

## 4.8.6 Testing Scenarios & Edge Cases

- Review submitted for a product/order combination that doesn't exist (should be rejected).
- Recommendation engine cold-start for a brand-new product with no purchase history (fallback to content-based similarity).
- Search query with typos ("addidas shoes") should still surface "Adidas" results.
- Search query returning zero results should trigger a fallback (broadened search, "did you mean," or related category suggestions) rather than a dead end.

## 4.8.7 Common Production Issues

> ⚠️ **Warning** — Recommendation feedback loops: over-indexing on "most purchased" can create a rich-get-richer effect where new or niche products never surface, reducing catalog discovery diversity over time. Periodically inject exploration/diversity into ranking.

## 4.8.8 Best Practices

- Always mark verified-purchase reviews distinctly from unverified ones.
- Monitor search zero-result queries weekly — they are a direct, actionable signal of missing catalog or synonym-mapping gaps.
- A/B test recommendation placements and algorithms rather than assuming more personalization always improves conversion.

## 4.8.9 Chapter Summary

- Reviews/ratings build trust and merchandising feedback; verified-purchase linkage and moderation are essential to combat fake reviews.
- Recommendations range from simple rule-based to ML-driven hybrid approaches; cold-start and diversity are key design challenges.
- AI-powered search combines keyword and semantic/vector retrieval to handle natural-language and typo-tolerant queries, directly impacting conversion.

## 4.8.10 Interview Questions

1. How would you detect and prevent fake/incentivized reviews without blocking legitimate feedback?
2. Explain the difference between keyword and vector search, and why hybrid retrieval typically outperforms either alone.
3. What's the "cold start" problem in recommendations, and how would you mitigate it for a newly launched product?
4. Why is "search zero-result rate" one of the most actionable e-commerce metrics?

## 4.8.11 Hands-On Exercise

> 🧪 **Try It Yourself** — Search your own site (or any e-commerce site) using a natural-language query with a typo (e.g., "wrless headfones under $50"). Evaluate how well it handles typo tolerance and natural language versus exact keyword matching, and note where it fails.

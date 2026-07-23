# Chapter 5.18 — Services Marketplace: Salon, Spa & Repair Services

## 5.18.1 Business Overview

Services marketplaces sell **time-slot-based, provider-delivered services** (salon appointments, spa treatments, repair/technician visits) rather than physical goods — commerce here means booking, scheduling, and provider-management infrastructure.

## 5.18.2 Industry Challenges

- **Perishable capacity** — an unbooked appointment slot is lost revenue forever (cannot be "restocked" like physical inventory).
- **Provider/technician scheduling complexity** — multiple staff, multiple skill sets, multiple locations, overlapping availability constraints.
- **No-show and late cancellation** revenue loss.
- **Service quality variability** across providers, making reviews/ratings especially load-bearing for trust.

## 5.18.3 Business Workflow

```mermaid
flowchart TD
    A[Customer Browses Services] --> B[Select Provider/Time Slot]
    B --> C[Booking Confirmed - Deposit or Full Payment]
    C --> D[Reminder Notifications]
    D --> E[Service Delivered]
    E --> F[Payment Settled + Review Requested]
    F --> G{No-show?}
    G -->|Yes| H[Cancellation Fee Charged]
```

## 5.18.4 Customer Journey

Browse services/providers → view real-time availability calendar → book specific time slot (often with a specific preferred provider) → receive reminder notifications → attend appointment → post-service review/rebooking prompt.

## 5.18.5 Merchant Journey

Salon/spa/repair businesses manage staff schedules and skill-based service assignment (not every stylist/technician can perform every service), track no-show/cancellation policies, and often operate a hybrid marketplace + owned-location model.

## 5.18.6 Order Flow

"Order" = booking, not a purchase-and-ship transaction — the core commerce object is a **time-slot reservation** with a linked service and provider, requiring calendar-conflict-free booking logic similar to Chapter 5.14's rental date-range problem but at hour/minute granularity.

## 5.18.7 Inventory Flow

"Inventory" is provider-time-slot capacity, not physical stock — modeled as available time blocks per provider per location, decremented as bookings are made and restored on cancellation (within policy).

## 5.18.8 Pricing, Tax, Discount, Shipping, Returns

| Area | Services-Specific Practice |
|---|---|
| Pricing | Per-service pricing, sometimes provider-tier pricing (senior stylist premium) |
| Discount | Package deals (5-session spa package), membership/subscription tiers |
| Shipping | Not applicable (in-person) or logistics for at-home repair technician dispatch |
| Returns | Not applicable in the goods sense; "returns" manifest as service redo/refund for unsatisfactory service |

## 5.18.9 Integrations

Calendar/scheduling engines, SMS/notification reminders (critical for no-show reduction), payment processing with deposit/pre-authorization support, provider skill/certification tracking.

## 5.18.10 Recommended Platform(s)

Dedicated booking platforms (Fresha, Booksy, Vagaro) for salon/spa; Shopify + booking apps for hybrid product+service businesses (e.g., a spa selling both treatments and retail skincare products); custom dispatch platforms for repair/field-service businesses.

## 5.18.11 Scaling Strategy

Multi-location expansion with centralized booking, dynamic pricing for high-demand time slots (peak evening/weekend premium), membership/subscription packages to smooth demand and improve retention.

## 5.18.12 Security

Customer PII and appointment history privacy, secure deposit/payment pre-authorization handling, provider background-check/certification verification for trust and safety (especially for at-home services).

## 5.18.13 Analytics & KPIs

Utilization rate (booked slots ÷ available slots), no-show rate, rebooking rate, average revenue per available time slot, provider-level rating/performance.

## 5.18.14 Case Study

Services marketplace patterns extend the Rental Business case study's date/time-range logic (Chapter 20.14) with provider-scheduling complexity layered on top.

## 5.18.15 Architecture

```mermaid
flowchart TB
    WEB[Booking Storefront] --> AVAIL[Provider Availability Engine]
    AVAIL --> BOOK[Booking Service]
    BOOK --> NOTIF[Reminder Notifications]
    BOOK --> PAY[Deposit/Payment Pre-auth]
    BOOK --> STAFF[Staff/Skill Scheduling System]
```

## 5.18.16 Required Modules

Provider/skill-based availability engine, Time-slot booking with conflict prevention, Reminder notification system, No-show/cancellation policy enforcement, Review/rating system.

## 5.18.17 Sample Store Walkthrough

Service category browse (haircut, facial, massage) → provider selection with availability calendar → time slot booking with deposit → automated reminder 24hrs and 2hrs before appointment → post-service review request → rebooking suggestion.

## 5.18.18 Testing Strategy

Test double-booking prevention for a single provider's calendar, skill-based service-provider matching (only qualified providers shown for specialized services), no-show fee calculation, and reminder notification timing accuracy.

## 5.18.19 Chapter Summary

- Services marketplaces commerce around perishable, time-slot-based provider capacity rather than physical goods inventory.
- No-show/cancellation management and reminder notifications are critical revenue-protection mechanisms.
- Provider skill-based scheduling adds a layer of matching complexity beyond simple time-slot availability.

## 5.18.20 Interview Questions

1. Why is a services marketplace's "inventory" fundamentally different from a physical goods marketplace's inventory, and how does that change the data model?
2. Design a booking conflict-prevention mechanism for a single provider who can only serve one customer at a time.
3. What system interventions would you build to reduce no-show rates?

## 5.18.21 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a database schema for provider availability supporting: multiple providers, multiple locations, skill-based service eligibility, and conflict-free booking, then write a query to find "all available 60-minute slots for Service X at Location Y in the next 7 days."

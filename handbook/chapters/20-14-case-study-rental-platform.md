# Chapter 20.14 — Case Study: Rental Platform (Fashion Rental)

## 20.14.1 Business Requirements

**"RentTheLook"** rents designer fashion items for special occasions, requiring date-range inventory availability, deposit/damage handling, round-trip logistics, and a cleaning/inspection cycle between rentals.

## 20.14.2 Functional Modules

Date-range availability engine (Chapter 5.14), booking/reservation system, deposit/pre-authorization handling, condition/inspection tracking, round-trip logistics.

## 20.14.3 Architecture Diagram

```mermaid
flowchart TB
    WEB[Storefront - Date Range Search] --> AVAIL[Availability Engine]
    AVAIL --> BOOK[Booking Service]
    BOOK --> DEP[Deposit/Pre-auth via Payment Gateway]
    BOOK --> LOG[Round-trip Logistics]
    LOG --> INSPECT[Inspection/Condition Tracking]
    INSPECT --> CLEAN[Cleaning/Refurbishment]
    CLEAN --> AVAIL
```

## 20.14.4 Database Design

```sql
CREATE TABLE rental_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    variant_id UUID REFERENCES variants(id),
    physical_unit_number VARCHAR(20),
    reuse_count INT DEFAULT 0,
    max_reuse_count INT DEFAULT 30
);

CREATE TABLE rental_bookings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    rental_item_id UUID REFERENCES rental_items(id),
    customer_id UUID REFERENCES customers(id),
    start_date DATE,
    end_date DATE,
    status VARCHAR(20) DEFAULT 'confirmed', -- confirmed, out, returned, cleaning
    deposit_amount DECIMAL(10,2),
    damage_charge DECIMAL(10,2) DEFAULT 0
);

-- Overlap prevention via exclusion constraint (PostgreSQL)
ALTER TABLE rental_bookings ADD CONSTRAINT no_overlap
  EXCLUDE USING gist (
    rental_item_id WITH =,
    daterange(start_date, end_date, '[]') WITH &&
  );
```

> 💡 **Tip** — PostgreSQL's `EXCLUDE USING gist` constraint enforces the double-booking prevention rule (Chapter 5.14.21's exercise) directly at the database level, rather than relying solely on application-layer checks that can race under concurrency.

## 20.14.5 API Flow — Booking with Availability Check

```mermaid
sequenceDiagram
    participant C as Customer
    participant AVAIL as Availability Engine
    participant BOOK as Booking Service
    participant PAY as Payment (Deposit)

    C->>AVAIL: Check item X, dates Jul 28 - Aug 2
    AVAIL-->>C: Available
    C->>BOOK: Confirm booking
    BOOK->>PAY: Pre-authorize deposit ($150)
    PAY-->>BOOK: Authorized
    BOOK->>BOOK: Insert booking (DB constraint prevents overlap)
    BOOK-->>C: Confirmed + shipping details
```

## 20.14.6 Customer / Admin / Seller Journey

**Customer:** Searches by occasion/date → books with deposit hold → receives item via shipping → wears for the event → returns via prepaid label → deposit released after inspection (typically 3-5 business days).
**Admin:** Monitors item utilization rate (Chapter 5.14.13), manages cleaning/refurbishment vendor relationships, handles damage disputes.
**Inspection Staff:** Assesses returned item condition, documents damage with photos, triggers deposit release or partial charge.

## 20.14.7 Warehouse / Inventory / Payment / Shipping / Return Flow

Each physical unit has a booking calendar (Chapter 2.5.2's Gantt pattern); deposit is pre-authorized at booking and captured/released based on inspection outcome; round-trip shipping (out and back) is bundled into rental pricing; "return" is the normal end-of-rental process with late fees for overdue returns.

## 20.14.8 Technology Stack

Shopify with a rental/booking app (or custom-built booking engine given the date-range constraint complexity), a payment gateway supporting pre-authorization holds, logistics integration for round-trip shipping labels.

## 20.14.9 Scalability Strategy

Expand geographic hub coverage to reduce shipping time/cost (Chapter 5.14.11); optimize fleet/inventory sizing against booking demand curves (seasonal — wedding season, holiday party season); introduce membership tiers for frequent renters.

## 20.14.10 Security

Deposit/pre-authorization payment handling security (Chapter 13.1.6); damage dispute documentation (photos at handover and return) for fraud/dispute prevention.

## 20.14.11 Monitoring

Utilization rate (% of calendar days rented vs. idle) per item, damage/loss rate, late return rate, per-item lifetime rental revenue vs. acquisition cost (informing when to retire/replace a unit at `max_reuse_count`).

## 20.14.12 Estimated Cost Profile

Round-trip logistics cost (the dominant per-rental cost), cleaning/refurbishment cost per cycle, inventory acquisition cost amortized over `max_reuse_count`, deposit payment processing fees.

## 20.14.13 Risks

Double-booking due to a race condition if the database-level constraint isn't properly enforced (Chapter 5.14.20's core risk); damage disputes without clear before/after photo documentation; utilization rate dropping below the breakeven threshold for a given item category.

## 20.14.14 Best Practices Applied

Database-level exclusion constraints preventing double-booking rather than relying solely on application logic (Chapter 20.14.4's tip); mandatory photo documentation at handover and return for damage dispute resolution; utilization-rate-driven inventory retirement decisions.

## 20.14.15 Chapter Summary

This case study applies Chapter 5.14's rental business patterns — date-range availability, deposit handling, and condition tracking — into a complete fashion rental architecture with database-enforced booking integrity.

## 20.14.16 Interview Questions

1. Why is a database-level exclusion constraint more robust than an application-layer check for preventing double-booking?
2. Design the deposit release/partial-charge decision logic based on inspection findings, specifying what evidence should be required for a damage charge to be applied.

## 20.14.17 Hands-On Exercise

> 🧪 **Try It Yourself** — Using the `rental_bookings` schema above, write a query to find all rental items available for a new booking request spanning a given date range, excluding items with any overlapping existing booking.

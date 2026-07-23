# Chapter 4.6 — Customer, Seller, Vendor, Admin & Role Management

## 4.6.1 Actor Model Overview

Every commerce platform has a small set of actor types whose permissions and data visibility must be carefully modeled:

| Actor | Description | Typical Access |
|---|---|---|
| **Customer** | End buyer | Own orders, profile, addresses, payment methods |
| **Seller/Vendor** | Independent marketplace participant | Own catalog, own orders, own payout/settlement data |
| **Admin/Staff** | Internal employee | Configurable via roles — catalog, orders, customers, settings |
| **Super Admin/Owner** | Full platform control | All permissions, billing, integrations, staff management |

## 4.6.2 Role-Based Access Control (RBAC) Design

```mermaid
erDiagram
    USER ||--o{ USER_ROLE : has
    ROLE ||--o{ USER_ROLE : assigned
    ROLE ||--o{ ROLE_PERMISSION : grants
    PERMISSION ||--o{ ROLE_PERMISSION : "granted via"

    USER {
        uuid id PK
        string email
        string type
    }
    ROLE {
        uuid id PK
        string name
    }
    PERMISSION {
        uuid id PK
        string resource
        string action
    }
```

```sql
CREATE TABLE roles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(50) UNIQUE -- 'Store Owner', 'Order Manager', 'Support Agent', 'Vendor'
);

CREATE TABLE permissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    resource VARCHAR(50),   -- 'orders', 'products', 'discounts', 'reports'
    action VARCHAR(20)      -- 'read', 'write', 'delete', 'export'
);

CREATE TABLE role_permissions (
    role_id UUID REFERENCES roles(id),
    permission_id UUID REFERENCES permissions(id),
    PRIMARY KEY (role_id, permission_id)
);

CREATE TABLE user_roles (
    user_id UUID REFERENCES users(id),
    role_id UUID REFERENCES roles(id),
    scope_id UUID, -- optional: restrict to a specific store/vendor/location
    PRIMARY KEY (user_id, role_id)
);
```

## 4.6.3 Common Predefined Roles

| Role | Typical Permissions |
|---|---|
| Store Owner | Full access including billing, staff management, app installs |
| Store Manager | Products, orders, customers, discounts, reports — no billing |
| Order Fulfillment Staff | Orders (read/fulfill only), no pricing/discount access |
| Support Agent | Customers, orders (read + limited actions like refund up to a limit), no catalog access |
| Marketing Manager | Discounts, CMS/blog, marketing analytics — no order/payment access |
| Vendor (Marketplace) | Own catalog, own orders, own payout reports only — scoped to their seller ID |
| Finance/Accounting | Reports, invoices, payout data — read-only elsewhere |

## 4.6.4 API Example — Assigning a Staff Role (Conceptual REST)

```json
POST /admin/api/staff/{staff_id}/roles
{
  "role": "order_fulfillment_staff",
  "scope": { "location_id": "warehouse-002" }
}
```

## 4.6.5 Sequence Diagram: Permission Check on a Protected Action

```mermaid
sequenceDiagram
    participant U as Staff User
    participant APP as Admin App
    participant AUTH as AuthZ Service
    participant DB as Order Service

    U->>APP: Attempt to issue refund
    APP->>AUTH: canPerform(user, 'orders:refund', scope=order.location)
    AUTH-->>APP: allowed=true/false + reason
    alt allowed
        APP->>DB: Process refund
        DB-->>APP: Success
    else denied
        APP-->>U: 403 Forbidden - insufficient permission
    end
```

## 4.6.6 Vendor/Seller-Specific Access Model (Marketplace Context)

Vendors need **row-level scoping**, not just role-based permissions — a Vendor role must only ever see rows where `seller_id = current_user.seller_id`, enforced at the query/data-access layer, not just the UI layer.

> ⚠️ **Warning** — A common and serious vulnerability class: filtering vendor data only in the frontend/API response layer while the underlying query has no seller-scoping clause. This is an IDOR (Insecure Direct Object Reference) risk — a vendor could access another vendor's order by guessing/incrementing an order ID in the API request. Always enforce scoping in the data access layer / database query itself.

## 4.6.7 Security Considerations

- Enforce the **principle of least privilege** — default new staff roles to minimal access, granted up as needed.
- Log all permission-sensitive actions (refunds, price changes, staff role changes) in an audit trail.
- Session management: enforce MFA for admin/owner accounts and any role with financial/payout access.
- For SSO/enterprise deployments, map external identity provider groups to internal roles (Chapter 17, Security).

## 4.6.8 Scalability Considerations

- Cache permission checks (they run on nearly every admin action) but invalidate promptly on role changes.
- For large marketplaces with thousands of vendors, ensure row-level security scoping is indexed (e.g., composite index on `seller_id` + relevant filters) to avoid performance degradation.

## 4.6.9 KPIs & Analytics

- **Staff action audit coverage** (% of sensitive actions logged)
- **Time-to-revoke access** (for offboarded staff — a security SLA metric)
- **Permission denial rate** (spikes may indicate misconfigured roles or attempted misuse)

## 4.6.10 Testing Scenarios & Edge Cases

- Vendor attempts to access another vendor's order via direct API call with a guessed/known order ID — must be denied.
- Staff role changed mid-session — active session should respect new (reduced) permissions on next action, not just next login.
- Support agent attempts a refund above their configured limit — must be blocked or routed to approval.
- Deleted/deactivated staff account — must immediately lose access, including any cached tokens.

## 4.6.11 Common Production Issues

> ⚠️ **Warning** — Stale cached permissions after a role downgrade, allowing a demoted staff member to continue performing high-privilege actions until cache expiry.

## 4.6.12 Best Practices

- Model permissions as (resource, action, scope) triples, not free-form role strings, to support fine-grained and marketplace row-level scenarios.
- Provide an admin-facing audit log UI so store owners can self-serve investigate "who did what."
- Separate authentication (who are you) from authorization (what can you do) as distinct services/layers.

## 4.6.13 Chapter Summary

- Customer, Seller/Vendor, and Admin/Staff actors require distinct access models; vendors specifically need row-level (not just role-level) scoping.
- RBAC should be modeled as resource+action+scope permissions assigned to roles, assigned to users.
- IDOR vulnerabilities in vendor-scoped marketplaces are a top real-world security risk and must be enforced at the data layer.

## 4.6.14 Interview Questions

1. What is the difference between role-based and row-level (scoped) access control, and why does a marketplace need both?
2. Describe an IDOR vulnerability scenario in a multi-vendor marketplace and how you would fix it.
3. How would you design permission checks to take effect immediately after a role change, without requiring re-login?

## 4.6.15 Hands-On Exercise

> 🧪 **Try It Yourself** — Design a permission matrix (roles × resources × actions) for a mid-size store with these roles: Owner, Store Manager, Fulfillment Staff, Support Agent, Marketing Manager. Identify at least one permission each role should explicitly NOT have.

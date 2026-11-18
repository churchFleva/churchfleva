# Subscription and billing

ChurchFleva is a **business-to-business subscription for churches**. A church,
or its domain, pays one subscription that covers all its members. **Members
never pay.** Library item purchases and giving are separate (see below).

Only authorised roles ever see billing pages, amounts, status or payment
notifications. Pastors, elders, cell leaders and ordinary members see none of
it.

## Billing models

| | Per-church (default) | Per-domain |
| --- | --- | --- |
| Who pays | The church's billing admin | The domain admin, once for every church |
| Billable count | Smartphone members in that church | Smartphone members across all active domain churches |
| Suspension | Affects only that church | Affects every church in the domain |
| Invoices | Per church | One domain invoice |
| New church | Gets its own trial | Active from day one, with no separate trial |
| Fits | Independent churches, financially autonomous locals | Centrally managed denominations (KLPT, TAG) |

Domain admins can always see the payment status of every church in their
domain.

## Trial, grace and grants

**Trial**

- Starts automatically when a church or domain is verified. Full access. No payment details needed.
- Default **30 days**. The system admin can change it per domain or church (14, 30, 60, 90 days and so on).
- A countdown banner shows **only to the billing admin and domain admin**, in the final 7 days by default (configurable). App Flow v2 times reminders at 14, 7, 3 and 1 days.
- The trial start and a snapshot of its config are logged per church.

**Grace period**

- Starts when a trial or subscription ends unpaid. Default **7 days**, configurable per domain or church (3, 7, 14, 30).
- The billing admin gets SMS and push reminders every day.
- **No data is ever deleted.** Payment restores full access immediately.

**Free-of-charge grant**

- The system admin gives it from the web panel, for pilots, partners, charitable cases or anyone at their discretion.
- It lasts indefinitely or until an end date. On expiry, the church moves to trial or grace (chosen when the grant is made).
- The reason is audited. No invoices or payment notices are sent. The grant can be revoked with a configurable notice period. The domain admin can see that the domain is complimentary.
- A grant and a trial cannot both be active. **The grant wins.**

## Pricing

The price is based on **active smartphone members**: profiles linked to an app
account that logged in during the last 90 days. The count is taken at the start
of each billing period. Manual (non-smartphone) members are excluded.

| Active smartphone members | Rate per member per month | Volume discount | Example monthly total |
| --- | --- | --- | --- |
| 1 – 50 | TZS 1,500 | None (base) | Up to TZS 75,000 |
| 51 – 200 | TZS 1,200 | 20% | TZS 61,200 – 240,000 |
| 201 – 500 | TZS 1,000 | 33% | TZS 201,000 – 500,000 |
| 501 – 2,000 | TZS 800 | 47% | TZS 400,800 – 1,600,000 |
| 2,001+ | TZS 600 | 60% | Custom invoice |

All tiers, rates and discounts live in `subscription_config`. The system admin
can change them without a code change.

## Billing cycles

| Cycle | Default discount | Member count | Renewal reminder |
| --- | --- | --- | --- |
| Monthly | None | Refreshed each cycle. Invoice on the 1st. | — |
| Quarterly | 5% | Fixed at the start of the quarter | 14 days before |
| Semi-annual | 10% | Fixed at the start of the period | 30 days before |
| Annual | 15% | Fixed for 12 months. Downgrade only at renewal. | 30 days before |

Volume and cycle discounts **stack**. A church of 300 members on annual billing
gets 33% plus 15%. The cycle can change at any renewal.

```text
invoice.amount_tzs = billable_member_count × rate × cycle_months × (1 − cycle_discount)
```

## Payment: evMark

Subscriptions are paid through **evMark**, one Tanzanian aggregator API that
covers **M-PESA** (Vodacom), **HaloPesa** (Viettel), **Airtel Money** and **YAS**
(formerly Tigo Pesa). The billing admin picks a wallet, gets an STK Push prompt
on their phone, and enters their PIN. The evMark callback lands in a Supabase
Edge Function and confirms the payment in real time. New evMark payment methods
work without code changes.

**Library payments are manual on purpose.** The member pays the church's number
and uploads a screenshot. The church billing admin (or the system admin, if
delegated) checks it and unlocks the item. Library pricing belongs to each
church, not to the platform.

**Giving and tithe** (Step 3, opt-in per church): evMark STK Push to the member
for tithe, offering, building fund or missions. PDF receipts are stored on the
member's profile. The admin giving report can be anonymised.

## Who sees billing

| Role | Can |
| --- | --- |
| System admin | See every subscription. Activate, suspend or grant any church or domain. Adjust tiers and discounts. Set trial and grace per domain or church. Extend or override. Confirm library proofs if delegated. Platform revenue reports. |
| Domain admin | See the status of every domain church. Manage and pay the domain subscription. Choose the cycle. Invoices and history. Receive reminders. Cannot see other domains. |
| Church billing admin | A separate role with no other admin rights, appointed by the church admin (usually the treasurer). Sees status, active member count and amount due. Pays through evMark. Chooses the cycle. Downloads invoices and receipts. Receives all reminders. Confirms library proofs. |

## How billing state gates the app

Planning v6 and App Flow v2 **disagree** about what members can do in grace and
suspended states. Both versions are shown below. See
[open-questions.md](open-questions.md).

| State | Planning v6 | App Flow v2 |
| --- | --- | --- |
| **Trial** | Full access. Members see nothing. | Full access, including SMS. Admin countdown. |
| **Active** | Full access. The billing widget shows next invoice date, member count and amount due. | Same. |
| **Grace** | Members are **read-only**: no posting, reactions, check-ins or chat. Admins see only billing. Large payment banner. | Members keep **all features**. Admin is **read-only**: no SMS blasts, no content approval. Amber banner. |
| **Suspended** | Members see a "Church subscription paused" screen with no content. Billing pages still work. Restored within 5 minutes of payment. The system admin can restore manually. | Admin panel locked, with no new approvals or content. Members keep existing content and chat. Red banner and reactivation CTA. |
| **Complimentary** | Full access, no invoices. | Full access, no billing notices. |
| **Cancelled** | (status only) | Historical content, chat read-only, no admin tools, a Reactivate button. |

Statuses: `trial | active | grace | suspended | cancelled | complimentary`.

## Data model

```text
subscriptions                 one row per church (per-church) or per domain (per-domain)
  entity_type                 'church' | 'domain'
  entity_id                   church_id or domain_id
  billing_model               'per_church' (default) | 'per_domain'
  billing_cycle               'monthly' | 'quarterly' | 'semi_annual' | 'annual'
  status                      'trial' | 'active' | 'grace' | 'suspended' | 'cancelled' | 'complimentary'
  trial_days, grace_days      per church or domain, defaults from subscription_config
  trial_starts_at             set on verification
  trial_ends_at               trial_starts_at + trial_days
  current_period_start / _end
  billable_member_count       snapshot taken at period start
  billing_admin_id            FK → profiles
  is_complimentary, complimentary_reason, complimentary_ends_at (NULL = indefinite)

subscription_config           global defaults, editable by the system admin
  default_trial_days, default_grace_days
  quarterly_discount_pct, semi_annual_discount_pct, annual_discount_pct
  member_count_min, member_count_max (NULL = unlimited), rate_per_member_tzs, discount_pct

invoices                      one per billing cycle per subscription
  amount_tzs, billing_cycle (snapshot), status 'pending' | 'paid' | 'overdue'
  payment_provider 'evmark', payment_wallet 'mpesa' | 'halopesa' | 'airtel_money' | 'yas'
  evmark_transaction_id

payments                      payment transactions (separate from invoices)

library_payments
  member_id, item_id, proof_url (Storage screenshot)
  status 'pending_verification' | 'approved' | 'rejected', verified_by
```

`subscription_config` mixes single global defaults with per-tier rows. In the
real schema, split it into a config row and a `pricing_tiers` table.

# Privacy and PII note — Sweet Layers

## 1. Inventory from the catalogue

From `Assignment 02/Part A Question 2.md` (35 columns across five files), the **direct identifiers** are all in `customers.csv`: `first_name`, `last_name`, `email`, `phone`. Any one of these can single out a person or contact them directly, so they should never appear in an analyst working copy.

The catalogue flags these **quasi-identifiers** (fields that are not names on their own but become identifying when combined):

| File | Quasi-identifiers |
|---|---|
| `customers.csv` | `customer_id`, `zone`, `signup_date` |
| `orders.csv` | `order_id`, `customer_id`, `order_ts`, `zone`, `promised_at`, `delivered_at` |
| `order_items.csv` | `order_id` |
| `reviews.csv` | `order_id`, `review_date`, `comment` |

The classic risky combination is **zone + signup date**, but `zone + order_ts/delivered_at` is just as linkable, and `customer_id`/`order_id` turn a row into a traceable person once the lookup table exists. `reviews.comment` is unstructured free text and could contain a name, phone number or address even though the column itself is not labelled “direct”. Everything else — `channel`, `fulfilment`, `promo_code`, `discount_amount`, `delivery_fee`, `status`, `acquisition_channel`, `qty`, `unit_price`, `list_price`, `unit_cost`, `category`, `rating`, and the surrogate keys `order_item_id`, `product_id`, `review_id` — is not personal data on its own for these questions.

## 2. Data minimisation: what the analyst actually needs

The owner's questions are about order growth, gross profit, repeat purchasing, channel/campaign allocation, late deliveries, refunds, promo codes, zones and review sentiment. None of them needs a customer's real name, email or phone. An analyst extract should contain only:

- **customers:** tokenised `customer_id`, `zone`, `signup_date` (generalised to month/quarter for cohorts), `acquisition_channel`.
- **orders:** tokenised `order_id` and `customer_id`, `order_ts` (month for trend questions), `channel`, `fulfilment`, `zone`, `promo_code`, `discount_amount`, `delivery_fee`, `status`, `promised_at`, `delivered_at`. Keep promised/delivered timestamps for lateness, but shift them by a customer-level constant so intervals survive without revealing real clock times.
- **order_items:** `order_id`, `product_id`, `qty`, `unit_price`.
- **products:** `product_id`, `category`, `unit_cost`, `list_price`, `product_name` for readable reporting.
- **reviews:** tokenised `order_id`, `review_date` (month), `rating`, and `comment` **only** for the theme/sentiment question, after automated and manual scrubbing.

**Drop completely:** `first_name`, `last_name`, `email`, `phone`. **Pseudonymise:** the join keys `customer_id`, `order_id` and `review_id` into random tokens, with the crosswalk stored separately under access control. **Generalise:** exact dates and timestamps where month/quarter is enough; suppress or bucket any zone×date cell with fewer than five customers. **Scrub:** redact names, emails, phones and order numbers from free text before it leaves the secure zone.

## 3. GDPR and CCPA/CPRA if Sweet Layers served those customers

Under **GDPR**, each purpose needs an Article 6 lawful basis: performance of the sales contract for fulfilment and delivery; legal obligation for tax/accounting records; legitimate interests for fraud prevention and internal analytics, supported by a balancing test; consent for marketing email and non-essential tracking. Article 5 requires purpose limitation, minimisation and storage limitation. Customers gain access, rectification, restriction, portability, objection and **erasure (Art. 17)**. Erasure is not absolute: data may be kept where a legal obligation or overriding legitimate interest applies, and backups follow a documented deletion cycle. A defensible retention schedule is: transaction records for the local statutory tax period (often 6–10 years, set per country); live customer profiles while active plus about 24 months after the last order; marketing consent until withdrawn, with only a suppression flag retained; raw application logs about 12 months; pseudonymised aggregates indefinitely; backups about 35 days.

**CCPA/CPRA** applies only if Sweet Layers meets a threshold (for example, >$25m revenue, 100,000 California consumers/households, or 50% of revenue from selling/sharing personal information). It is a notice-and-rights regime rather than a lawful-basis regime: give notice at collection, and honour rights to know/access, delete, correct, opt out of sale or **sharing**, and limit use of sensitive personal information. Deletion has exceptions — completing the transaction, security, legal compliance, and internal uses aligned with the consumer's expectations — and the business must disclose retention periods or criteria. Service-provider/contractor contracts are required, and “sharing” is broad enough that adtech or a hosted AI vendor can be in scope.

## 4. Rule for AI tools

**May paste:** column names, data dictionary, ERD, aggregate counts, synthetic examples, pseudonymised rows with the crosswalk removed and dates generalised, and redacted comment text — and only into an approved enterprise tool with no-training, no-retention terms. The schema-only prompts used in this coursework were safe.

**May not paste:** raw rows containing `first_name`, `last_name`, `email` or `phone`; `customer_id` joined to order history; raw `reviews.comment`; exact `zone + signup_date/order_ts` combinations that isolate one person; credentials or secrets; or any dataset under a contractual/confidentiality restriction without approval. If a hosted model is not private or the redaction is uncertain, do not paste: use a local model or ask a higher-level question on aggregates only.

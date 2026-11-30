# Step 2 classification — independent AI answer vs my catalogue

**Prompt sent to the AI assistant (this session, with no sight of my catalogue):** “Using only these Step 2 column lists, classify every field by (1) structure, (2) level of measurement, (3) storage type, (4) whether nulls are allowed, and (5) PII risk: direct identifier / quasi-identifier / not PII. Do not assume extra tables exist.”

My reference is `Assignment 02/Part A Question 2.md` (35 columns). The AI returned 35 rows and got **161 of 175 individual labels correct (92.0%)**, but **12 columns had at least one error** (23/35 columns fully correct). It made no errors on storage type, and only one on null allowance. All 14 disagreements are listed below.

## AI answer (recorded as returned, formatted as a table)

| File | Column | Structure | Level | Storage | Nulls | PII |
|---|---|---|---|---|---|---|
| customers | customer_id | Structured | Ratio (sequential ID) | Integer | No | Quasi-identifier |
| customers | first_name | Structured | Nominal | Text | No | Direct identifier |
| customers | last_name | Structured | Nominal | Text | No | Direct identifier |
| customers | email | Structured | Nominal | Text | No | Direct identifier |
| customers | phone | Structured | Nominal | Text | No | Direct identifier |
| customers | zone | Structured | Nominal | Text | No | No |
| customers | signup_date | Structured | Ratio (calendar date) | Date | No | Quasi-identifier |
| customers | acquisition_channel | Structured | Nominal | Text | No | No |
| order_items | order_item_id | Structured | Ratio (auto-increment) | Integer | No | No |
| order_items | order_id | Structured | Nominal (identifier) | Integer | No | No |
| order_items | product_id | Structured | Nominal (identifier) | Integer | No | No |
| order_items | qty | Structured | Ratio (count; zero meaningful) | Integer | No | No |
| order_items | unit_price | Structured | Ratio (money; zero meaningful) | Decimal | No | No |
| orders | order_id | Structured | Nominal (identifier) | Integer | No | No |
| orders | customer_id | Structured | Nominal (identifier) | Integer | No | Quasi-identifier |
| orders | order_ts | Structured | Ratio (timestamp) | Timestamp | No | No |
| orders | channel | Structured | Nominal | Text | No | No |
| orders | fulfilment | Structured | Nominal | Text | No | No |
| orders | zone | Structured | Nominal | Text | No | Quasi-identifier |
| orders | promo_code | Structured | Nominal | Text | No | No |
| orders | discount_amount | Structured | Ratio (money; zero meaningful) | Decimal | No | No |
| orders | delivery_fee | Structured | Ratio (money; zero meaningful) | Decimal | No | No |
| orders | status | Structured | Nominal | Text | No | No |
| orders | promised_at | Structured | Interval (timestamp; differences meaningful) | Timestamp | No | Quasi-identifier |
| orders | delivered_at | Structured | Interval (timestamp; differences meaningful) | Timestamp | Yes | Quasi-identifier |
| products | product_id | Structured | Nominal (identifier) | Integer | No | No |
| products | product_name | Structured | Nominal | Text | No | No |
| products | category | Structured | Nominal | Text | No | No |
| products | list_price | Structured | Ratio (money; zero meaningful) | Decimal | No | No |
| products | unit_cost | Structured | Ratio (money; zero meaningful) | Decimal | No | No |
| reviews | review_id | Structured | Ratio (sequence) | Integer | No | No |
| reviews | order_id | Structured | Nominal (identifier) | Integer | No | No |
| reviews | review_date | Structured | Interval (calendar date) | Date | No | Quasi-identifier |
| reviews | rating | Structured | Interval (1–5 equal steps) | Integer | No | No |
| reviews | comment | Structured | Nominal | Text | No | No |

## Every disagreement

| # | Field | Attribute | AI said | My catalogue said | Right | Why |
|---:|---|---|---|---|---|---|
| 1 | `customers.customer_id` | Level | Ratio (sequential ID) | Nominal (identifier) | **Catalogue** | An ID labels a row; `50003 - 1003` and “twice the ID” are meaningless. Numeric appearance does not make a quantity. |
| 2 | `customers.zone` | PII | No | Quasi-identifier | **Catalogue** | Zone alone is coarse, but `zone + signup_date` (or `zone + order_ts`) can single out a customer. The catalogue flags it as linkable. |
| 3 | `customers.signup_date` | Level | Ratio (calendar date) | Interval (calendar date) | **Catalogue** | Elapsed days are meaningful, but a calendar date has no true zero: “twice 2025-01-02” is undefined. Ratio needs a meaningful zero. |
| 4 | `order_items.order_item_id` | Level | Ratio (auto-increment) | Nominal (identifier) | **Catalogue** | Same ID trap: an auto-incrementing key is a label, not a count of anything. |
| 5 | `order_items.order_id` | PII | No | Quasi-identifier | **Catalogue** | The FK links an item row to an order, then to a customer. Linkability is exactly what a quasi-identifier records. |
| 6 | `orders.order_id` | PII | No | Quasi-identifier | **Catalogue** | Same reason: the order key connects customer, items, timestamps and review. It is not a contact detail, but it is re-identifying when joined. |
| 7 | `orders.order_ts` | Level | Ratio (timestamp) | Interval (timestamp) | **Catalogue** | Time differences are meaningful; the calendar origin is arbitrary, so there is no true zero and no ratio scale. |
| 8 | `orders.order_ts` | PII | No | Quasi-identifier | **Catalogue** | A precise timestamp combined with `zone` or `customer_id` is highly identifying; the catalogue flags it. |
| 9 | `orders.promo_code` | Nulls | No | Yes | **Catalogue** | The source leaves it blank when no promotion applies (visible in the first sample rows). Declaring `No` would break an import that expects blanks. |
| 10 | `reviews.review_id` | Level | Ratio (sequence) | Nominal (identifier) | **Catalogue** | A review number is a row label, not a measured quantity. |
| 11 | `reviews.order_id` | PII | No | Quasi-identifier | **Catalogue** | It ties the review to a specific customer order, so it is linkable personal data even without a name. |
| 12 | `reviews.rating` | Level | Interval (1–5 equal steps) | Ordinal | **Catalogue** | Stars rank satisfaction, but equal spacing between 1–2, 2–3 etc. is not guaranteed. Median/mode are safe; a mean assumes equal spacing. |
| 13 | `reviews.comment` | Structure | Structured | Unstructured (free text) | **Catalogue** | The CSV column is structured, but its *content* is free text. The catalogue explicitly separates the container from the field content. |
| 14 | `reviews.comment` | PII | No | Quasi-identifier | **Catalogue** | The 20 observed comments happen to contain no names, but schema-level classification must assume free text can contain a name, phone or address. |

## What the comparison shows

The AI was strong on the easy parts: all four direct identifiers, all storage types, money/count fields (`qty`, `unit_price`, `list_price`, `unit_cost`, discounts, fees), and the nullable `delivered_at` were correct. Its errors cluster in exactly the two traps warned about:

- **Scale traps.** It called four ID fields and two date/timestamp fields “Ratio”, and called star ratings “Interval”. The rule that fixes all seven is: ask whether a true zero exists and whether arithmetic is meaningful. IDs are nominal; dates/timestamps are interval; ratings are ordinal.
- **Quasi-identifier traps.** It marked five linkable fields as `No`. “Not a name or email” does not mean “not personal data”: keys and precise date/location combinations become identifying when joined.

**Outcome:** no change to my Step 2 catalogue was justified; all 14 disagreements were errors in the AI answer. This is why the catalogue was hand-verified rather than accepted from the assistant: confident, fluent output still failed on the semantic distinctions that matter most for measurement choices and privacy handling.

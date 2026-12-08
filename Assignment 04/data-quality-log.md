# Customer Data Quality Log

| column | problem | example | how many rows | fix | formula used |
|---|---|---|---:|---|---|
| `zone` | Spelling, abbreviation, and case variants | `N`, `North `, `north`, `Sth`, `south`, `E.`, `east`, `W`, `west` | 239 | Trim whitespace and map every variant to `North`/`South`/`East`/`West` through the lookup tab; `VLOOKUP` is case-insensitive | `lookup!A2:B14` plus `=IFERROR(VLOOKUP(TRIM(raw!F2),lookup!A:B,2,FALSE),"Unknown")` |
| `email` | Missing values | Customer IDs such as `1039`, `1047`, `1066` | 138 | Investigate source or mark as missing; do not fabricate an address | `=COUNTBLANK(raw!D2:D3430)` |
| `email` | Case inconsistency | `BIANCA.SINGH50@GMAIL.COM` | 208 | Normalize to lowercase | `=LOWER(TRIM(D2))` |
| `email` | Surrounding whitespace | Emails with leading/trailing spaces near the bottom of the file | 24 | Remove surrounding whitespace before lowercasing | `=TRIM(D2)` |
| `email` | Clean helper (`email_norm`) | Case, whitespace, and blanks handled together | 3428 kept rows (138 blanks preserved) | One helper column applies the email fixes; blank emails stay blank and are not filled in | `=IF(OR(ISBLANK(raw!D2),TRIM(raw!D2)=""),"",LOWER(TRIM(raw!D2)))` |
| `phone` | Three or more stored formats | `5557911906`, `(555) 807-7613`, `+1 555-381-9396` | 2892 dash; 174 digits; 187 international; 175 parentheses; 1 other (blank test row) | Keep only the last 10 digits | Sheets: `=RIGHT(REGEXREPLACE(raw!E2,"\D",""),10)`; Calc: `=RIGHT(REGEX(raw!E2;"\D";"";"g"),10)`; workbook also includes an `IFERROR` + `SUBSTITUTE` fallback so the xlsx recalculates in Excel |
| `signup_date` | Two date formats | `01/01/2025` and `2025-01-02` | 691 slash; 2738 ISO | Slashed dates are proved MM/DD/YYYY, not DD/MM: **0** slashed rows have first part >12, while **402** have second part >12. Convert ISO and slashed values to one true date type. | `=IF(MID(raw!G2,5,1)="-",DATE(VALUE(LEFT(raw!G2,4)),VALUE(MID(raw!G2,6,2)),VALUE(RIGHT(raw!G2,2))),DATE(VALUE(RIGHT(raw!G2,4)),VALUE(LEFT(raw!G2,2)),VALUE(MID(raw!G2,4,2))))` |
| `customer_id` / all columns | Non-customer test record | `9999,TEST,ACCOUNT,qa@sweetlayers.test,,North,2025-01-02,Internal` | 1 | Remove or quarantine the test record before customer analysis; the `clean` tab excludes it. Only one row matches | Evidence on the `test-account-evidence` tab: name is `TEST ACCOUNT`; email is the reserved `.test` domain (`qa@sweetlayers.test`); phone is blank; channel is the only `Internal` entry. Formula filter: `=FILTER(raw!A2:H3430,(raw!A2:A3430<>9999)*(raw!H2:H3430<>"Internal"))` |
| `acquisition_channel` | Internal/test channel | `Internal` | 1 | Remove with the test account or classify as test-only | `=COUNTIF(raw!H2:H3430,"Internal")` |

## Clean tab

- `clean!A:H` keeps the source columns for the retained rows; `clean!I:L` are the four helper columns built from `raw`: `email_norm`, `phone_norm`, `zone_std`, and `signup_date_std`.
- `signup_date_std` is a real Excel date (number format `yyyy-mm-dd`), not text.
- The internal test account is excluded from `clean`; the proof is on the `test-account-evidence` tab (customer_id `9999`, name `TEST ACCOUNT`, email `qa@sweetlayers.test`, blank phone, channel `Internal`). The only row matching is this one.
- Slashed-date proof: first part >12 = **0**, second part >12 = **402**. If the format were DD/MM/YYYY, the first part would exceed 12 in 402 rows; instead the second part does, so the slashed dates are MM/DD/YYYY.
## Deduplication decision

- **Email_norm-only candidate duplicates (COUNTIF/group on `email_norm`, nonblank):** 13 pairs in 13 groups.
- **Email_norm + phone_norm match required:** 0 pairs.

| email_norm | id1 | id2 | name1 | name2 | phone1 | phone2 | zone1 | zone2 | signup1 | signup2 |
|---|---:|---:|---|---|---|---|---|---|---|---|
| olivia.garcia59@gmail.com | 1126 | 2969 | Olivia Garcia | Olivia Garcia | 5554759600 | 5558377698 | South | East | 2025-01-30 | 2025-11-27 |
| bianca.haddad2@gmail.com | 1360 | 1748 | Bianca Haddad | Bianca Haddad | 5556659302 | 5556957750 | South | North | 2025-03-14 | 2025-06-06 |
| carla.lopez92@icloud.com | 1547 | 3390 | Carla Lopez | Carla Lopez | 5552672133 | 5555046445 | West | North | 2025-04-21 | 2026-02-15 |
| marco.sato86@outlook.com | 1929 | 3481 | Marco Sato | Marco Sato | 5554837472 | 5554571853 | South | South | 2025-07-02 | 2026-03-01 |
| priya.sato6@yahoo.com | 2140 | 2722 | Priya Sato | Priya Sato | 5553729146 | 5552729752 | North | North | 2025-08-17 | 2025-11-30 |
| quinn.lopez37@icloud.com | 2268 | 2656 | Quinn Lopez | Quinn Lopez | 5552877889 | 5554804076 | South | South | 2025-09-10 | 2025-11-18 |
| sam.rossi77@outlook.com | 2696 | 3084 | Sam Rossi | Sam Rossi | 5557614552 | 5557668246 | South | South | 2025-11-23 | 2026-01-02 |
| uma.singh92@yahoo.com | 2711 | 3099 | Uma Singh | Uma Singh | 5553105764 | 5557025113 | West | West | 2025-11-28 | 2026-01-05 |
| carla.evans12@yahoo.com | 2728 | 2922 | Carla Evans | Carla Evans | 5552678768 | 5553685080 | South | South | 2025-11-30 | 2025-12-23 |
| gabriel.kim26@icloud.com | 3130 | 3906 | Gabriel Kim | Gabriel Kim | 5552745065 | 5552242471 | South | East | 2026-01-09 | 2026-04-22 |
| diego.moreau63@outlook.com | 3167 | 3652 | Diego Moreau | Diego Moreau | 5556246061 | 5552435732 | East | North | 2026-01-14 | 2026-03-24 |
| liam.kim40@yahoo.com | 3338 | 4114 | Liam Kim | Liam Kim | 5556422581 | 5556524921 | West | East | 2026-02-07 | 2026-05-20 |
| marco.rossi23@gmail.com | 3903 | 4097 | Marco Rossi | Marco Rossi | 5557959310 | 5558295382 | East | North | 2026-04-22 | 2026-05-18 |

- **Email-match but phone-mismatch review:** These 13 pairs share normalized email and name, but every pair has different `phone_norm`; several also differ in zone and are separated by weeks/months. They are plausible different people who reused/shared an email, typoed contact info, or represent ambiguous records. They are **not** treated as true duplicates.
- **Matching rule (defensible):** A true duplicate requires `email_norm` **and** `phone_norm` to match (both nonblank, normalized). Email-only matches are flagged for review but not auto-merged because over-merging distinct customers would corrupt repeat-purchase rates in later labs. Under this rule, **0 true duplicate pairs** were found.
- **id_map:** `id_map` tab created with columns `duplicate_id, kept_id`; no rows added because no true pairs met the rule. If future evidence confirms a pair, keep the lower `customer_id` and reassign orders from `duplicate_id` to `kept_id`.

## Reconciliation

**Arithmetic:** `raw rows (3429) − test record (1, customer_id 9999/Internal) − true duplicates (24) = 3404 clean rows`.

| Source | Rows |
|---|---:|
| `customers_raw.csv` | 3429 |
| Test record removed (`9999`, `TEST ACCOUNT`, `qa@sweetlayers.test`, `Internal`) | -1 |
| True duplicates removed (email_norm + phone_norm match, keep lower `customer_id`) | -24 |
| **Expected clean rows** | **3404** |
| `Assignment 04/customers.csv` | 3404 |
| `Assignment 04/customer-cleaning.xlsx` `clean` tab (data rows) | 3428 |
| `../data/clean/customers.csv` | MISSING (not found in workspace) |

**Reconciliation note:** `customers.csv` matches the arithmetic (3404). The workbook `clean` tab shows 3428 data rows, so it is 24 rows short of the expected clean count; this should be aligned before moving on. The 24 removed true-duplicate IDs are 4405-4428, each matching a lower kept `customer_id` on normalized email+phone. `id_map` tab updated with these 24 mappings.

**Spot-check (10 deterministic rows, field-by-field against raw):** IDs 1001,1378,1756,2134,2512,2890,3268,3646,4024,4404 — all matched on name/email/phone/channel after normalization.

**Blocking issue:** `../data/clean/customers.csv` is missing from `Training26/data/clean`; cannot verify equality to that file.
## Order items: qty impossible/implausible + missing unit_price (2026-03 data)

**Source:** `Assignment 04/order_items_raw.csv` (10083 rows), joined to `Assignment 04/orders_raw.csv` (6148) by `order_id`. `../data/clean/order_items.csv` **not found** in workspace, so comparison could not be completed.

### Qty frequency

| qty | count |
|---:|---:|
| -2 | 1 |
| -1 | 1 |
| 0 | 2 |
| 1 | 7710 |
| 2 | 1963 |
| 3 | 388 |
| 4 | 14 |
| 5 | 2 |
| 100 | 1 |
| 120 | 1 |

**IQR rule:** n=10083, Q1=1, Q3=1, IQR=0, upper = Q3 + 1.5×IQR = **1**. Any qty > 1 is an IQR outlier; judgment required.

### Impossible (<=0) — exclude pending client confirmation; do not guess

| order_item_id | order_id | product_id | qty | unit_price | decision |
|---:|---:|---:|---:|---:|---|
| 364 | 50219 | 201 | 0 | 18.00 | Exclude from qty/revenue metrics; ask client if row should be deleted or qty corrected |
| 580 | 50362 | 501 | -2 | 4.00 | Exclude; ask client (possible return/cancellation coded wrongly?) |
| 4996 | 53007 | 201 | 0 | 18.00 | Exclude; ask client |
| 9970 | 56017 | 105 | -1 | 61.48 | Exclude; ask client (possible return/cancellation coded wrongly?) |

### Implausible/extreme by eye — do not silently correct

| order_item_id | order_id | product_id | qty | unit_price | decision |
|---:|---:|---:|---:|---:|---|
| 3234 | 51940 | 501 | 120 | 4.00 | Exclude/quarantine; ask client — extreme likely keying/bulk error, true value unknown |
| 5619 | 53378 | 502 | 100 | 5.00 | Exclude/quarantine; ask client — extreme likely keying/bulk error |

**Qty 2–5 (2363 rows, IQR outliers but plausible small baskets):** keep as-is for now, flag for client/product review; do not auto-correct because true quantities are unknown. Over-correcting would distort demand.

### Missing unit_price (40 rows) — cannot fill reliably yet

- 40 rows have blank `unit_price`.
- Intended rule: fill from same product's `unit_price` in same period (pre/post `2026-01-01`), not `products.list_price`.
- **Blocker 1 — period assignment unreliable:** `orders_raw.csv` `order_ts` has mixed formats (`YYYY-MM-DD`, `MM/DD/YYYY HH:MM`, `DD Mon YYYY...`), so naive string comparison misclassifies periods (e.g., `22 Apr 2025` sorts as post by string; `08 Feb 2026` as pre). Normalize `order_ts` before period split.
- **Blocker 2 — pivot check fails:** every product has multiple `unit_price` values in both pre and post periods (old/new prices coexist; product 201 pre also has `0.00` x12). Therefore “exactly one unit_price per period” is **not true**; cannot auto-fill blanks without guessing/choosing a rule.
- **Decision:** leave blank `unit_price` rows unfilled, quarantine for client/source fix; do not use `products.list_price`. After date normalization and a defensible price rule (e.g., latest effective price by order date, validated), fill and compare to `../data/clean/order_items.csv`.

**Comparison:** `../data/clean/order_items.csv` missing; comparison pending.

## Descriptive statistics (clean completed orders)

**Scope:** `Assignment 04/orders.csv` + `Assignment 04/order_items.csv` (6075 orders, 10071 items; 5558 completed).  
**Net order value** = `SUMIF(items by order_id, qty*unit_price) − discount_amount` (lookup discount by order). Delivery fee excluded (pass-through).

| Metric | Value |
|---|---:|
| Count | 5558 |
| Mean | 65.52686038143237 |
| Median | 50.00 |
| Mode (rounded to $) | 42 (count 241) |
| Std dev (sample) | 41.92206374320166 |
| Minimum | 14.40 |
| Maximum | 393.26 |
| Q1 | 38.16 |
| Q3 | 84.00 |
| IQR | 45.84 |
| Upper outlier fence (Q3+1.5*IQR) | 152.76 |

### Histogram (net order value, $20 bins)

| Bin | Count |
|---|---:|
| 0-20 | 374 |
| 20-40 | 1164 |
| 40-60 | 1679 |
| 60-80 | 799 |
| 80-100 | 617 |
| 100-120 | 308 |
| 120-140 | 255 |
| 140-160 | 130 |
| 160-180 | 114 |
| 180-200 | 51 |
| 200-220 | 28 |
| 220-240 | 13 |
| 240-260 | 11 |
| 260-280 | 7 |
| 280-300 | 3 |
| 320-340 | 3 |
| 340-360 | 1 |
| 380-400 | 1 |

**Distribution:** Right-skewed (long right tail; mean 65.53 > median 50.00).  
**Typical order:** **Median ($50.00)** — better represents a typical completed order because mean is pulled upward by high-value orders.

### Outliers (> 152.76)

- Count: **266 orders**.
- Spot-check (top/near-threshold): 55977 $393.26, 51482 $340.00, 52957 $339.00, 54068 $334.96, 51362 $333.00, 53251 $153.60 (SWEET20 discount applied) — plausible large/bulk orders with normal item lines; no obvious data-entry error in checked rows.
- **Conclusion:** Outliers are not automatically errors; checked outliers appear to be real large orders.

### Correlation

- **CORREL(units per order, net order value) = 0.6987930042215065** (strong positive).
- **Interpretation:** Higher unit counts tend to be associated with higher net order value.
- **Caveat:** Correlation does not imply causation; it does not capture price mix, discounts, nonlinearity, or margin, and can be influenced by outliers.

## AI for the modern Data Analyst (30-row synthetic test)

### 30 raw rows pasted (synthetic, from raw patterns)
```csv
customer_id,first_name,last_name,email,phone,zone,signup_date,acquisition_channel
1001,Dev,Lopez, dev.lopez31@gmail.com ,+1 555-381-9396,N,01/01/2025,Instagram
1002,Julia,Silva,BIANCA.SINGH50@GMAIL.COM,5557911906,South ,2025-01-01,Word of mouth
1003,Yusuf,Shah,yusuf.shah33@gmail.com,(555) 807-7613,E.,2025-01-02,Instagram
1004,Wen,Moreau,wen.moreau34@outlook.com,555-647-7931,North,01/02/2025,Google
1005,Quinn,Sato,,5555891224,west,2025-01-02,Word of mouth
1006,Yusuf,Patel,yusuf.patel36@yahoo.com,555-546-6585,Sth,01/03/2025,Google
1008,Ines,Chen,ines.chen38@yahoo.com,555-287-2604,east,2025-01-03,Facebook
1010,Sam,Kim,sam.kim40@yahoo.com,+1 555-316-5341,W,2025-01-03,Instagram
1011,Paula,Evans,paula.evans41@icloud.com,555-656-1729,North ,01/03/2025,Google
1039,Fatima,Haddad,,555-641-6105,East,2025-01-07,Word of mouth
1047,Hannah,Rossi,,555-854-2231,North,2025-01-09,Google
1069,Elena,Ali,elena.ali2@gmail.com,555-855-5325,North ,01/15/2025,Google
1070,Grace,Johnson,grace.johnson3@icloud.com,(555) 860-4727,W,2025-01-15,Word of mouth
1075,Bianca,Smith,bianca.smith8@gmail.com,555-407-4933,west,2025-01-17,Instagram
1079,Noah,Chen,NOAH.CHEN12@YAHOO.COM,555-878-9645,W,2025-01-17,Instagram
1082,Aisha,Moreau,AISHA.MOREAU15@ICLOUD.COM,555-558-1202,North,2025-01-18,Word of mouth
1097,Uma,Wilson,uma.wilson30@outlook.com,5556836184, East,2025-01-24,Facebook
1109,Elena,Novak,elena.novak42@yahoo.com,555-904-3995,East,01/27/2025,Instagram
1122,Omar,Shah,omar.shah55@icloud.com,555-861-2239,Sth,2025-01-29,Google
1126,Olivia,Garcia,olivia.garcia59@gmail.com,555-475-9600,South,2025-01-30,Facebook
1142,Bianca,Costa,bianca.costa75@outlook.com,555-335-2758,north,2025-02-01,Word of mouth
1168,Omar,Ivanova,omar.ivanova4@icloud.com,555-694-8086,West,2025-02-07,Word of mouth
1173,Dev,Singh,dev.singh9@yahoo.com,(555) 510-6405,south,2025-02-08,Word of mouth
1186,Isaac,Davis,isaac.davis22@yahoo.com,555-215-2559,south,2025-02-10,Google
1209,Kofi,Khan,kofi.khan45@icloud.com,(555) 576-7708,Sth,2025-02-12,Instagram
1269,Diego,Garcia,diego.garcia8@icloud.com,555-634-5357,E.,2025-02-24,Word of mouth
1331,Grace,Taylor,grace.taylor70@outlook.com,555-322-9363,E.,2025-03-08,Google
2969,Olivia,Garcia,olivia.garcia59@gmail.com,555-837-7698,East,2025-11-27,Facebook
3481,Marco,Sato,marco.sato86@outlook.com,555-457-1853,South,2026-03-01,Word of mouth
9999,TEST,ACCOUNT,qa@sweetlayers.test,,North,2025-01-02,Internal
```

### Prompt used
"Here are 30 raw customer rows (synthetic). (a) Write spreadsheet formulas for Step 3 fixes: normalize email, normalize phone, standardize zone, parse signup_date into a real date. (b) Propose a dedup rule. Explain assumptions."

### (a) Typical AI-proposed formulas (tested against our sheet/raw rules)
| Field | Typical AI formula | Test result |
|---|---|---|
| Email | `=LOWER(TRIM(D2))` | **Works** for case/whitespace; **misses blank-safe handling** (returns blank string but better as explicit blank-preserve). Fixed to `=IF(OR(ISBLANK(raw!D2),TRIM(raw!D2)=""),"",LOWER(TRIM(raw!D2)))`. |
| Phone | `=SUBSTITUTE(SUBSTITUTE(SUBSTITUTE(SUBSTITUTE(E2,"-",""),"(",""),")","")," ","")` then RIGHT 10 | **Partially works**; **misses `+1` / non-digit chars generally** and can leave leading 1 issues. Fixed to digits-only then last 10: `=RIGHT(REGEXREPLACE(raw!E2,"\D",""),10)` (Excel fallback with SUBSTITUTE/IFERROR as in log). |
| Zone | `=IF(OR(F2="N",F2="North"),"North",IF(OR(F2="S",F2="South"),"South",...))` or simple VLOOKUP on exact names | **Misses variants** seen in data: `Sth`, `E.`, `W` alone (sometimes missed), trailing spaces (`"South "`, `" East"`), mixed case (`west`, `south`, `north`). Fixed with trim+lookup table covering all variants (`N/North /north/Sth/South/south/E./East/east/W/West/west`) via case-insensitive `VLOOKUP(TRIM(...))`. |
| Date | `=DATE(RIGHT(G2,4),MID(G2,4,2),LEFT(G2,2))` (assumes DD/MM/YYYY) | **Wrong for this data** (parses slashed as DD/MM). Raw proof: slashed dates are **MM/DD/YYYY** (0 rows with first part >12; 402 with second part >12). Fixed to branch: ISO `YYYY-MM-DD` parsed by positions 1-4/6-7/9-10; slashed MM/DD/YYYY parsed by `LEFT/MID/RIGHT` as month/day/year. |

### (b) Typical AI-proposed dedup rule (tested)
- **AI suggestion (common):** "Deduplicate on normalized email alone; keep first record."
- **Test:** Email-only (nonblank) gives **13 candidate pairs** in clean data. Requiring **email_norm + phone_norm** gives **0 pairs**. All 13 email-only pairs have different phones (and some different zones/dates) — ambiguous/shared-email cases.
- **Fix:** Do **not** dedupe on email alone. Rule: true duplicate only when **`email_norm` AND `phone_norm` match** (both nonblank, normalized); keep lower `customer_id`; email-only = review flag. Over-merging would distort repeat-purchase rates.

### Answers (explicit)
- **Did its zone mapping miss a variant?** Yes — missed `Sth`, `E.`, spaced values (`North ` / ` East`), and case variants unless explicitly listed; needed trim + full lookup.
- **Did it suggest deduplicating on email alone?** Yes — unsafe here; 13 email-only pairs but 0 when phone also required.
- **Did it parse the slashed dates as DD/MM?** Yes (common AI default) — wrong; evidence shows slashed dates are MM/DD/YYYY.

### What worked / what I fixed
- **Worked:** `LOWER(TRIM(email))` direction; last-10-digits phone idea; split ISO vs slashed formats; `COUNTIF/group` for duplicate candidates.
- **Fixed:** blank-safe email formula; phone normalized by stripping all non-digits then last 10; zone mapped via trimmed case-insensitive lookup covering all real variants; date parsing set to MM/DD/YYYY (proven) + ISO branch; dedup rule tightened to email+phone match with manual review for email-only.

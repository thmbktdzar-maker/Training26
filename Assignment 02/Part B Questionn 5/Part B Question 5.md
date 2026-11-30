# Sweet Layers — public-holiday API and demand spikes

## The API result

Endpoint: `https://date.nager.at/api/v3/PublicHolidays/2025/US`
Fetched with PowerShell `Invoke-WebRequest` (pandas/Python is not installed here).
Retrieved: **2026-11-30 00:02 PST** (the response `Date` header was `Mon, 30 Nov 2026 08:02:35 GMT`). Raw response saved as `us_holidays_2025.json` (3,705 bytes).

Format: a **single JSON array of objects**, not newline-delimited JSON. Loaded in DuckDB 2.0.1 with:

```sql
LOAD json;
CREATE TABLE holidays_raw AS
SELECT * FROM read_json_auto('us_holidays_2025.json', format = 'array');

-- 17 API rows collapse to 14 distinct dates (county/type variants repeat a date)
CREATE TABLE holidays AS
SELECT DISTINCT CAST(date AS DATE) AS h FROM holidays_raw;
```

Fields (DuckDB-inferred types):

| Field | Type | Meaning / example |
|---|---|---|
| `date` | DATE | `2025-01-01` |
| `localName` | VARCHAR | `Martin Luther King, Jr. Day` |
| `name` | VARCHAR | English name; `Washington's Birthday` → `Presidents Day` |
| `countryCode` | VARCHAR | `US` |
| `fixed` | BOOLEAN | `false` for moveable feasts |
| `global` | BOOLEAN | `true` for nationwide dates |
| `counties` | VARCHAR[] | `null` when global, otherwise e.g. `['US-CA', …]` |
| `launchYear` | “null” | all values are null for US 2025 |
| `types` | VARCHAR[] | `['Public','Bank']`, `['Observance']`, `['School','Authorities']`, etc. |

There are **17 rows but only 14 distinct dates**: `2025-04-18` appears twice (Public + Optional county sets) and `2025-10-13` three times (Columbus Day global/county variants and Indigenous Peoples' Day). Dates were deduplicated before counting.

## Orders per day: 7 days before each holiday vs other days

Method: for each distinct holiday date `H`, the “pre-holiday” window is `H-7 … H-1` inclusive. Analysis is restricted to 2025 calendar days so the 2025 holiday list is compared against the same year. `2025-01-01` has no in-year pre-window (its window is 2024-12-25…31), so it contributes no pre-window days but is still counted as a holiday day. Overlapping windows (e.g. Lincoln's Birthday and Presidents Day overlap on 10–11 Feb) are counted once in the summary, and a date is labelled `pre_holiday` before `holiday`, so `2025-02-12` itself falls in the Presidents Day pre-window rather than the holiday group.

```sql
CREATE TABLE pre AS
SELECT h.h, (h.h - i * INTERVAL 1 DAY)::DATE AS d
FROM holidays h, range(1, 8) AS t(i);

-- daily counts from ../orders.csv, zero-filled over 2025, then tagged
-- pre_holiday / holiday / other
```

`orders.csv` holds 6,075 orders overall; the 3,707 orders dated in 2025 are used here.

| Group | Days | Orders | Orders/day |
|---|---:|---:|---:|
| 7 days before a public holiday | 89 | 958 | **10.76** |
| Other days (not pre-window, not holiday) | 263 | 2,621 | **9.97** |
| Holiday dates themselves | 13 | 128 | 9.85 |

Overall the pre-holiday days are only about **8% busier** than other days, and holiday days are not busier at all. The aggregate hides two large, specific effects:

| Holiday | Orders in its 7-day window | Orders/day | Busiest day in window |
|---|---:|---:|---|
| 2025-01-20 MLK Jr. Day | 45 | 6.43 | 9 |
| 2025-02-12 Lincoln's Birthday | 82 | 11.71 | 20 (Feb 11) |
| 2025-02-17 Presidents Day | 115 | 16.43 | 29 (Feb 14) |
| 2025-04-18 Good Friday | 57 | 8.14 | 11 |
| 2025-05-08 Truman Day | 66 | 9.43 | 18 (May 7) |
| 2025-05-26 Memorial Day | 56 | 8.00 | 13 |
| 2025-06-19 Juneteenth | 49 | 7.00 | 10 |
| 2025-07-04 Independence Day | 56 | 8.00 | 15 |
| 2025-09-01 Labor Day | 65 | 9.29 | 14 |
| 2025-10-13 Columbus Day | 80 | 11.43 | 16 |
| 2025-11-11 Veterans Day | 70 | 10.00 | 12 |
| 2025-11-27 Thanksgiving | 79 | 11.29 | 16 |
| 2025-12-25 Christmas Day | **174** | **24.86** | 33 (Dec 19) |

Example daily counts:

- Christmas window: Dec 18 = 30, 19 = 33, 20 = 30, 21 = 25, 22 = 24, 23 = 16, 24 = 16.
- Presidents Day window: Feb 10 = 16, 11 = 20, 12 = 19, 13 = 17, **14 = 29**, 15 = 4, 16 = 10.

If the Christmas window (Dec 18–24) is removed, pre-holiday days average **9.56** orders/day versus **9.97** on other days — i.e. slightly *lower*, not higher.

**Is there a visible effect?** Only for a couple of occasions. Christmas week is genuinely large; the February number is mostly driven by 14 Feb, which is not a public holiday at all. There is no general “week before a public holiday” lift.

## Does this source fit the question?

No. Searching `localName` for `valentine` or `mother` returns **0 matches**. Nager's US feed is a public/legal-holiday calendar (plus a few observances such as Lincoln's Birthday and Truman Day). Sweet Layers cares about **retail demand occasions**, which include Valentine's Day (14 Feb) and Mother's Day (second Sunday in May). The data shows the cost of that mismatch:

- `2025-02-14` had **29 orders** — the sixth-highest day of 2025 — yet the API does not list it. It sits inside the Presidents Day window, so the analysis wrongly credits the spike to Presidents Day.
- `2025-05-10` and `2025-05-11` had 25 and 22 orders around Mother's Day; the API only offers `2025-05-08 Truman Day`, which is a different occasion.

A better ready-made source would be a broader **holidays-and-observances calendar** (for example timeanddate.com's US holidays/observances list, or a configurable calendar library that includes commercial observances), not a public-holiday-only API.

Best approach is to build and own the date list:

- Valentine's Day: fixed `February 14` each year.
- Mother's Day: second Sunday in May = first Sunday of May + 7 days (`pd.Timestamp('2025-05-01') + pd.offsets.Week(weekday=6, n=1) + pd.Timedelta(days=7)`, or simply `WOM-2SUN`).
- Add other retail drivers deliberately: Halloween (31 Oct), Black Friday (Friday after Thanksgiving), Cyber Monday, Easter, etc.
- Store one row per occasion with `date`, `occasion`, `category`, and `source`, then join to daily order counts. Validate by checking observed spikes, but do not *derive* the calendar from the same orders if the calendar will be used to forecast future demand.

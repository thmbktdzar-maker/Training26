# Review comment themes — AI labels and human verification

`reviews.csv` has 1,561 rows and **20 distinct comments**. I asked the AI assistant (this session) to assign exactly one of `taste`, `decoration`, `delivery/lateness`, `price/size`, `wrong item`, or `other` to each distinct comment. The `ai_theme` column below is the AI output; `verified_theme` is my hand-checked label.

## Distinct comments with AI and verified labels

```sql
SELECT comment, count(*) AS n
FROM read_csv_auto('reviews.csv')
GROUP BY comment
ORDER BY comment;
```

| # | comment | n | AI theme | Verified theme | Status |
|---:|---|---:|---|---|---|
| 1 | Arrived two hours late, party had started. | 24 | delivery/lateness | delivery/lateness | accepted |
| 2 | Beautiful cake, everyone loved it. | 151 | taste | taste | accepted |
| 3 | Best cheesecake in town. | 143 | taste | taste | accepted |
| 4 | Cake came late and the box was crushed. | 19 | delivery/lateness | delivery/lateness | accepted |
| 5 | Cake was dry. | 24 | taste | taste | accepted |
| 6 | Decent. Icing was too sweet for me. | 49 | taste | taste | accepted |
| 7 | Decoration did not match the photo. | 24 | decoration | decoration | accepted |
| 8 | Delicious and arrived on time! | 141 | delivery/lateness | taste | **corrected** |
| 9 | Delivery was very late, cake was good though. | 20 | taste | delivery/lateness | **corrected** |
| 10 | Easy ordering, friendly driver. | 164 | other | delivery/lateness | **corrected** |
| 11 | Fine, nothing special. | 30 | other | other | accepted |
| 12 | Good cake, packaging could be better. | 30 | decoration | other | **corrected** |
| 13 | Great decoration, exactly as pictured. | 164 | decoration | decoration | accepted |
| 14 | Kids loved the cupcakes. | 158 | taste | taste | accepted |
| 15 | Late delivery and no update from the driver. | 23 | delivery/lateness | delivery/lateness | accepted |
| 16 | Moist, not too sweet. Will order again. | 158 | taste | taste | accepted |
| 17 | Perfect for the party. | 148 | other | other | accepted |
| 18 | Tasty but a bit small for the price. | 39 | taste | price/size | **corrected** |
| 19 | Waited all afternoon. Not ordering again. | 23 | delivery/lateness | delivery/lateness | accepted |
| 20 | Wrong flavour delivered. | 29 | wrong item | wrong item | accepted |

The full machine-readable table, including a verification note for every row, is in `review_theme_verified.csv`.

## Hand-verification decisions

I used three rules: pick the **primary** subject; treat the clause after “but” as the real complaint; and do not force packaging or occasion-fit into a product theme.

The five corrections were:

1. **“Delicious and arrived on time!”** — AI chose delivery because of “on time”, but the praise is for the food; on-time arrival is only a secondary positive. → `taste`.
2. **“Delivery was very late, cake was good though.”** — AI chose taste because of “cake was good”, but the “though” clause shows lateness is the point. → `delivery/lateness`.
3. **“Easy ordering, friendly driver.”** — AI chose `other` for the ordering phrase, but “friendly driver” is a delivery-person comment, which is closer to the delivery theme. → `delivery/lateness`.
4. **“Good cake, packaging could be better.”** — AI chose decoration from “packaging”, but packaging condition is not cake decoration and there is no packaging theme. → `other`.
5. **“Tasty but a bit small for the price.”** — AI chose taste from the first word, but “but a bit small for the price” is the actual issue. → `price/size`.

All other 15 labels were unambiguous and were accepted as given.

**Accuracy = 15 accepted / 20 distinct comments = 75%.** (5 corrected, a 25% error rate.) This is why the distinct comments were reviewed individually rather than trusting the AI output: the mistakes cluster exactly where a comment mentions two themes.

## Join verified themes back to reviews

```sql
SELECT t.verified_theme AS theme,
       count(*) AS reviews,
       round(avg(r.rating), 2) AS avg_rating
FROM read_csv_auto('../reviews.csv') r
JOIN read_csv_auto('review_theme_verified.csv') t
  ON r.comment = t.comment
GROUP BY t.verified_theme
ORDER BY reviews DESC;
```

| Theme | Reviews | Avg rating | Min | Max |
|---|---:|---:|---:|---:|
| taste | 824 | 4.47 | 2 | 5 |
| delivery/lateness | 273 | 3.46 | 1 | 5 |
| other | 208 | 4.15 | 3 | 5 |
| decoration | 188 | 4.32 | 2 | 5 |
| price/size | 39 | 3.00 | 3 | 3 |
| wrong item | 29 | 2.00 | 2 | 2 |

The counts sum to 1,561, and no review was left unmatched. `wrong item` and `price/size` have the lowest averages (2.00 and 3.00); `taste` is the largest and highest-rated theme (824 reviews, 4.47). `delivery/lateness` is the largest low-rating cluster at 273 reviews averaging 3.46.

# Part A Question 3 - JOINs

Net sales = item revenue minus each order's discount, allocated pro-rata by line revenue so the allocations sum to the order discount.

## 1. Net sales and units sold by product category

|     category      | net_sales | units_sold |
|-------------------|----------:|-----------:|
| Celebration Cakes | 149533.04 | 3511       |
| Cupcakes          | 76840.18  | 3080       |
| Cheesecakes       | 51927.21  | 1319       |
| Custom Cakes      | 45972.33  | 532        |
| Dietary           | 20620.37  | 485        |
| Add-ons           | 19305.17  | 2826       |

## 2. Share of completed orders that received a review

| completed_orders | reviewed_orders | unreviewed_orders | reviewed_pct |
|-----------------:|----------------:|------------------:|-------------:|
| 5558             | 1561            | 3997              | 28.09        |

## 3. Gross margin % by category, ranked highest to lowest

|     category      | net_sales |  cogs   | gross_margin_pct | margin_rank |
|-------------------|----------:|--------:|-----------------:|------------:|
| Add-ons           | 19305.17  | 5690.4  | 70.52            | 1           |
| Custom Cakes      | 45972.33  | 15226.0 | 66.88            | 2           |
| Cheesecakes       | 51927.21  | 19400.0 | 62.64            | 3           |
| Celebration Cakes | 149533.04 | 55913.0 | 62.61            | 4           |
| Dietary           | 20620.37  | 9093.5  | 55.9             | 5           |
| Cupcakes          | 76840.18  | 44979.3 | 41.46            | 6           |

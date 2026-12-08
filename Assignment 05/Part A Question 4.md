# Part A Question 4 - GROUP BY & HAVING

Completed orders only for zones and product lines; all orders for weekday volume.

## 1. Zones with more than 1,100 completed delivery orders

| zone  | completed_delivery_orders |
|-------|--------------------------:|
| East  | 1164                      |
| South | 1144                      |
| North | 1138                      |

## 2. Products sold in at least 500 completed order lines

| product_id |        product_name        | order_lines |
|-----------:|----------------------------|------------:|
| 201        | Cupcake Box (6)            | 1179        |
| 202        | Cupcake Box (12)           | 792         |
| 101        | Classic Chocolate Cake 8in | 739         |
| 503        | Balloon Bundle             | 724         |
| 501        | Birthday Candles Set       | 714         |
| 103        | Red Velvet Cake 8in        | 697         |
| 502        | Greeting Card              | 663         |
| 102        | Vanilla Bean Cake 8in      | 608         |

## 3. Orders per weekday

| weekday_num |  weekday  | orders |
|-------------|-----------|-------:|
| 5           | Friday    | 1073   |
| 6           | Saturday  | 1039   |
| 4           | Thursday  | 839    |
| 2           | Tuesday   | 800    |
| 0           | Sunday    | 797    |
| 3           | Wednesday | 770    |
| 1           | Monday    | 757    |

**Busiest days: Friday and Saturday**, followed by Thursday.

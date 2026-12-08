# CRUD Sandbox Results

Scratch copy `products_sandbox` loaded from `products`; the source is never modified.

## Before INSERT

| product_id |          product_name          |     category      | list_price | unit_cost |
|-----------:|--------------------------------|-------------------|-----------:|----------:|
| 101        | Classic Chocolate Cake 8in     | Celebration Cakes | 44.52      | 15.5      |
| 102        | Vanilla Bean Cake 8in          | Celebration Cakes | 42.4       | 14.0      |
| 103        | Red Velvet Cake 8in            | Celebration Cakes | 47.7       | 16.5      |
| 104        | Lemon Drizzle Cake 8in         | Celebration Cakes | 40.28      | 13.0      |
| 105        | Black Forest Cake 10in         | Celebration Cakes | 61.48      | 22.0      |
| 201        | Cupcake Box (6)                | Cupcakes          | 19.08      | 9.8       |
| 202        | Cupcake Box (12)               | Cupcakes          | 33.92      | 18.5      |
| 203        | Mini Cupcake Box (24)          | Cupcakes          | 38.16      | 21.0      |
| 301        | New York Cheesecake            | Cheesecakes       | 41.34      | 14.0      |
| 302        | Salted Caramel Cheesecake      | Cheesecakes       | 44.52      | 15.0      |
| 303        | Blueberry Cheesecake           | Cheesecakes       | 43.46      | 15.5      |
| 401        | Custom Photo Cake              | Custom Cakes      | 79.5       | 24.0      |
| 402        | Custom Tiered Cake (2 tier)    | Custom Cakes      | 169.6      | 52.0      |
| 403        | Custom Number Cake             | Custom Cakes      | 72.08      | 22.0      |
| 501        | Birthday Candles Set           | Add-ons           | 4.24       | 0.8       |
| 502        | Greeting Card                  | Add-ons           | 5.3        | 1.2       |
| 503        | Balloon Bundle                 | Add-ons           | 12.72      | 4.0       |
| 601        | Gluten-Free Chocolate Cake 6in | Dietary           | 46.64      | 19.0      |
| 602        | Vegan Carrot Cake 6in          | Dietary           | 45.58      | 18.5      |

## After INSERT

| product_id |          product_name          |     category      | list_price | unit_cost |
|-----------:|--------------------------------|-------------------|-----------:|----------:|
| 101        | Classic Chocolate Cake 8in     | Celebration Cakes | 44.52      | 15.5      |
| 102        | Vanilla Bean Cake 8in          | Celebration Cakes | 42.4       | 14.0      |
| 103        | Red Velvet Cake 8in            | Celebration Cakes | 47.7       | 16.5      |
| 104        | Lemon Drizzle Cake 8in         | Celebration Cakes | 40.28      | 13.0      |
| 105        | Black Forest Cake 10in         | Celebration Cakes | 61.48      | 22.0      |
| 201        | Cupcake Box (6)                | Cupcakes          | 19.08      | 9.8       |
| 202        | Cupcake Box (12)               | Cupcakes          | 33.92      | 18.5      |
| 203        | Mini Cupcake Box (24)          | Cupcakes          | 38.16      | 21.0      |
| 301        | New York Cheesecake            | Cheesecakes       | 41.34      | 14.0      |
| 302        | Salted Caramel Cheesecake      | Cheesecakes       | 44.52      | 15.0      |
| 303        | Blueberry Cheesecake           | Cheesecakes       | 43.46      | 15.5      |
| 401        | Custom Photo Cake              | Custom Cakes      | 79.5       | 24.0      |
| 402        | Custom Tiered Cake (2 tier)    | Custom Cakes      | 169.6      | 52.0      |
| 403        | Custom Number Cake             | Custom Cakes      | 72.08      | 22.0      |
| 501        | Birthday Candles Set           | Add-ons           | 4.24       | 0.8       |
| 502        | Greeting Card                  | Add-ons           | 5.3        | 1.2       |
| 503        | Balloon Bundle                 | Add-ons           | 12.72      | 4.0       |
| 601        | Gluten-Free Chocolate Cake 6in | Dietary           | 46.64      | 19.0      |
| 602        | Vegan Carrot Cake 6in          | Dietary           | 45.58      | 18.5      |
| 999        | Warm-Up Test Cake              | Test              | 20.0       | 8.0       |

## Before UPDATE

| product_id |          product_name          |     category      | list_price | unit_cost |
|-----------:|--------------------------------|-------------------|-----------:|----------:|
| 101        | Classic Chocolate Cake 8in     | Celebration Cakes | 44.52      | 15.5      |
| 102        | Vanilla Bean Cake 8in          | Celebration Cakes | 42.4       | 14.0      |
| 103        | Red Velvet Cake 8in            | Celebration Cakes | 47.7       | 16.5      |
| 104        | Lemon Drizzle Cake 8in         | Celebration Cakes | 40.28      | 13.0      |
| 105        | Black Forest Cake 10in         | Celebration Cakes | 61.48      | 22.0      |
| 201        | Cupcake Box (6)                | Cupcakes          | 19.08      | 9.8       |
| 202        | Cupcake Box (12)               | Cupcakes          | 33.92      | 18.5      |
| 203        | Mini Cupcake Box (24)          | Cupcakes          | 38.16      | 21.0      |
| 301        | New York Cheesecake            | Cheesecakes       | 41.34      | 14.0      |
| 302        | Salted Caramel Cheesecake      | Cheesecakes       | 44.52      | 15.0      |
| 303        | Blueberry Cheesecake           | Cheesecakes       | 43.46      | 15.5      |
| 401        | Custom Photo Cake              | Custom Cakes      | 79.5       | 24.0      |
| 402        | Custom Tiered Cake (2 tier)    | Custom Cakes      | 169.6      | 52.0      |
| 403        | Custom Number Cake             | Custom Cakes      | 72.08      | 22.0      |
| 501        | Birthday Candles Set           | Add-ons           | 4.24       | 0.8       |
| 502        | Greeting Card                  | Add-ons           | 5.3        | 1.2       |
| 503        | Balloon Bundle                 | Add-ons           | 12.72      | 4.0       |
| 601        | Gluten-Free Chocolate Cake 6in | Dietary           | 46.64      | 19.0      |
| 602        | Vegan Carrot Cake 6in          | Dietary           | 45.58      | 18.5      |
| 999        | Warm-Up Test Cake              | Test              | 20.0       | 8.0       |

## After UPDATE

| product_id |          product_name          |     category      | list_price | unit_cost |
|-----------:|--------------------------------|-------------------|-----------:|----------:|
| 101        | Classic Chocolate Cake 8in     | Celebration Cakes | 44.52      | 15.5      |
| 102        | Vanilla Bean Cake 8in          | Celebration Cakes | 42.4       | 14.0      |
| 103        | Red Velvet Cake 8in            | Celebration Cakes | 47.7       | 16.5      |
| 104        | Lemon Drizzle Cake 8in         | Celebration Cakes | 40.28      | 13.0      |
| 105        | Black Forest Cake 10in         | Celebration Cakes | 61.48      | 22.0      |
| 201        | Cupcake Box (6)                | Cupcakes          | 19.08      | 9.8       |
| 202        | Cupcake Box (12)               | Cupcakes          | 33.92      | 18.5      |
| 203        | Mini Cupcake Box (24)          | Cupcakes          | 38.16      | 21.0      |
| 301        | New York Cheesecake            | Cheesecakes       | 41.34      | 14.0      |
| 302        | Salted Caramel Cheesecake      | Cheesecakes       | 44.52      | 15.0      |
| 303        | Blueberry Cheesecake           | Cheesecakes       | 43.46      | 15.5      |
| 401        | Custom Photo Cake              | Custom Cakes      | 79.5       | 24.0      |
| 402        | Custom Tiered Cake (2 tier)    | Custom Cakes      | 169.6      | 52.0      |
| 403        | Custom Number Cake             | Custom Cakes      | 72.08      | 22.0      |
| 501        | Birthday Candles Set           | Add-ons           | 4.24       | 0.8       |
| 502        | Greeting Card                  | Add-ons           | 5.3        | 1.2       |
| 503        | Balloon Bundle                 | Add-ons           | 12.72      | 4.0       |
| 601        | Gluten-Free Chocolate Cake 6in | Dietary           | 46.64      | 19.0      |
| 602        | Vegan Carrot Cake 6in          | Dietary           | 45.58      | 18.5      |
| 999        | Warm-Up Test Cake              | Test              | 22.5       | 8.0       |

## Before DELETE

| product_id |          product_name          |     category      | list_price | unit_cost |
|-----------:|--------------------------------|-------------------|-----------:|----------:|
| 101        | Classic Chocolate Cake 8in     | Celebration Cakes | 44.52      | 15.5      |
| 102        | Vanilla Bean Cake 8in          | Celebration Cakes | 42.4       | 14.0      |
| 103        | Red Velvet Cake 8in            | Celebration Cakes | 47.7       | 16.5      |
| 104        | Lemon Drizzle Cake 8in         | Celebration Cakes | 40.28      | 13.0      |
| 105        | Black Forest Cake 10in         | Celebration Cakes | 61.48      | 22.0      |
| 201        | Cupcake Box (6)                | Cupcakes          | 19.08      | 9.8       |
| 202        | Cupcake Box (12)               | Cupcakes          | 33.92      | 18.5      |
| 203        | Mini Cupcake Box (24)          | Cupcakes          | 38.16      | 21.0      |
| 301        | New York Cheesecake            | Cheesecakes       | 41.34      | 14.0      |
| 302        | Salted Caramel Cheesecake      | Cheesecakes       | 44.52      | 15.0      |
| 303        | Blueberry Cheesecake           | Cheesecakes       | 43.46      | 15.5      |
| 401        | Custom Photo Cake              | Custom Cakes      | 79.5       | 24.0      |
| 402        | Custom Tiered Cake (2 tier)    | Custom Cakes      | 169.6      | 52.0      |
| 403        | Custom Number Cake             | Custom Cakes      | 72.08      | 22.0      |
| 501        | Birthday Candles Set           | Add-ons           | 4.24       | 0.8       |
| 502        | Greeting Card                  | Add-ons           | 5.3        | 1.2       |
| 503        | Balloon Bundle                 | Add-ons           | 12.72      | 4.0       |
| 601        | Gluten-Free Chocolate Cake 6in | Dietary           | 46.64      | 19.0      |
| 602        | Vegan Carrot Cake 6in          | Dietary           | 45.58      | 18.5      |
| 999        | Warm-Up Test Cake              | Test              | 22.5       | 8.0       |

## After DELETE

| product_id |          product_name          |     category      | list_price | unit_cost |
|-----------:|--------------------------------|-------------------|-----------:|----------:|
| 101        | Classic Chocolate Cake 8in     | Celebration Cakes | 44.52      | 15.5      |
| 102        | Vanilla Bean Cake 8in          | Celebration Cakes | 42.4       | 14.0      |
| 103        | Red Velvet Cake 8in            | Celebration Cakes | 47.7       | 16.5      |
| 104        | Lemon Drizzle Cake 8in         | Celebration Cakes | 40.28      | 13.0      |
| 105        | Black Forest Cake 10in         | Celebration Cakes | 61.48      | 22.0      |
| 201        | Cupcake Box (6)                | Cupcakes          | 19.08      | 9.8       |
| 202        | Cupcake Box (12)               | Cupcakes          | 33.92      | 18.5      |
| 203        | Mini Cupcake Box (24)          | Cupcakes          | 38.16      | 21.0      |
| 301        | New York Cheesecake            | Cheesecakes       | 41.34      | 14.0      |
| 302        | Salted Caramel Cheesecake      | Cheesecakes       | 44.52      | 15.0      |
| 303        | Blueberry Cheesecake           | Cheesecakes       | 43.46      | 15.5      |
| 401        | Custom Photo Cake              | Custom Cakes      | 79.5       | 24.0      |
| 402        | Custom Tiered Cake (2 tier)    | Custom Cakes      | 169.6      | 52.0      |
| 403        | Custom Number Cake             | Custom Cakes      | 72.08      | 22.0      |
| 501        | Birthday Candles Set           | Add-ons           | 4.24       | 0.8       |
| 502        | Greeting Card                  | Add-ons           | 5.3        | 1.2       |
| 503        | Balloon Bundle                 | Add-ons           | 12.72      | 4.0       |
| 601        | Gluten-Free Chocolate Cake 6in | Dietary           | 46.64      | 19.0      |
| 602        | Vegan Carrot Cake 6in          | Dietary           | 45.58      | 18.5      |

## Source unchanged

| source_rows | source_max_id |
|------------:|--------------:|
| 19          | 602           |

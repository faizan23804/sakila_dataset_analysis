# Sakila DVD Rental: SQL Analysis

Business questions answered with PostgreSQL on the Sakila sample database, a fictional DVD rental company with films, inventory, customers, rentals and payments.

## Files

| File | Focus | What it covers |
|---|---|---|
| [`set_1_fundamentals.sql`](set_1_fundamentals.sql) | Fundamentals | Filtering, array search, joins, `DISTINCT`, date casting, `HAVING` |
| [`set_2_business_analysis.sql`](set_2_business_analysis.sql) | Business analysis | Multi-table joins, `CASE` segmentation, subqueries, CTEs, anti-joins, conditional counts |
| [`set_3_revenue_insights.sql`](set_3_revenue_insights.sql) | Revenue insights | Window functions (`SUM OVER`, `RANK`, `LAG`), month-over-month growth |

## Key findings

| Area | Finding |
|---|---|
| Revenue | 67,416.51 in total, split almost evenly between the two stores |
| Category | Sports leads on both revenue (5,314.21) and rentals (1,179) |
| Peak | July 2005 is the top month (28,373.89); 31 July 2005 is the busiest day (679 rentals) |
| Customers | Average revenue per customer is 112.55; average payment is 4.20 |
| Returns | About 46% of returned rentals came back late; 183 rentals are still not returned |
| Catalog | 45 films have fewer than 5 lifetime rentals, 42 of them have none |

## Assumptions

- **Store revenue** is credited to the store that owns the rented copy (`inventory.store_id`), as in Sakila's `sales_by_store` view. Crediting the staff member or the customer's home store gives different figures.
- **Active customers** are identified by the `active` column. In this data, `activebool` is `true` for every customer.
- **Overdue** means the return date is later than the rental date plus the film's `rental_duration`, compared by calendar day.
- **Monthly growth** is left blank when the previous calendar month has no data. May and June 2005 cover only part of each month, so their growth figures are not like-for-like.

## How to run

1. Install PostgreSQL.
2. Get the PostgreSQL version of Sakila from [jOOQ/sakila](https://github.com/jOOQ/sakila/tree/main/postgres-sakila-db).
3. Load it and run a set:

```bash
createdb sakila
psql -d sakila -f postgres-sakila-schema.sql
psql -d sakila -f postgres-sakila-insert-data.sql
psql -d sakila -f set_1_fundamentals.sql
```

The findings above come from this build. Other Sakila ports can have different payment dates and totals.

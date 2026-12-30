# sql-notes

SQL practice and notes. Examples use a small made-up online shop schema (customers, products, orders). Queries are written in PostgreSQL syntax; most also work in other databases.

## Contents

| File | What's inside |
|---|---|
| [schema.sql](schema.sql) | Tables, keys, indexes and a little sample data |
| [queries.sql](queries.sql) | Joins, aggregates, CTEs, window functions, and an EXPLAIN example |

## Quick reference

**Order of evaluation** (not the order you write it): `FROM` / `JOIN` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `ORDER BY` → `LIMIT`. That is why a column alias from `SELECT` cannot be used in `WHERE`.

**Joins**

| Join | Returns |
|---|---|
| `INNER JOIN` | Only rows that match on both sides |
| `LEFT JOIN` | All rows from the left, matched rows from the right (NULL if none) |
| `FULL OUTER JOIN` | All rows from both, matched where possible |
| `CROSS JOIN` | Every combination |

**NULL**: `= NULL` is never true. Use `IS NULL` / `IS NOT NULL`. `COUNT(col)` skips NULLs, `COUNT(*)` does not.

**WHERE vs HAVING**: `WHERE` filters rows before grouping, `HAVING` filters groups after.

## Performance habits

1. Index the columns you filter and join on. Check with `EXPLAIN (ANALYZE, BUFFERS)`.
2. A composite index follows the "leftmost prefix" rule: an index on `(a, b)` helps `WHERE a = ?` and `WHERE a = ? AND b = ?`, not `WHERE b = ?` alone.
3. Wrapping an indexed column in a function (`WHERE date(created_at) = ...`) prevents index use. Compare against a range instead.
4. Select only the columns you need. `SELECT *` reads more data and breaks when tables change.
5. Paginate with a keyset (`WHERE id > :last_id ORDER BY id LIMIT 50`) instead of a large `OFFSET`.
6. Keep statistics fresh (`ANALYZE`). Stale statistics lead to bad plans.

## Transactions

~~~sql
BEGIN;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;
COMMIT;   -- or ROLLBACK;
~~~

All statements succeed together or none do. Keep transactions short: long ones hold locks and prevent cleanup of old row versions.

## Safe habits for data changes

- Run the `SELECT` with the same `WHERE` first and check the row count.
- Wrap changes in a transaction and look at the result before `COMMIT`.
- Never run `UPDATE` or `DELETE` without a `WHERE` on a shared database.

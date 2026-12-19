-- name: list_products
-- List all products
-- returns: many ListProductsRow
-- not null: price
SELECT
  id,
  name,
  -- The price is DECIMAL(10, 2): read it as a float
  price::float8 AS price,
  stock,
  created_at
FROM products
ORDER BY id;


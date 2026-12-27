-- name: get_product
-- Get a single product by ID
-- returns: one GetProductRow
-- not null: price
-- params: id
SELECT
  id,
  name,
  -- The price is DECIMAL(10, 2): read it as a float
  price::float8 AS price,
  stock,
  created_at
FROM products
WHERE id = $1
LIMIT 1;


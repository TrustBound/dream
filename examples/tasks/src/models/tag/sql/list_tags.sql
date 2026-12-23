-- name: list_tags
-- List all tags
-- returns: many ListTagsRow
SELECT
  id,
  name,
  color
FROM tags
ORDER BY name ASC;


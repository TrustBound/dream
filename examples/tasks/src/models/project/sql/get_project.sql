-- name: get_project
-- Get a single project by ID
-- returns: one GetProjectRow
-- params: id
SELECT
  id,
  name,
  description,
  color,
  created_at
FROM projects
WHERE id = $1;


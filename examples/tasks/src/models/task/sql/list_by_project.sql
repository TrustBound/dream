-- name: list_by_project
-- List all tasks for a specific project
-- returns: many ListByProjectRow
-- params: project_id
SELECT
  id,
  title,
  description,
  completed,
  priority,
  due_date,
  position,
  project_id,
  created_at,
  updated_at
FROM tasks
WHERE project_id = $1
ORDER BY position ASC, created_at DESC;


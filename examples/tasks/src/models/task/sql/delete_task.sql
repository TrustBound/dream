-- name: delete_task
-- Delete a task by ID
-- returns: none
-- params: id
DELETE FROM tasks
WHERE id = $1;


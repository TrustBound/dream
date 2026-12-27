-- name: delete_project
-- Delete a project by ID
-- returns: none
-- params: id
DELETE FROM projects
WHERE id = $1;


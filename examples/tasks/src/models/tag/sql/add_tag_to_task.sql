-- name: add_tag_to_task
-- Add a tag to a task
-- returns: none
-- params: task_id, tag_id
INSERT INTO task_tags (task_id, tag_id)
VALUES ($1, $2)
ON CONFLICT (task_id, tag_id) DO NOTHING;


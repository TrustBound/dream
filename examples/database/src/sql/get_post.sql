-- Get a single post by ID
-- returns: one Post
-- params: id
SELECT id, user_id, title, content, created_at FROM posts WHERE id = $1

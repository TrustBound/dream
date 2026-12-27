-- Create a new post for a user
-- returns: one Post
-- params: user_id, title, content?
INSERT INTO posts (user_id, title, content) VALUES ($1, $2, $3) RETURNING id, user_id, title, content, created_at

-- Get a single user by ID
-- returns: one User
-- params: id
SELECT id, name, email, created_at FROM users WHERE id = $1

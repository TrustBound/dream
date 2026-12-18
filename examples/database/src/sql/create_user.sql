-- Create a new user
-- returns: one User
-- params: name, email
INSERT INTO users (name, email) VALUES ($1, $2) RETURNING id, name, email, created_at

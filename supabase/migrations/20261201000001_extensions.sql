-- Enable pg_trgm for trigram-based fuzzy search on ingredient names and aliases.
CREATE EXTENSION IF NOT EXISTS pg_trgm;

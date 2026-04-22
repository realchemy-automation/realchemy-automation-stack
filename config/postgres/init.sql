-- ============================================================================
-- Postgres init — runs once on first container boot.
-- One Postgres instance, four databases, pgvector where needed.
-- ============================================================================

-- N8N's workflow/credential/execution store
CREATE DATABASE n8n;

-- Project 2: leads & follow-up tracking
CREATE DATABASE leads;

-- Project 3: local mirror of MLS mapping data from Snowflake
CREATE DATABASE mls_mapping;

-- Project 4: canonical lookups (State, City, County, Features, etc.)
CREATE DATABASE lookups;

-- Enable pgvector in DBs that will store embeddings
\c leads
CREATE EXTENSION IF NOT EXISTS vector;

\c mls_mapping
CREATE EXTENSION IF NOT EXISTS vector;

\c lookups
CREATE EXTENSION IF NOT EXISTS vector;

CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE users (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email            TEXT NOT NULL UNIQUE,
  username         TEXT UNIQUE,
  password_hash    TEXT,  -- if login is handled by Clerk, replace with: clerk_user_id TEXT UNIQUE
  storage_limit_mb INTEGER NOT NULL DEFAULT 100,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE items (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id           UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  kind              TEXT NOT NULL CHECK (kind IN ('text', 'image', 'pdf')),
  status            TEXT NOT NULL DEFAULT 'pending'
                    CHECK (status IN ('pending', 'processing', 'ready', 'failed')),
  error             TEXT,  -- reason if status = 'failed'
  s3_key            TEXT,  -- null for plain text notes
  original_filename TEXT,
  mime_type         TEXT,
  size_bytes        BIGINT NOT NULL DEFAULT 0,
  extracted_text    TEXT,  -- filled in once processing finishes
  summary           TEXT,
  subject           TEXT,
  category          TEXT,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE item_dates (
  id      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  item_id UUID NOT NULL REFERENCES items(id) ON DELETE CASCADE,
  label   TEXT NOT NULL,  -- e.g. 'service', 'expiry', 'due'
  date    DATE NOT NULL
);

CREATE TABLE embeddings (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  item_id    UUID NOT NULL REFERENCES items(id) ON DELETE CASCADE,
  user_id    UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  content    TEXT NOT NULL,  -- the text chunk sent to the LLM as context
  embedding  vector(1536) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE messages (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role            TEXT NOT NULL CHECK (role IN ('user', 'assistant')),
  content         TEXT NOT NULL,
  item_id         UUID REFERENCES items(id) ON DELETE SET NULL,  -- item saved from this message
  source_item_ids UUID[],  -- items used to answer (for assistant messages)
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE usage_events (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  operation     TEXT NOT NULL,  -- e.g. 'intent', 'extract', 'embed', 'answer'
  model         TEXT,           -- which model was called
  input_tokens  INTEGER NOT NULL DEFAULT 0,
  output_tokens INTEGER NOT NULL DEFAULT 0,
  cost_usd      NUMERIC(10, 6) NOT NULL DEFAULT 0,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);
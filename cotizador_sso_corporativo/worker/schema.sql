PRAGMA foreign_keys = ON;

-- ==========
-- Tarifas
-- ==========
CREATE TABLE IF NOT EXISTS tariffs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  service_code TEXT NOT NULL,
  service_name TEXT,
  exam_type TEXT NOT NULL,
  sex TEXT NOT NULL DEFAULT 'A', -- A|M|F
  min_age INTEGER NOT NULL DEFAULT 0,
  max_age INTEGER NOT NULL DEFAULT 200,
  currency TEXT NOT NULL DEFAULT 'USD',
  price_cents INTEGER NOT NULL,
  effective_from TEXT NOT NULL, -- YYYY-MM-DD
  effective_to TEXT,           -- YYYY-MM-DD or NULL
  version TEXT NOT NULL,
  active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL,
  created_by TEXT
);
CREATE INDEX IF NOT EXISTS idx_tariffs_code_exam ON tariffs(service_code, exam_type, active);
CREATE INDEX IF NOT EXISTS idx_tariffs_effective ON tariffs(effective_from, effective_to);

-- ==========
-- Descuentos
-- ==========
CREATE TABLE IF NOT EXISTS discounts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  priority INTEGER NOT NULL DEFAULT 100,
  type TEXT NOT NULL DEFAULT 'percent', -- percent | fixed
  value_bps INTEGER NOT NULL DEFAULT 0, -- percent in basis points (10% => 1000)
  value_cents INTEGER NOT NULL DEFAULT 0, -- fixed amount in cents
  currency TEXT NOT NULL DEFAULT 'USD',
  stackable INTEGER NOT NULL DEFAULT 0, -- 0/1
  conditions_json TEXT NOT NULL DEFAULT '{}',
  active INTEGER NOT NULL DEFAULT 1,
  effective_from TEXT NOT NULL,
  effective_to TEXT,
  created_at TEXT NOT NULL,
  created_by TEXT
);
CREATE INDEX IF NOT EXISTS idx_discounts_active ON discounts(active, effective_from, effective_to);

-- ==========
-- Matriz de trabajo (reglas)
-- ==========
CREATE TABLE IF NOT EXISTS matrix_rules (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  exam_type TEXT NOT NULL,
  sex TEXT NOT NULL DEFAULT 'A', -- A|M|F
  min_age INTEGER NOT NULL DEFAULT 0,
  max_age INTEGER NOT NULL DEFAULT 200,
  services_json TEXT NOT NULL, -- JSON array of service_code
  notes TEXT,
  active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL,
  created_by TEXT
);
CREATE INDEX IF NOT EXISTS idx_matrix_exam ON matrix_rules(exam_type, active);

-- ==========
-- Cotizaciones
-- ==========
CREATE TABLE IF NOT EXISTS quotes (
  id TEXT PRIMARY KEY,
  created_at TEXT NOT NULL,
  created_by TEXT NOT NULL,
  client_name TEXT NOT NULL,
  client_ruc TEXT NOT NULL,
  contact_name TEXT,
  contact_email TEXT,
  valid_on TEXT NOT NULL,
  mode TEXT NOT NULL,
  currency TEXT NOT NULL DEFAULT 'USD',
  subtotal_cents INTEGER NOT NULL DEFAULT 0,
  discount_cents INTEGER NOT NULL DEFAULT 0,
  total_cents INTEGER NOT NULL DEFAULT 0,
  payload_json TEXT NOT NULL,
  result_json TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_quotes_created ON quotes(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_quotes_client ON quotes(client_ruc, created_at DESC);

-- ==========
-- Convenios + firma simple (registro/auditoría)
-- ==========
CREATE TABLE IF NOT EXISTS agreements (
  id TEXT PRIMARY KEY,
  client_name TEXT NOT NULL,
  client_ruc TEXT NOT NULL,
  title TEXT NOT NULL,
  body_text TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'draft', -- draft|active|closed
  effective_from TEXT NOT NULL,
  effective_to TEXT,
  created_at TEXT NOT NULL,
  created_by TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_agreements_client ON agreements(client_ruc, created_at DESC);

CREATE TABLE IF NOT EXISTS agreement_signatures (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  agreement_id TEXT NOT NULL,
  signer_name TEXT NOT NULL,
  signer_email TEXT NOT NULL,
  signer_oid TEXT NOT NULL,
  signed_at TEXT NOT NULL,
  signature_text TEXT NOT NULL,
  signature_hash TEXT NOT NULL,
  ip TEXT,
  user_agent TEXT,
  FOREIGN KEY (agreement_id) REFERENCES agreements(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_agreement_signatures_agreement ON agreement_signatures(agreement_id, signed_at DESC);

-- ==========
-- Auditoría
-- ==========
CREATE TABLE IF NOT EXISTS audit_log (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  ts TEXT NOT NULL,
  actor TEXT NOT NULL,
  action TEXT NOT NULL,
  entity TEXT NOT NULL,
  entity_id TEXT,
  before_json TEXT,
  after_json TEXT,
  rid TEXT
);
CREATE INDEX IF NOT EXISTS idx_audit_ts ON audit_log(ts DESC);

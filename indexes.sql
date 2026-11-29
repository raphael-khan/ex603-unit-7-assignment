-- ============================================================
-- EX603 | Unit 7 | Retained Indexes
-- ============================================================

-- Required starting index.
CREATE INDEX IF NOT EXISTS idx_plays_played_at
ON plays (played_at);

-- Report A:
-- Supports listener-specific reporting within a date range.
-- Measured execution time reduction: 82.07%.
CREATE INDEX IF NOT EXISTS idx_plays_user_id_played_at
ON plays (user_id, played_at);

ANALYZE plays;

-- Report B
-- No additional index is required for Report B's proposed fix

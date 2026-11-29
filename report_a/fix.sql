-- ============================================================
-- EX603 | Unit 7 | Report A
-- Your Top Songs This Year
-- Optimization: Composite B-tree index
-- ============================================================

-- Business question:
-- What are a listener's 20 most-played songs during 2025?

-- Create a composite index supporting the equality predicate
-- on user_id and the range predicate on played_at.

CREATE INDEX IF NOT EXISTS idx_plays_user_id_played_at
ON plays (user_id, played_at);

-- Refresh planner statistics.
ANALYZE plays;

-- Measure the optimized query.
EXPLAIN (ANALYZE, BUFFERS)
SELECT s.song_id, s.title, COUNT(*) AS play_count
FROM plays p
JOIN songs s ON s.song_id = p.track_id
WHERE p.user_id = 1
  AND p.played_at >= '2025-01-01'
  AND p.played_at <  '2026-01-01'
GROUP BY s.song_id, s.title
ORDER BY play_count DESC, s.song_id ASC
LIMIT 20;

-- IDENTIFIED OPTIMIZATION OPPORTUNITY:
-- The composite index created in Report A contains
-- user_id and played_at, but does not contain track_id.
--
-- PostgreSQL must access the heap to retrieve track_id
-- when using the original composite index.

-- OPTIMIZATION:
-- Extend the existing composite index with INCLUDE
-- to cover all three required columns from plays.

CREATE INDEX IF NOT EXISTS idx_plays_user_id_played_at_covering
ON plays (user_id, played_at)
INCLUDE (track_id);

-- Remove the overlapping index created in Report A.
-- The covering index retains the same search keys.

DROP INDEX IF EXISTS idx_plays_user_id_played_at;

ANALYZE plays;

EXPLAIN (ANALYZE, BUFFERS)
SELECT p.played_at, s.title
FROM plays p
JOIN songs s ON s.song_id = p.track_id
WHERE p.user_id = 1
ORDER BY p.played_at DESC
LIMIT 50;

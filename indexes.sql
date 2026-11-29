-- INDEX 1: Global timestamp-range filtering
--
-- Supports Report B and other date-range queries that
-- are not restricted to a specific listener.
--
-- The SARGable rewrite in Report B enables this index
-- without requiring additional index creation.

CREATE INDEX IF NOT EXISTS idx_plays_played_at
ON plays (played_at);


-- INDEX 2: Composite covering index
--
-- Supports Reports A and C.
--
-- user_id:   Equality filtering
-- played_at: Date-range filtering and chronological ordering
-- track_id:  Included column for index-only retrieval
--
-- Report A:
-- Execution time: 106.659 ms -> 6.415 ms
-- Execution time reduction: 93.99%
-- Buffer access reduction: 99.75%
-- Heap Fetches: 0
--
-- Report C:
-- Execution time: 1.447 ms -> 0.065 ms
-- Execution time reduction: 95.51%
-- Heap Fetches: 0

CREATE INDEX IF NOT EXISTS idx_plays_user_id_played_at_covering
ON plays (user_id, played_at)
INCLUDE (track_id);


-- Remove the superseded composite index.
-- Retaining both would introduce overlapping storage
-- and unnecessary index maintenance overhead.

DROP INDEX IF EXISTS idx_plays_user_id_played_at;


-- Refresh planner statistics.

ANALYZE plays;

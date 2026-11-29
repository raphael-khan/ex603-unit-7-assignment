# EX603 — Unit 7: Query Performance and Index Optimization

**Author:** Raphael Khan  
**Submission:** Individual  

## Overview

This assignment evaluates PostgreSQL query performance on a large-scale music streaming dataset using execution plan analysis, query rewriting, and index optimization.

## Repository Structure

```
.
├── report_a/
│   ├── before_plan.txt
│   ├── fix.sql
│   ├── after_plan.txt
│   └── covering_plan.txt
├── report_b/
│   ├── before_plan.txt
│   ├── fix.sql
│   └── after_plan.txt
├── report_c_bonus/
│   ├── before_plan.txt
│   ├── fix.sql
│   └── after_plan.txt
├── indexes.sql
├── schema_recommendation.md
└── README.md
```

## Performance Summary

| Report | Before (ms) | After (ms) | Time Reduction | Buffer Reduction |
|---|---:|---:|---:|---:|
| Report A — Composite Index | 106.659 | 19.122 | 82.07% | 54.20% |
| Report B — SARGable Predicate | 198.520 | 217.449 | -9.54% | 3.17% |
| Report C — Covering Index | 1.447 | 0.065 | 95.51% | 52.69% |
| Report A — Covering Index Retest | 106.659 | 6.415 | 93.99% | 99.75% |

A negative time reduction indicates an increase in execution time.

## Report A — Your Top Songs This Year

The original query used a parallel sequential scan to retrieve a listener's plays during 2025. I created a composite B-tree index on `(user_id, played_at)`, placing the equality predicate before the range predicate.

The optimized execution plan switched to a Bitmap Index Scan followed by a Bitmap Heap Scan, reducing execution time from 106.659 ms to 19.122 ms and shared buffer accesses from 21,987 to 10,070.

After completing Report C, I retested Report A using the covering index. Execution time decreased further to 6.415 ms, with only 54 shared buffer accesses and zero heap fetches. These results support consolidating the original composite index into a covering index.

**Files:** [Report A](report_a/)

## Report B — Top Listeners This Month

The original query applied the `DATE()` function to the indexed `played_at` column, making the predicate non-SARGable.

I replaced the original predicate with a half-open timestamp range, allowing PostgreSQL to use the existing `idx_plays_played_at` index without creating an additional index.

Although cardinality estimation error decreased from 87.80% to 1.80%, the measured execution time increased from 198.520 ms to 217.449 ms. The original query benefited from parallel execution, while the rewritten query accessed qualifying records distributed across 21,906 heap blocks and experienced more shared buffer reads.

This report demonstrates that enabling index usage does not necessarily guarantee faster execution.

**Files:** [Report B](report_b/)

## Bonus Report C — Your Recent Listening

The original query used the composite index created in Report A but still required heap access to retrieve `track_id`.

I replaced the original composite index with a covering index on `(user_id, played_at) INCLUDE (track_id)`. PostgreSQL switched to an Index Only Scan Backward with zero heap fetches.

Execution time decreased from 1.447 ms to 0.065 ms, achieving a measured 22.26x speedup. Shared buffer accesses associated with the `plays` scan decreased from 53 to 4.

**Files:** [Bonus Report C](report_c_bonus/)

## Final Index Configuration

The final configuration retains two secondary indexes for the reporting workloads.

| Index | Definition | Supported Reports |
|---|---|---|
| `idx_plays_played_at` | `(played_at)` | B |
| `idx_plays_user_id_played_at_covering` | `(user_id, played_at) INCLUDE (track_id)` | A, C |

The original composite index was replaced by the covering index to avoid maintaining two overlapping indexes. The additional Report A experiment confirmed that the covering index efficiently supports both listener-specific reporting workloads.

**File:** [indexes.sql](indexes.sql)

## Schema Decision — Adding Region

I recommend a normalized approach using a separate `regions` table and a `region_id` foreign key in the `listeners` table.

This design avoids storing redundant region information in the write-heavy `plays` table while supporting region display names and hierarchical sub-regions. Although normalization introduces additional joins, targeted indexing can help reduce their cost without unnecessarily increasing storage and write-maintenance overhead.

**File:** [schema_recommendation.md](schema_recommendation.md)

## Key Takeaways

- Composite indexes are effective when queries combine equality and range predicates.
- SARGable predicates enable index usage and can improve cardinality estimation, but do not guarantee faster execution.
- Covering indexes can eliminate heap access when visibility conditions permit.
- Overlapping indexes should be consolidated when measurements demonstrate that a single index supports multiple workloads.
- Index decisions should balance read performance against storage and write-maintenance costs.

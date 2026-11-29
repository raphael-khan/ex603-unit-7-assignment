# Schema Recommendation — Adding Region

**Selected approach: Normalization**

I recommend creating a separate `regions` table containing a region code, display name, and parent region, and adding a `region_id` foreign key to the `listeners` table. Since the `plays` table receives a new row for every song played, storing region information separately avoids repeatedly writing the same region data across millions of records. Although the regional report would require additional joins between `plays`, `listeners`, and `regions`, appropriate indexes on the join and filtering columns could help reduce this cost. This approach also avoids increasing the size of the existing indexes on `plays` by adding region information to every indexed record. 

In Report A, I learned that a well-designed composite covering index could reduce execution time from 106.659 ms to 6.415 ms without denormalizing the underlying data. I would therefore prioritize normalization and targeted indexing, assuming the report uses each listener's current region, and reconsider denormalization only if performance measurements demonstrate that the additional joins create a significant bottleneck.

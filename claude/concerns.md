# Concerns

Open concerns about how Claude is set up to work: things felt to be missing or wrong that are not yet a rule, a skill change or a plan. Each entry says what the concern is and what has been tried, so that it can be picked up as a piece of work later. When one is resolved, remove it and point to where the resolution lives.

## Does `consolidate-docs` cover a whole transcript? (2026-11-30)

**Concern:** `consolidate-docs` now reads the session transcripts directly, with no intermediate `.task/` step, and `prepare-pr` deletes them afterwards. The earlier extraction agent skipped what had already been recorded by hand and did not read raw tool records, so it is not known whether one pass over a whole transcript finds what matters. A miss is final once the transcript is deleted. **Open:** a spot check on a real branch's transcripts, comparing what the agent promotes against what a manual read finds, and whether very long transcripts need splitting. When that is done, remove this entry.

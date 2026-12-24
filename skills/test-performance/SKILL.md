---
name: test-performance
description: Make a test suite faster by measuring first and keeping the same protection. Use when tests or CI are slow, or before changing test parallelism, caching or selection.
tags: [testing, performance]
---

# Test performance

Never trade confidence for speed. What a test must protect is set by skill:testing-strategy.

1. **Measure.** Record total wall time, test count and the slowest tests from the runner's reports. Separate build, startup and test time. Report the cold run apart from at least 2 warm runs. If a wrapper hides per-test times, use the runner's JSON or XML reporter.
2. **Fix the largest cost first:**
   - Repeated startup: share application contexts and containers; fewer configuration variants.
   - Waits: condition-based waits, controlled clocks. No fixed sleeps.
   - Wrong layer: move a check down only if the lower layer can fail for the same reason. A move removes a test, so it needs user approval (skill:testing-strategy).
   - Parallelism and shards: only after tests share no mutable state.
3. **Affected-test selection** is for fast feedback only. The full suite runs before merge; selection misses config, data and reflection changes.
4. **Caches** can skip tests. Check the log that tests ran.
5. **Verify.** Run again: same test count and results, plus repeated runs to catch new flakiness. Report before and after numbers with the commands.

Do not skip tests, add blind retries or remove assertions to gain time.

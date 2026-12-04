---
name: vs-fix
description: vstack repair phase. Fix open findings at the root cause, each with a regression test. Use for "vs-fix", "fix these bugs", "investigate this failure", or after vs-hunt in a vstack iteration.
---

# vs-fix — root cause, regression test, nothing else

Follow vstack PRINCIPLES (`../vstack/PRINCIPLES.md`). Input: open P0/P1 entries in `findings.md` (P2 only if the fix is trivial and safe).

## For each finding, highest severity first
1. **Reproduce.** Write a test that fails because of the bug. If you cannot reproduce it, mark it `cannot-reproduce` with what you tried, and move on.
2. **Find the root cause.** Trace from the symptom to the first wrong decision in the code. State it in one line. If three hypotheses in a row fail, stop guessing: add logging or instrumentation, collect evidence, then continue.
3. **Fix at the cause**, with the smallest change. Do not patch the symptom at the call site when the defect is upstream.
4. Run the new test (now passing) and the full suite (no new failures).
5. If the root cause was a trap the next person could fall into again, encode it (PRINCIPLES §5): the regression test first, then a stricter type or clearer name, then a why-comment at the spot.
6. Mark the finding `fixed` with the root cause and the commit. Add the regression test to `tests_added`.

## Do not
- Change unrelated code "while you are there".
- Wrap the failure in try/catch, add a retry, or special-case the input to hide it.
- Edit or relax a test so it passes.

Update `status.json`: `findings` counts, `phase: "trim"`.

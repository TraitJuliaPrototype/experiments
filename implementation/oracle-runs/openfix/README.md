# openfix: seven oracles on the last head of stage `open`'s repairs (2027-01-02)

julia c871c0bf98, TraitWorld e790344. Three runs; `summary.md` and `verdicts.txt` are those of the last to end, so the verdicts of all seven are here:

| Oracle | Verdict |
|---|---|
| corpus | 479 of 484, the 5 known (455, C-184, T-200, T-285) |
| gates | 381 of 382, n130 is known (670). The three new ones, n457 to n459, are among them |
| lib | 29 of 29. `test/ties.jl` was changed: a module that is checked may no longer leave a tie of its own, so the one that the test needs stands in a plain module |
| suites | 2 known (E-373) |
| base | 2 known (304) |
| mbuilds | clean, each output equal |
| record | 488 known, the same lines as `../open` (`record.fails`) |

- **Not run:** `scan` (no change to what it reads) and `sagc` (no C was changed).
- **A run on b9028bb found three faults of the repairs,** each repaired at the rule in 701c1b8 (that run's logs are not kept):
  - the tie question counted Julia's own untyped constructor: F7A of the corpus, and the gates n261, n263, n293, n373, n397;
  - and a call of no arguments, `gs(::Int...)` beside `gs(::String...)`: gate n260;
  - its four places were not named in n170's list.
- **n86** (1337) failed on that run and on one of 701c1b8. It passed here, and by itself twice on a4800b6 and twice on the library of 701c1b8.
- Kept here: each run's counts, failures and verdicts. The logs of the single cases are not kept.

# open: the nine oracles on the stage's last head (2027-01-02)

julia c871c0bf98, TraitWorld a4800b6. Three runs side by side; `summary.md` and `verdicts.txt` are those of the last to end, so the verdicts of all nine are here:

| Oracle | Verdict |
|---|---|
| corpus | 479 of 484, the 5 known (455, C-184, T-200, T-285) |
| gates | 377 of 379. n130 is known. **n155 failed once** |
| lib | 29 of 29 |
| suites | 2 known (E-373) |
| base | 2 known (304) |
| scan | 2 known (E-615) |
| sagc | clean |
| mbuilds | clean, each output equal |
| record | 488 known, the same lines as merge6 |

- **n155** (`n155-once-failed.log`): a child process ended after 1.6 s and wrote nothing. By itself it passes. Of 200 runs on each head, one failed in the same way, on the heads **before** the stage (`n155-repeated.log`).
- **n86 failed on the head before, ca163f0,** and by a fault of the stage: ten of Julia's own methods were read otherwise. Repaired in a4800b6. What is left of it are two conversions of CHOLMOD, which now hold and have left the gate's list.
- Kept here: each run's counts, failures and verdicts. The logs of the single cases are not kept.

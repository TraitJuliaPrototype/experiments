# merge4 to merge6: the merge of result, btime, noread and rel (2027-01-02)

- **merge4:** julia 84d8398242, TraitWorld d713961 (result, btime, noread). Its `record` did not read the library (its depot was shared with `corpus`).
- **merge5:** julia c871c0bf98, TraitWorld 21849c1 (and rel). Gate n430 failed: finding 1336. `record` again in a depot of its own: **merge5rec**.
- **merge6:** julia c871c0bf98, TraitWorld ec2d7dd, the merged heads. The oracles that read the library; `base` and `sagc` ask Julia alone and stand from merge5.
- **Gate n86 failed once** (`n86-once-failed.log`: `similar`, listed as "wider", was not) and passed in merge4, merge5 and ten runs by itself, five on this library and five on 21849c1. The gate drops the compiler's code when memory fills up, so its reading may depend on the moment. Not shown.
- Kept here: each run's counts, failures and verdicts. The logs of the single cases are not kept.

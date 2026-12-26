# The checkpoint's runs (E-1010, second part)

What [the Fable checkpoint](../../../../writeup/reviews/2026-12-26-engine-checkpoint.md) (in the design repository: `writeup/reviews/2026-12-26-engine-checkpoint.md`) rests on. Heads: julia a15ed941b3, TraitWorld bf7c70a. One run each, on a node under load.

- `run.sh`, `count.jl`: the ports' six modules and comp's six packages, checked with the engine as it is (`read`) and without its reading of Julia's code at open values (`noread`). Entries that pass: 651 and 464 (the `MODULE` lines). `tab.py` counts an entry read at several signatures once, so its table says 542 and 404; its list of functions is what the checkpoint uses. Its last line means: 36 functions in the ports, 65 in comp, 20 in both.
- `tab2.py`: where the open type stands in each read call.
- `census-rows.sh`: upstream's 69,891 methods against 27 rows one could declare.
- `own.sh`: a program where the read answer could change with no second package. The engine refuses it.
- ODECore's two logs are compressed. The scripts name their first directory, `wt/engjudge-tmp`.

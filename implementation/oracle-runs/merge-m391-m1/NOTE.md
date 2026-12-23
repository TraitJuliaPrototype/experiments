The merge of m391, m494, t498 and the fixes of 493, 531 and 532: julia 377500eb5a, TraitWorld e5e2a9a, `bounds_engine` off. Every line of the
verdicts is known but one: gate n228, new in this merge, hung once. The race was the gate's (its two loops of `yield`, one on each
thread, could keep the check's task from beginning, as in plain Julia). Mended, it passes 600 of 600 (`../../m391-review/load/logs/n228-repeat.log`).
`mbuilds` read the checkout at TraitWorld 4cdd2d5: it runs again after the merge.

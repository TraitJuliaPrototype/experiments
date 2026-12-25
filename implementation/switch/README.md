# switch (E-997): what stands before the bounds engine becomes the default

Two engines answer "does this package pass the fully typed check": the present check (at stand-ins; the default) and the bounds engine (`TraitWorld/src/bounds.jl`, behind the preference `bounds_engine`). This stage empties the list before the switch (`writeup/record/findings.md` §4) and says what the engine costs. It does not switch and deletes nothing of the present check.

**Base:** julia 0b4faef7e2 (`wt/price-julia`, read only), TraitWorld 4e093c2, TraitTables 658c5e6, TraitCSV 05013ee, TraitMakie 6f0beae, TraitDifferentialEquations 51f65f7, TraitReport ec34d12, experiments b09f04fe.

# What decides, written before the first run

*Nothing in this section is changed after the first run.* "Engine on": the preference `bounds_engine`. "By turns": stage and base in alternation, medians.

1. **The list.** Every case that `findings.md` names for 929 a, 450, 484, 544, 418, 420, 427, 415, 370, 372 is refused, or reported, as it should be: in a fresh process, and in a session after an edit where the finding speaks of one.
2. **The number of arguments.** A family of cases made by a script: ways to tell a length apart, times ways to write an open length. Each wrong program is refused, each right one passes or is named "not yet". The truth of a case is what running it at several lengths does. The control: with the rule cut out, the wrong ones pass again.
3. **No verdict of the ports is lost,** engine on: TableCore 26/26, CSVCore 18/18, PlotCore 108/108, Backend 24/24, ODECore 172/173, TraitArrayTools 13/13; comp: Uncertain 81/81, RingBuffers 23/23, SortedMaps 31/33, Numerics 61/61, TextTables 47/49, Lab 35/36. Each lost one is explained as a true refusal.
4. **The corpus, engine on:** more than 470 of 484 rows, and no row that passes at the base fails.
5. **Kept verdicts equal those from nothing** (`../join/kept.sh`, engine on and off: 0 differ), and the standing test of kept verdicts (`../ne10/table.sh`) passes.
6. **Times.** The first check of a session, engine off: at most +2 % by turns. The precompilation of the ports, engine on: at most +5 % by turns.
7. **The oracles,** engine off: known failures only, compared with `../oracle-runs/price`. Corpus, gates and lib with the engine on, each difference from engine off with its cause. comp's test once.
8. **Four lists for the next stage:** what differs with the engine on; what serves the present check alone, with an order of its deletion; what the engine costs, by a profile; the wrong refusals of real packages.

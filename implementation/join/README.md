# join (E-994): stages whole and ode on `next`, and findings 980 and 981

Two finished stages (`../whole`, `../ode`) come onto one build that already holds `rec`, `ends`, `keep` and `drops`. One fault is repaired (980), one is located (981), and every check runs once on the merged heads.

**Base** ("`next`"): julia c6ebde54d0 (`wt/drops-julia`), TraitWorld 5df2936 (`wt/keep-tw`), TraitTables 7b849fd, TraitCSV 266e15d, TraitMakie a133867, TraitDifferentialEquations 3618806. **Stage** ("join"): the branches `join` of the same repositories.

# What decides, written before the first run on the merged build

*Nothing in this section is changed after the first run.*

"Engine on" is the bounds check compiled in (the library's preference `bounds_engine`). "Engine off" is what a user has by default. "By turns" is stage and `next` in alternation, medians, each with stores filled alike.

1. **No verdict is lost.** Engine on:
   - TableCore 26 of 26, CSVCore 18 of 18, PlotCore 108 of 108, Backend 24 of 24;
   - ODECore 170 of 173 as `ode` left it, 172 with TraitArrayTools' mode line; TraitArrayTools 12 of 12 with it;
   - comp's packages as `../rec/logs/comp`, but TextTables, which `ode` changed from 46 of 52 to 47 of 49;
   - a verdict that rests on kept code equals the verdict from nothing: 0 differ, between processes, with an edit between the sessions too.
2. **The oracles** fail only where `tools/oracles/known.txt` says so. A failing item that `drops`, `whole3` and `ode` do not have is explained.
3. **Tests.** The four ports' own tests pass, engine on and off.
4. **Times, against `next` by turns.** Not slower than 3 %:
   - the target session, engine off, store on (all inputs without the builds, and the whole);
   - the first check of the target program in a new session.
   - The quick build at a prompt, with a store that a prompt session filled: at `next` it finds nothing (7.1 to 7.7 s in `whole`); wanted: what it takes after a script has filled the store (4.2 s there).
   - ODECore's first solve: at most 25 ms (`drops` measured 21.7 ms with the branches `ode`).
5. **980:** after a prompt session one image of checks is left and the next prompt session loads it. Gate n318 fails on `next` and passes here.
6. **981:** the stage and the cause are named by a measurement. Where a repair is made: `describe`'s first display compiles in at most 170 ms (154 before the three stages), and nothing that must end holds (gate n319, stage `ends`' and `drops`' tests of stale answers).
7. A time or a verdict that differs is explained, not only noted.

# ne9-review: the review of stage ne9 (E-830 to E-839)

- **Reviewed:** TraitWorld `ne9` 9a289eb against `unified` f09d0c3; experiments `ne9` ee5cdead. The review: `writeup/reviews/2026-12-23-ne9.md`.
- **julia:** 91711cfeda (`wt/m384-julia`) and 89d9f2c4a3 (`wt/w352c-julia`, the new `next`), both read only.
- **Trials:** TraitWorld `ne9-review`, off `ne9`: 85ca2c5 (findings 480, 481), 7899b4a and 3cc47bc (451, 482).
- **The setting:** the engine on.
- **Logs:** `logs/<what>-<label>-<library>.log`. Library: `ne9-tw` is the stage, `ne8b-tw` is f09d0c3, `ne9r-tw` the trials.
  Labels: `a` on 91711cfeda, `new` on 89d9f2c4a3, `fix` the first trial, `raisefix` and `fix2` all trials.
  `raisefix` logs of the probes and the corpus ran on 7899b4a with the edit that is now 3cc47bc.

## How to run

From the workspace's root, through `tools-local/onnode.sh`; P is `wt/ne9r-exp/implementation/ne9-review`.

```
-c 4 -m 20G -t 30:00      -- bash $P/run.sh sampled|consts|raise|more|kw <label>       # E-830, E-832 to E-834; env LIBS, JT
-c 2 -m 12G -t 20:00      -- bash $P/one.sh notes.jl|time.jl|dups.jl|residue.jl <label>  # E-831, E-836, E-837, E-835; env LIB
-c 24 -m 90G -t 1:30:00   -- env JOBS=22 bash $P/table.sh table|mutants <label> […]     # E-831, E-838, E-839: ../ne8b's table with ../ne8b/cases-ne9r.jl
-c 12 -m 60G -t 45:00     -- env P=12 bash $P/fuzz.sh <label>                           # E-835
-c 8 -m 40G -t 1:00:00    -- bash $P/stage.sh rows.sh|cores.sh <label>                  # E-838, E-839: the corpus, the cores
-c 2 -m 12G -t 10:00      -- bash $P/gate.sh <label>                                    # gate n170 on a library
```

`../ne8b/mkpkgs-ne9r.py` and `../ne8b/cases-ne9r.jl` hold the packages Z1 to Z9, ZE1 to ZE3. `../ne8b/table.sh` and `probe.jl` read them
(changed on this branch only, with the allow list of n170 for the trials).

## Results, 2026-12-23

A **wrong acceptance**: an entry passes and the run shown with it raises a `MethodError`.

| | What | Stage | f09d0c3 | Trials | Logs |
|---|---|---|---|---|---|
| E-830 | Counts read at one element (`sampled.jl`) | **21** | 10 | 10, the same ten | `sampled-*` |
| E-831 | Notes of an entry read at another's constants: a kept verdict (packages Z, 41 cases) | **6 wrong acceptances** | 0 of 16 run | 0 of 41 | `table-z`, `table-z-ne8b`, `table-zfix`, `notes-*` |
| E-832 | Constants, mutable objects, splits, recursion (`consts.jl`) | 3 | 24 | 3 | `consts-*` |
| E-833 | The raise rule at constants (`raise.jl`) | 7 | 30 | 3 | `raise-*` |
| E-834 | `invoke`, declared functions, higher order (`more.jl`); keywords (`kw.jl`) | 9; 6 | 11; 6 | 3; 6 | `more-*`, `kw-*` |
| E-835 | Fuzz: 170 of Base's functions at constants, 76375 entries, 33844 raise at constants only | 63 | 828 | 5 | `fuzz-*`, `residue-*` |

- E-831 compares a kept verdict with a fresh check. f09d0c3 has no difference because it reads no constants: its fresh check accepts these
  programs too, and they raise. So the programs are not newly accepted; that a kept pass differs from a fresh check is new.
- False refusals: one in `raise.jl` (a keyword function of another package, finding 452), none new. The fuzz found no right call refused and no
  wrong result type with either library.
- The three that `consts.jl` leaves (`own-constprop-none`, `own-rec-swap`, `split-cond`) and the three of `more.jl` with the trials (`sum`,
  `map`, a broadcast over `["a"]`) raise on some runs only at the types passed.
- No wrong acceptance of the stage in the fuzz is new: each is one at f09d0c3 too.
- **What the fuzz leaves** (`residue-a-*`): `<`, `cmp`, `max`, `min`, `minmax`, `join`, `widen` close with the trials, `join` as not yet. In
  `foldl(Int, "12")`, `repr("a", nothing)`, `split("12", +)`, `strip(nothing, "a")` Julia's inference itself does not know that the call raises.
- **With the trials** (`fuzz-fix2-ne9r-tw`, 3cc47bc): 5 wrong acceptances in those four functions, no right call refused, no wrong result type.

**E-836, time** (`time-a-*`): a tree of own calls, each at other constants. Depth 12: 27.9 s, f09d0c3 1.44 s. Depth 11: 5.06 and 0.66 s. Depth 10:
1.29 and 0.31 s. It ends, and grows faster than the number of frames at constants.

**E-837, ODECore's "not yet"** (`cores-dups-*`, `cores-new`, `dups-*`): 741 in each of my seven runs of 9a289eb, on both julias; 747 not seen. In a run
with 741 no two faults are the same. With the trials 756 and 762, the same verdicts. The added ones are "more than 60 methods" faults at
one line of `enter_callbacks!`, one for each signature a frame was read at. Two runs print different variables for the same type:
`generalize` binds them in the order of an `IdDict`.

**E-838, on 89d9f2c4a3**

| | Result | Log |
|---|---|---|
| The table (the builder's 382 cases) | PASS, 367 the same, case by case as `table-i7` | `table-new` |
| The corpus | 230 pass, 3 expected failures, F6A F6B P1 P2 YK; as `rows-i7`; tripwire 0, own errors none | `rows-new` |
| The cores | TableCore 12, 3, 6; ODECore 69, 2, 57; "not yet" 741; own errors none | `cores-new` |
| My probes | the same sets as on 91711cfeda | `*-new-*` |
| The Z cases | ZE1, ZE1two, ZE3, ZE3two wrong acceptances (16 cases run) | `table-z-new` |

**E-839, the mutants and the trials**

- **Mutants** at 9a289eb, the kinds the builder did not run (`mutants-r1` to `r3`), cases that fail: lookup 98, asserts 15, code 16, invoke 11,
  global 45, loose 7, subtype 6, discharged 2, meet 1, signature 1, passed 1. `residuals` and `trusted` fail none, as expected there.
- **First trial:** table PASS, 408 of 423 the same (`table-fix`); corpus and cores with the stage's verdicts (`rows-fix`, `cores-fix`).
- **All trials:** table PASS on 89d9f2c4a3, 408 of 423 (`table-raisefix-new`, 7899b4a); corpus and cores with the stage's verdicts (`rows-raisefix`,
  `cores-raisefix`). Gate n170 passes with the allow list of this branch (`n170-*`).

## Not run

The oracles; the gates but n170; the ports' packages; precompile times. No gate was written: `sampled.jl` and the Z packages are the tests to take over.

# The recheck of 4cdd2d5, 2026-12-23 (E-840 to E-842)

TraitWorld `ne9` 4cdd2d5 on julia 89d9f2c4a3. Comparisons: 9a289eb (`ne9r-twb`), f09d0c3 (`ne8b-tw`). Trial: TraitWorld `ne9-review` d6d275b (`ne9r-tw`),
4cdd2d5 with the fix of finding 487.

```
-c 6 -m 30G -t 40:00 -- env JT=wt/w352c-julia bash $P/run.sh recheck|recheck2|recheck3|recheck4|recheck5 <label> [names…]     # E-840; env LIBS
-c 12 -m 60G -t 40:00 -- env JT=wt/w352c-julia LIB=wt/ne9-tw P=12 bash $P/orders.sh <label> <programs a part>                 # E-841
-c 2 -m 12G -t 10:00 -- env LIB=wt/ne9-tw SETTING=on|off bash $P/one.sh callable.jl <label>                                    # finding 488
```

**E-840, 152 cases** (`recheck*-r-*`). A wrong acceptance: the entry passes and the run raises a `MethodError`.

| | f09d0c3 | 9a289eb | 4cdd2d5 |
|---|---|---|---|
| `recheck`: recursion, cycles, growth, a trait's operation | 23 | 1 | **3**: `in-cycle`, `in-cycle-always` (455), `prop-cycle` (486) |
| `recheck2`: counts, `invoke` | 6 | 10 | **3**: `type-ntuple` (450), and `ctor-base`, `broadcast`, which raise on some runs only |
| `recheck4`: growth with an unused result | 4 | not run | **4** (487); the trial 0 |

- `s-op-varargs`, `s-op-tuple` name ERROR in the whole file, as a module before them is closed. Alone they are refused, as they should be (`recheck2-one`, `-two`).
- `s-callable-tuple` is an error of the library (488, `recheck3`, `callable-on`, `callable-off`).
- `recheck3`, `recheck5`: calls whose run raises `NotFullyTypedError`. The harness does not count them. They are read by hand.

**E-841, random call graphs** (`orders-*`): 2 to 6 own functions that pass a Symbol on or give a constant, by a call, a closure, a loop, `invoke`, a keyword;
40% have cycles. Each entry checked alone against three orders. What passes is kept, a method of another owner is added, and the kept
questions are compared with a fresh check. 2400 programs in run `c`:

| | Order changes a verdict | the same, with cycles | Ended rightly | Held wrongly |
|---|---|---|---|---|
| 9a289eb | 234 | 637 | 1696 | **57** |
| 4cdd2d5 | **0** | 30 | 2533 | **0** |

All 30 pass alone and are refused among others (455). Runs `a` and `b` are the program's first forms; their other owner's code asks at the types what it asks
at constants, so they test the order only.

**E-842, the trial of 487** (`*-r487`, d6d275b): the table PASS, 417 of 432 the same; the corpus verdict by verdict as `../ne9/logs/rows-i8`; the
cores 12, 3, 6 and 69, 2, 57 as `cores-i8`, ODECore's "not yet" 786 (780).

**Not run:** the oracles, `sampled`, `raise`, `more`, `consts`, `notes`, `kw`, the constants' fuzz and the mutants on 4cdd2d5 (the builder's logs `*-i8*`), precompile times.

# ne1: the bounds check, the new engine's first stage (E-646 to E-648)

Move 2's engine built clean-room ([the design](../../../writeup/plans/2026-12-19-fta2-bounds-check.md), on branch
`fta2-writeup`), form A of the stand-in (E-645), in the library's Julia code: no julia rebuild. The present check is
untouched and stays the default.

- **The engine:** TraitWorld `src/bounds.jl` (branch `fta2`, `wt/fta2-tw`), module `TraitWorld.Bounds`.
- **The switch:** `check_bounds(M)` returns a `BoundsReport`; at a module's end in a fully typed mode the engine replaces
  the present check where `bounds_engine!(true)` or `JULIA_TW_ENGINE=bounds` (a refusal raises `BoundsCheckError`).
- **Its output per method** (`BoundsVerdict`): the verdict (`:pass`, `:refused`, `:notyet`), the faults with kind,
  owner and place, the residuals, the obligations on other owners' code (signature and caller), and the record of each
  call in the module's own code with what settled it (`CallRow`: `:own`, `:own_split`, `:operation`, `:declared`,
  `:library`, `:obligation`, `:residual`, `:barrier`, `:notyet`, `:fault`).

## How to run

```
tools-local/onnode.sh -c 4 -t 0:40:00 -m 24G -- wt/fta2-exp/implementation/ne1/run.sh <label> corpus
tools-local/onnode.sh -c 4 -t 0:40:00 -m 24G -- wt/fta2-exp/implementation/ne1/run.sh <label> cores cost profile tablecore odecore
```
- `corpus.jl` is the corpus runner (`../must-refuse/run.jl`) with the switch on. A row's `reason` is not asked: the
  engine's messages are its own. After a row's edit (`after`) the engine checks the row's modules again.
- `cores.jl`: probe 3's harness, a profile of its warm check, `TableCore` (included from TraitTables e1ec1f4),
  `ODECore` (through `env/`, a copy of `../ftt1/env-odecore-ftt1` with TraitWorld at `wt/fta2-tw`).
- `dbg.jl <row file>`: one row's verdicts with the record of each call.

## Results, 2026-12-19

julia `next` d5d6167518 (`wt/w197-julia`, read-only); TraitWorld `fta2` on 47e4f2b with the engine uncommitted (the
logs' first line: `+dirty`). The engine is committed as c7f229e; the r3 runs lack its last two changes (the test by
methods asked before the library's forwarders; one stand-in per narrowed type, after `ODECore`'s run that did not end),
r4 has them. Node csp14c01, load 19 to 24 of 128, 4 cores, QoS standby; one run each. The final runs: `logs/corpus-r3.log`, `logs/cores-r3.log` (the harness,
the profile, `TableCore`), `logs/cores-r4.log` (`ODECore`).

### E-646: the corpus

`grep '^rows\|^not yet' logs/corpus-r3.log`: **92 of 103** rows as their ground truth asks (three of them refused with a
"not yet" among their faults, which counts as a refusal), and E-645's H1 and G1: 1 of 2.

- **Must-refuse rows the engine accepts (the gate's direction): 2, and 1 expected failure.**
  - H1 (`applicable(helper, x)` at an open value): the table names `applicable`, `hasmethod` and `Core._hasmethod`, but
    the pass of H1's entry notes no call at all (`dbg.jl`: no row, the result the stand-in). Not located. Open issue 318.
  - U1 (`ConvertsTo{T}` in an intersection with an erasing trait, T-198): the engine reads the box's forwarder as the
    library's code. Open issue 318.
  - Y6: compiler C-184's expected failure, as for the present check.
- **Rows that must pass and are refused: 7, and 2 expected failures** (N13, N14: T-200, as for the present check).
  F6A and P2 refused as "not yet" (Julia's undeclared function at an open value: below). F6B, YK, U10, U11, U12 refused:
  a declared call at two variables through closures (YK), another package's declared function at an unbounded variable
  (F6B), `length` at `HasLength`'s box typed as Julia's undeclared function, not as the operation (U10 to U12).
- On the way (`logs/corpus-d2.log` to `logs/corpus-r2.log`): 76, 82 (a crash in the pass counted as refusals), 86, 92.
  Each change was at a rule: the module's own function read at every method; a declared function's result met with
  Julia's own only at a dispatch tuple (Z7); a lookup with an ambiguity included and never settled (X18); an obligation
  on another package's code that no check discharged is "not yet" (Z1); a branch needs a `Bool` (Y1, Y2, N7); a test by
  methods (H1, not yet effective).

### E-647: `TableCore` and `ODECore`

`grep '^TableCore' logs/cores-r3.log` and the lines above it: **21 entries: pass 11, refused 2, not yet 8** (the present
check passes 18, E-645).
- Refused, true for some type: `floats(c)` and `floats(c, skip)`, `Float64(x)` at an unbounded cell type
  (raises at `String`, E-571). `summarize` meets it too (not yet, below).
- Not yet, one class: **Julia's undeclared container functions at an open value** (`getindex`, `push!`, `Set{T}()`,
  `string`): typed at the bound by Julia's own inference, which states nothing in the variable's terms, so the code after
  is typed at the bound. `cell`, `addcolumn!`, `rows`, `head`, `sortby`, `summarize`, `describe`, `cellstring`. The
  present check reads Base's bodies at the stand-in there. Open issue 319.
- **`ODECore`: the pass does not end.** With a line per method (`FTA2_PROGRESS=1`, `grep '\[bounds\]' logs/cores-r5.log`):
  70 methods in 23.8 s, then the entry `SolverOptions` (`core.jl:935`) runs past the job's 20 minutes. An earlier
  non-termination (a fresh stand-in per narrowing at a recursive call) is fixed; this one is not located. A hang on code a
  user writes: open issue 318.

### E-648: the cost, and K3

`grep '^trivial\|^typical\|cost:' logs/cores-r3.log`; warm (the engine compiled, the verdict cache emptied, each check
a module of its own):

| | plain inference, ms/entry | the bounds check, ms/entry | ratio |
|---|---|---|---|
| trivial K=10 | 0.055 | 7.9 | 142 |
| trivial K=40 | 0.031 | 2.1 | 67 |
| typical K=10 | 0.186 | 10.6 | 57 |
| typical K=40 | 0.087 | 2.8 | 32 |
| `TableCore` (21 entries; plain: each entry at `Float64`) | 0.79 | 18.2 | 23 |

**K3 (10 times plain inference) does not hold.** The profile of the warm check (typical K=40, 159 samples,
`logs/cores-r3.log`, the flat profile before `=== TableCore`):
- the lookup under the bound, 103 samples (65 %), 68 of them its own (the generalized type built and hashed as a key);
- Julia's own inference of the obligations' results, about 45 (28 %);
- the check signature's places (`_place_seeds`), 27 (17 %);
- the typing pass of the module's own code: the rest, about 20 to 30 samples.

Printing types into the messages was 38 % of an earlier profile (`logs/cores-r1.log`); messages are kept as their parts
since. **Each remaining part is a cache, keyed as Julia keys its own,** not a patch at a case: the lookup under the bound
per (function, bound pattern) kept across worlds and ended by the method table's own invalidation (in the compiler: a
check instance with the lookup's edges); Julia's result of an obligation read from Julia's code cache
(`jl_rettype_inferred`); a method's check signature kept per method. With those, the pass alone is about 0.5 ms an
entry at typical K=40, 6 times plain inference: an estimate from the profile's shares, not a measurement. Open issue 320.

### What is "not yet", counted

`grep -o 'not yet: [a-z A-Z'"'"']*' logs/corpus-r3.log logs/cores-r3.log | sort | uniq -c`. The classes: Julia's undeclared
function at an open value whose result states nothing in the variable's terms (the most); a generated function at an open
value; `invoke` at an open value; a function of the module given to another owner's function (a `Callable` bound); a
declared function whose package rests on Julia's code (its residuals carried up); an obligation on another package's
code that no check discharged; narrowing to a type that is no concrete or abstract data type; more than 60 methods
under the bound; a method with no check signature.

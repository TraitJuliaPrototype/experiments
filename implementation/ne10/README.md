# ne10: what a checked package runs is read, or asked of its owner (findings 452, 456, 483, 487, 489; E-898 to E-902)

- **julia** `wt/m391r-julia` 377500eb5a (`next`), read only. No change to Julia.
- **TraitWorld** `ne10` (`wt/ne10-tw`, off `unified` e5e2a9a), head b67e710: `src/bounds.jl` and 6 lines of `src/package.jl`, +590 −117 in all, comments included.
- **experiments** `ne10` (`wt/ne10-exp`, off `main`): this directory; 44 rows in `../must-refuse/` (M1 to M44); gates n231, n232; the standing table's fixtures and `expect.txt` in `../ne8b/`; T-246 to T-248 and M44 in `tools/oracles/known.txt`; `../oracle-runs/ne10-full`.
- **The setting:** the engine on. The oracles run with it off, as users get the library.
- "Before" is e5e2a9a (`wt/ne10-base` in a log's name). Logs that name 067ac08 are the last commit but one: b67e710 changes the text of one message.

## The rule

**What a checked package runs is either read by the check, or asked of its owner; nothing runs that is neither.** Where it does not hold yet: "What stays open". As a user reads it:

- **Your own code** is read, wherever you call it, whether its result is used or not.
- **Another package's code** must have been read by that package's own check. This holds for a call, and also where Julia's code
  runs it for you: given to `map`, `invoke`d, broadcast, or a method of `==`, `show`, `convert` or `iterate` that a value's type brings.
- **Your own function given to Julia's code** (`map(f, xs)`) is run at types the check does not see. It passes only if it is an entry
  (public, so read at its declared types). Otherwise: write the loop, or export the function.
- **A function kept for later** (`Timer`, `atexit`, a `Ref{Any}`), or run by name or in another world (`eval`, `invoke_in_world`,
  `@invokelatest`): not yet. `invokelatest(f, x)` of a named function passes.
- **A keyword function is an entry at its keywords' declared types.** An untyped keyword takes any value. A call of it, in the module or
  from another package, states names it has, at values of their types.
- **What Julia calls on its own** is an entry: a module's `__init__`, a `@ccallable` method.

### How it is decided, in one place

- **Every call of another owner's function** goes through `asks!` (`src/bounds.jl`). It takes the methods the call's own lookup finds and
  the methods Julia's code of the call reaches, read from the edges of that code (`reach_of`: down to the first method that is not Julia's). Each
  is asked of its owner (`owner_asks!`): its package's check passed and read it; the module's own must be an entry.
- **Code the call is given** (functions, types, callable structs in the arguments' types: `given_code`) must be called in code that leaves
  nothing to dispatch, or stay visible in the result's type, or be dropped by code without effects. Otherwise the check does not know what runs: not yet.
- **The module's own calls** are read as if their result were used (`read_si`), which is how a recursion with an unused result is seen
  (487). One that Julia stops following, because its types grow, is not yet.
- **Keyword methods** (`check_signatures_of`): read with every keyword given, and with each one left out in turn, so that each default is computed.

**On d6d275b (the tried fix of 487): its idea is taken, not its code.** It marks a call of the module's own as used, as this stage does. Alone it closes every
wrong acceptance of the recursion cells (`ways-trial-ne10-trial`: 19 cells, none). What it leaves is a pass on `grow-used/own`, which then raises
`NotFullyTypedError` in strict mode, finding 489's kind. So this stage adds one more step: where Julia says it stops following a recursion, the entry is not yet. The price is
`grow-unused/own`, right code that d6d275b passes and this stage does not (546).

## How to run

From the workspace's root, through `tools-local/onnode.sh`; P is `wt/ne10-exp/implementation/ne10`. Labels are free.

```
-c 4 -m 16G -t 20:00 -- env LIB=wt/ne10-tw bash $P/one.sh ways.jl <label> [cases…]     # E-898: the table of ways; LIB=wt/ne10-base before
-c 8 -m 40G -t 1:00:00 -- bash $P/stage.sh rows.sh <label> [m]                         # E-899: the corpus; SETTING=off: the present check
-c 8 -m 40G -t 1:00:00 -- bash $P/stage.sh cores.sh <label>                            # E-899: TableCore, ODECore; faultdiff.py compares two logs
-c 24 -m 90G -t 1:30:00 -- env JOBS=22 bash $P/table.sh table <label>                  # E-900: the standing test; `mutants <label> passed discharged`
-c 10 -m 40G -t 40:00 -- bash $P/probes.sh <label>                                     # E-900: the programs of ne9 and its review; FUZZ=1: the fuzz
-c 4 -m 24G -t 40:00 -- env LIB=wt/ne10-tw bash $P/gates.sh <label> n170 n185 n231 n232
-c 4 -m 24G -t 1:00:00 -- bash $P/gtab.sh <label>                                      # E-901: precompile times
```

`mkrows.py` writes the rows M1 to M44; `waystable.py` writes the table below. `dbg/`: the programs used to find a cause.

## E-898: the ways a frame comes to run code (`ways.jl`, gate n232)

One small package per cell: 418 cells. The columns are the owner of the code that runs: the module's own (`own-bad`: a call in it has no method;
`own`), a package whose check passed (`dep-unread`: a function no entry reaches; `dep`), a package never checked (`plain`), Julia (`julia`).
`own-bad`, `dep-unread` and `plain` must be refused. **Bold** marks a wrong answer: a wrong acceptance (**passes**), or right code refused
(**right code**). "A limit" is right code that is not yet, and is meant to be. `x → y`: before → after.

| | before | after |
|---|---|---|
| wrong acceptances | **81** | **0** |
| right code refused, against what the table wants | 10 | 0 |
| right code not yet, a stated limit | 40 | 68 |

Of the right code, 11 cells newly pass and **28 are newly not yet** ("Newly refused" below).
Logs: `ways-final-ne10-base` (with `ways-final-b`: eight cells that a timer's error garbled), `ways-final-ne10-tw`.

| Way | own-bad | own | dep-unread | dep | plain | julia |
|---|---|---|---|---|---|---|
| `call` | refused | passes | refused | passes | not yet | passes |
| `splat` | refused | passes | refused | passes | not yet | passes |
| `splat-vec` | refused | refused (a limit) | refused | refused (a limit) | not yet | refused (a limit) |
| `invoke` | refused | passes | refused | passes | **passes** → not yet | passes |
| `invoke-method` | not yet | not yet (a limit) | not yet | not yet (a limit) | not yet | not yet (a limit) |
| `atinvoke` | refused | passes | refused | passes | **passes** → not yet | passes |
| `latest` | refused | passes | refused | passes | not yet | passes |
| `atlatest` | **passes** → not yet | passes → not yet (a limit) | **passes** → not yet | passes → not yet (a limit) | **passes** → not yet | passes → not yet (a limit) |
| `callatest` | refused | passes | refused | passes | not yet | passes |
| `world` | **passes** → not yet | passes → not yet (a limit) | **passes** → not yet | passes → not yet (a limit) | **passes** → not yet | passes → not yet (a limit) |
| `worldtotal` | **passes** → not yet | passes → not yet (a limit) | **passes** → not yet | passes → not yet (a limit) | **passes** → not yet | passes → not yet (a limit) |
| `unused` | refused | passes | refused | passes | not yet | passes |
| `const` | refused | passes | refused | passes | not yet | passes |
| `apply-const` | refused | passes | refused | passes | not yet | passes |
| `tuple-of-fns` | not yet → refused | not yet (**right code**) → passes | refused | passes | not yet | passes |
| `union-of-fns` | refused → not yet | passes → not yet (a limit) | refused | passes | **passes** → not yet | passes |
| `anyref` | not yet | not yet (a limit) | **passes** → not yet | passes → not yet (a limit) | **passes** → not yet | passes → refused (a limit) |
| `fnfield` | refused | passes | refused | passes | not yet | passes |
| `fnfield-arg` | **passes** → refused |  |  |  |  |  |
| `opaque-arg` | **passes** → not yet |  |  |  |  |  |
| `union-arg` |  |  |  |  | **passes** → not yet |  |
| `fnarg-splat` | **passes** → refused |  |  |  |  |  |
| `fnfield-splat` | refused | passes | refused | passes | not yet | passes |
| `tfield` | not yet → refused | not yet (**right code**) → passes | refused | passes | not yet | passes |
| `closure` | refused | passes | refused | passes | not yet | passes |
| `callable-own` | refused | passes |  |  |  |  |
| `callable` |  |  |  |  | not yet |  |
| `finalizer` | not yet | not yet (a limit) | not yet | not yet (a limit) | not yet | not yet (a limit) |
| `finalizer-dyn` | not yet | not yet (a limit) | **passes** → not yet | passes → not yet (a limit) | **passes** → not yet | passes |
| `opaque` | refused | passes | refused | passes | not yet | passes |
| `opaque-field` | refused → not yet | passes → not yet (a limit) | refused → not yet | passes → not yet (a limit) | not yet | passes → not yet (a limit) |
| `generated-body` | refused | passes | refused | passes | not yet | passes |
| `generator` | **passes** → not yet | passes | **passes** → not yet | passes | passes | passes |
| `default-arg` | refused | passes | refused | passes | not yet | passes |
| `generator-raises` |  | **passes** → not yet |  |  |  |  |
| `generated-entry` | **passes** → refused |  |  |  |  |  |
| `cfunction` | refused | passes | refused | passes | not yet | passes |
| `jlcall` | **passes** → not yet | passes → not yet (a limit) | **passes** → not yet | passes → not yet (a limit) | **passes** → not yet | passes |
| `modify` | refused | passes | refused | passes | not yet | passes |
| `eval` | **passes** → not yet |  |  |  |  |  |
| `eval-own` | **passes** → not yet |  |  |  |  |  |
| `include-string` | **passes** → not yet |  |  |  |  |  |
| `init` | **passes** → refused | passes |  |  |  |  |
| `ccallable` | **passes** → refused | passes |  |  |  |  |
| `grow-unused` | **passes** → not yet | passes → not yet (a limit) |  |  |  |  |
| `grow-used` | not yet | passes → not yet (a limit) |  |  |  |  |
| `grow-unused2` | **passes** → not yet |  |  |  |  |  |
| `grow-splat` | **passes** → not yet |  |  |  |  |  |
| `grow-invoke` | **passes** → not yet |  |  |  |  |  |
| `grow-kw` | not yet |  |  |  |  |  |
| `grow-val` | **passes** → not yet |  |  |  |  |  |
| `mutual` | refused | passes |  |  |  |  |
| `rec-unused` |  | passes |  |  |  |  |
| `unused-const` | refused |  |  |  |  |  |
| `unused-const2` | refused | refused (a limit) |  |  |  |  |
| `given-map` | not yet | not yet (a limit) | **passes** → refused | passes | **passes** → not yet | passes |
| `given-map-tuple` | not yet | not yet (a limit) | refused | passes | **passes** → not yet | passes |
| `given-foreach` | not yet | not yet (a limit) | refused | passes | **passes** → not yet | passes |
| `given-dot` | not yet | not yet (a limit) | **passes** → refused | passes | **passes** → not yet | passes |
| `given-any` | not yet | not yet (a limit) | refused | passes | **passes** → not yet | passes |
| `given-sort-by` | not yet | not yet (a limit) | **passes** → refused | passes | **passes** → not yet | passes |
| `given-compose` | not yet | not yet (a limit) | refused | passes | **passes** → not yet | passes |
| `given-fix` | not yet | not yet (a limit) | **passes** → refused | passes | **passes** → not yet | passes |
| `given-generator` | not yet | not yet (a limit) | not yet | not yet (a limit) | not yet | not yet |
| `given-do` | not yet | not yet (a limit) | not yet | not yet (a limit) | not yet | not yet |
| `given-ntuple` | not yet | not yet (a limit) | refused | passes | **passes** → not yet | passes |
| `given-invoke-map` | **passes** → not yet | passes → not yet (a limit) | **passes** → refused | passes | **passes** → not yet | passes |
| `given-map-any` | not yet | not yet (a limit) | **passes** → refused | passes | **passes** → not yet | passes |
| `given-ntuple-n` | not yet | not yet (a limit) | **passes** → refused | passes → not yet (a limit) | **passes** → not yet | passes |
| `given-do-block-get` | not yet | not yet (a limit) | not yet | not yet (a limit) | not yet | not yet |
| `given-mapfn-any` | not yet | not yet (a limit) | **passes** → not yet | passes → not yet (a limit) | **passes** → not yet | passes |
| `task` | not yet | not yet (a limit) | not yet | not yet (a limit) | not yet | not yet (a limit) |
| `task-fn` |  |  |  |  | not yet |  |
| `task-dep` |  |  |  | passes → not yet (a limit) |  |  |
| `spawn` | not yet | not yet (a limit) | not yet | not yet (a limit) | not yet | not yet (a limit) |
| `timer` |  |  |  |  | **passes** → not yet |  |
| `atexit` |  |  |  |  | **passes** → not yet |  |
| `hide` |  |  |  |  | **passes** → not yet |  |
| `hide-fn` |  |  |  |  | **passes** → not yet |  |
| `hook` | not yet |  |  |  |  |  |
| `type-eq` | refused | passes |  | passes | **passes** → not yet |  |
| `type-eqvec` | refused | passes |  | passes | **passes** → not yet |  |
| `type-show` | not yet | passes |  | passes | **passes** → not yet |  |
| `type-sort` | refused | passes |  | passes |  |  |
| `type-dict` | refused | passes |  | passes | **passes** → not yet |  |
| `type-convert` |  |  |  |  | **passes** → not yet |  |
| `type-iterate` |  |  |  |  | refused |  |
| `splat-iterate` |  |  |  | passes | **passes** → not yet |  |
| `for-iterate` |  |  |  | passes | **passes** → not yet |  |
| `given-type` |  |  |  | passes | **passes** → not yet |  |
| `type-sizeof` |  |  |  | passes |  |  |
| `type-vec` |  |  |  | passes |  |  |
| `given-callable` | **passes** → not yet | passes → not yet (a limit) |  |  | not yet |  |
| `push-callable` |  | not yet → passes |  |  |  |  |
| `kw-call` | not yet → refused | not yet (**right code**) → passes | refused | refused (**right code**) → passes | not yet |  |
| `kw-call2` |  |  |  | refused (**right code**) → passes |  |  |
| `kw-call3` |  |  |  | refused (**right code**) → passes |  |  |
| `kw-default` |  |  |  | passes |  |  |
| `kw-splat` |  |  |  | refused (**right code**) → passes |  |  |
| `kw-wrongname` |  |  |  | refused |  |  |
| `kw-invoke` |  |  |  | passes → not yet (a limit) |  | **passes** → not yet |
| `kw-latest` |  |  |  |  |  | passes |
| `kw-atlatest` |  |  |  | passes → not yet (a limit) |  |  |
| `kw-box` |  | not yet (**right code**) → passes |  | not yet (a limit) |  |  |
| `kw-box-wrongname` |  | not yet |  | not yet |  |  |
| `kw-box-wrongtype` |  | **passes** → refused |  | not yet |  |  |
| `box` | refused | passes |  | not yet (a limit) |  |  |
| `box-good` |  |  |  | not yet (a limit) |  |  |
| `box-dep` |  |  |  | refused (**right code**) → passes |  |  |
| `box-abs` |  |  |  | refused (**right code**) → passes |  |  |
| `kw-entry-required` | **passes** → refused | passes |  |  |  |  |
| `kw-entry-union` | **passes** → refused | passes |  |  |  |  |
| `kw-entry-untyped` | **passes** → refused | passes |  |  |  |  |
| `kw-entry-var` | **passes** → refused | passes |  |  |  |  |
| `kw-entry-trait` |  | passes |  |  |  |  |
| `kw-entry-typevar` | **passes** → refused | passes |  |  |  |  |
| `kw-entry-default-uses` | **passes** → not yet | passes |  |  |  |  |
| `kw-entry-two` | refused | passes |  |  |  |  |
| `kw-entry-defaults-pos` | refused | passes |  |  |  |  |
| `kw-entry-slurp` | **passes** → not yet | passes → not yet (a limit) |  |  |  |  |
| `kw-entry-foreign` | refused | passes |  |  |  |  |
| `kw-entry-ctor` | refused |  |  |  |  |  |
| `kw-entry-kwdef` |  | not yet (a limit) |  |  |  |  |
| `kw-entry-vararg` | refused | passes |  |  |  |  |
| `kw-entry-internal` |  | passes |  |  |  |  |

What each way is:
- `invoke-method`: `invoke(f, m::Method, …)`; `atinvoke`, `atlatest`: the macros; `world`, `worldtotal`: `invoke_in_world`, `_call_in_world_total`;
  `callatest`: `Core._call_latest`; `apply-const`: `Core._apply_iterate`; `modify`: `modifyfield!`; `jlcall`: `ccall(:jl_call1, …)`; `cfunction`: a `@cfunction` pointer, called.
- `fnfield`, `tfield`: a function in a field, typed `Function` or by a parameter; `*-arg`: in an argument, so not known. `opaque`: an opaque closure; `opaque-field`: read from a field.
- `generator`: the generator's own code. The check runs a generator, so one that raises is seen; one that returns is not read (`generator/plain`).
- `grow-*`: a recursion whose types grow. `given-*`: code given to Julia's functions. `type-*`: code a value's type brings.
- `box/own-bad-dep`, no column of its own: an own function with a bad body, given to another package's trait argument. Not yet, before and after.
- `kw-entry-*`: a keyword function's own body. `box*`: a function given to a trait argument, `f::Callable{Tuple{Int},Int}`.

The three cells of right code that pass with "a limit" wanted: a finalizer and a `jl_call1` of Julia's own function, and `map(d, Any[x])`, where the called
method is asked of its owner although Julia dispatches at run time (rule 18's kind).

### Newly refused, right code (28 cells)

Before, all 28 passed. **11 of them then raised `NotFullyTypedError` in strict mode**, so their pass was no promise kept: `atlatest` and `world` (3 each), `anyref` (2),
`grow-used/own`, `given-mapfn-any/dep`, `kw-atlatest/dep`. The other **17** returned: they are the false refusals this stage costs.

| What | Cells | Write instead |
|---|---|---|
| `@invokelatest`, `invoke_in_world`, `invoke` with keywords, `_call_in_world_total` | 11 | `invokelatest(f, x)`; the call itself. (489) |
| a call of a value of type `Any`, `Function` or `OpaqueClosure` read from a field or a `Ref{Any}` | 6 | a field with a type parameter, or a trait (`Callable{…}`) |
| a function given to `finalizer`, `Task`, `ccall`, a `Ref{Any}` | 4 | none yet |
| a recursion whose types grow, though every depth has a method | 2 | a loop, or a type that does not grow |
| the module's own function, no entry, through `invoke(map, …)`; an own callable struct given to `map` | 2 | the loop; or export it |
| `f = c ? own : abs2; f(x)` | 1 | each call in its branch |
| `ntuple(f, n)` at a length not known | 1 | `ntuple(f, Val(N))`, or the loop |
| `k...` passed on | 1 | the keywords by name |

## E-899: the corpus and the cores

**The corpus, engine on** (`rows-o3`): **299 of 317** pass; 13 expected failures and F6A F6B P1 P2 YK, the same as before (`rows-o0-base`: 255 of 273).
No must-refuse row is accepted but those. Tripwire: 0 hits. The engine's own errors: none.

**The 44 new rows:**

| | Pass | Log |
|---|---|---|
| this stage | **44** | `rows-m2` |
| before | 14; 28 wrong acceptances, 2 false refusals (M35, M40) | `rows-m2-base` |
| the present check (engine off) | 37; 7 expected failures | `rows-m2-off` |

M8, M30, M31 and M44 were refused before too. M44 guards a mistake of this stage's first build: Julia's constant result of the runs that return hid that
every run raises at the caller's constants. The fuzz found it, not the rows.

**The cores** (`cores-c0-base`, `cores-c5`):

| | read | pass | refused | not yet |
|---|---|---|---|---|
| TableCore, before | 21 | 12 | 3 | 6 |
| TableCore, this stage | 21 | 12 | 4 (`describe`, was not yet) | 5 |
| ODECore, before | 128 | 69 | 2 | 57 |
| ODECore, this stage | 154 | **80** | 7 | 67 |

- **No entry that passed is refused** in either (`faultdiff.py`). Both packages were refused before, and are.
- ODECore's 26 new reads are its keyword methods. 11 pass (the callbacks, `ODEFunction`). 5 are refused: `Newton` four times and `ODEFunction` once. `Newton`'s keywords
  are untyped and go into typed fields, so `Newton(; maxiters = "a")` has no method. 10 are not yet (`ODEProblem`, `remake`).

## E-900: the standing test, the probes, the gates

- **The standing test** (`table-t7`): **VERDICT PASS**, 432 cases, 0 wrong acceptances, 0 passes held wrongly.
- **Its fixtures changed.** Many cases called a plain package's method, which the rule now refuses before anything rests on it. Nine plain packages (RPl RPp RQl RQp VPa VGd YPl ZPl KB) now *stand for*
  checked ones: they mark themselves as passed at load (`../ne8b/stands.py`). This is a trick of the test, not a check: those cases test what is kept of a pass, no longer how a plain package is met. One fixture (`VCb`) now calls its callable
  itself instead of giving it to `sum`.
- **`expect.txt`:** seven cases of growing recursions have no answer, since their packages are refused. `hasmethodT` is refused for another reason. The nine lines of finding 424 are gone: it is fixed in `next`.
- **Mutants** (`mutants-m1`, `-m2`): with `:discharged` dropped the table fails on 2 cases, `:known` 42, `:julia` 57, `:lookup` 135. With `:passed` dropped it **passes**: that question no longer decides
  alone, because each method is asked `:discharged` beside it, which contains it. `mutants.sh` now expects this. The other ten kinds were not run.
- **The probes of ne9 and its review** (`*-p5-*`; before: the logs of `../ne9/` and `../ne9-review/`):
  - Wrong acceptances closed: `kw` 6 → **0** (483), `recheck4` 4 → **0** (487). `recheck3` and `recheck5` had none and have none.
  - Left: `sampled` 7, `attack` 6, `more` 3, `recheck` 3, `recheck2` 3, `second` 3, `consts` 4, `raise` 2. Each is in ne9's logs too (450 with 484, 453, 454, 455, 486), but one: `split-kw` (544).
  - Right programs refused: `second` 11, nine of them obligations on its unchecked package `Plain`, by the rule; one `invoke` with keywords; and `lit-closure`, a local function that calls itself, whose callee Julia knows only as `Any`.
    `recheck3` 6: five of 489, by choice, and `u-callable-ok` (488: such a module does not load). `recheck` 2, `recheck2` 2, `attack` 2.
- **The fuzz** (`fuzz-f0-ne10-base`, `fuzz-f2-ne10-tw`): 76375 entries, the same 5 wrong acceptances before and after.
- **Gates** (`gates-g2`): n170, n185, n231, n232 pass. At e5e2a9a n231 and n232 fail (`gates-g1-ne10-base`): every case of n231, 91 cells of n232. `n170`'s allow list (`../ne8b/asks-allowed.txt`) has the new places, each with its reason.

## E-901: the cost

| | before | this stage |
|---|---|---|
| TableCore's precompile with the check (4 runs, `gtab-g1`) | 4.3 to 5.6 s | 4.3 to 4.5 s |
| ODECore's precompile with the check | 14.3 to 14.7 s | **16.3 to 18.2 s** |
| ODECore's image | 4.75 MB | 4.90 MB |
| Warm check, TableCore; ODECore (one run each, `cores-*`) | 65 ms; 1484 ms | 74 ms; 1826 ms |

ODECore has 154 readings in place of 128 (a fifth more); its precompile takes a fifth longer (means 14.6 and 17.5 s). The machine was loaded and shared.

## E-902: the oracles, engine off

`../oracle-runs/ne10-full` (julia 377500eb5a, TraitWorld b67e710, experiments 5425a579; node csp14c09), all nine, read with this stage's `known.txt`:

| | Verdict |
|---|---|
| corpus | 259 of 317, 58 known (51 before this stage; its rows add M12 M16 M17, M40 to M42, and M44, which is T-215's kind) |
| gates | 224 of 225; n75 (289) |
| lib | 25 of 26; `declsigs.jl` (309) |
| suites | 2 known (E-373); TDE passes |
| mbuilds | PASS: four binaries, 0 errors, equal output |
| base, scan | known (304; 301, E-615) |
| record | known (299, 308, T-207, T-208, **T-248**) |
| sagc | PASS |

**`record` first said FAIL, 47 lines nobody had named.** They come from seven of the new rows, M8, M13, M18 and M20 to M23, run under the present check. The library before the stage gives the same 51 lines of
reading (b) on the same corpus (`record-corpus-ne10-base.fails`), and the counts of reading (a) are ne9's (318 and 386). So the rows show it; the stage's code does not cause it. It is recorded as T-248,
with exceptions that name the frames. `known.txt` was changed after the run; the verdicts were read again from its output, the oracle was not run again.

A first run, at 067ac08, was thrown away: two of its three jobs had landed on csp14c08, the node this stage was told not to use. No log kept here is from that node.

## Findings

- **544.** A constant keyword beside a union-typed one is lost: `y = x > 0 ? "a" : 1; kput(r; name = :n, v = y)`. The named tuple's type is not concrete, so Julia keeps no known field. A wrong acceptance (`split-kw`), the pattern of 454.
  It was refused before, for the wrong reason (452).
- **545.** The module's own function given to **another package's** trait argument, `solve(f)` with `f::Callable{Tuple{Int},Int}`, is not yet (`box/dep`), before and after. It is the ordinary way to pass a callback. The trait states the types
  it is called at. Proposal: read the module's function there, at the trait's argument types and against its result.
- **546.** A recursion whose types grow is not yet even where every depth has a method (`grow-used/own`, which raised in strict mode; `grow-unused/own`, which returned). Reading it needs a stand-in at the type where Julia stops.
- **547.** A `Base.@kwdef` struct with typed fields is refused, if its constructor is an entry: the keywords the macro writes are untyped, and `convert` to the field's type has no method for some. True, but the user did not write them.
  Proposal: read such a keyword at its field's type, or let the library's own macro write the types.
- **548.** Where Julia widens a type that names a stand-in to `Opaque{N} where N` (`grow-kw`), `standin_id` raises a `TypeError`. The check catches it, and the entry is not yet; its message names the exception instead of the recursion.

Three deviations of the **present** check, found by the rows (the engine is right on them):
- **T-246.** It reads no `__init__`, no `@ccallable` method, no evaluated expression (M12, M16, M17: wrong acceptances).
- **T-247.** An entry with keywords and written results is refused by rule 5 (M40, M41, M42: false refusals).
- **T-248.** Its record misses frames that the build's verifier names, in seven rows it refuses anyway: what runs when a `Timer`'s function raises (M8, 41 lines), a recursion whose types grow
  (M20 to M23) and a generator that raises (M18), both called settled, and a call keyed apart (M13). Beside T-207.

Not given: T-249, C-241, C-242.

## Rule choices (all mine)

| Choice | The alternative, and why not |
|---|---|
| **The module's own function given to Julia's code passes if it is an entry**, and is not yet otherwise | Refuse all, as before: `map(f, xs)` of an exported function is right code. Read it at the element's type: Julia's code decides those types; the engine would have to read Julia's code |
| **A method of an unchecked package is refused wherever Julia's code runs it**, by `invoke`, by `==` or `show` of its types | Ask only at direct calls: that was 456 |
| **`@invokelatest`, `invoke_in_world`, `eval`, `include`, `invoke` with keywords: not yet, at any types** | Type them where the arguments are concrete: strict mode raises there (489), so a pass would be wrong |
| **A growing recursion: not yet** | Mark the call as used and no more (d6d275b): one of the two right cells then passes rightly, the other raises in strict mode |
| **An untyped keyword takes any value** | Read it at its default's type: the call may state another (483) |
| **`k...`: not yet**; name the keywords | Read it at no keyword only: 483 again |
| **Each keyword is left out in turn, never two at once** | Every subset: 2ⁿ readings. A default that is wrong only when two others are left out is found when its own turn comes, at the others' declared types, which hold their defaults |
| **A keyword call outside the names or types is a missing method** | An obligation: the method raises before its body, so its owner's check cannot answer for it |
| **`__init__` and `@ccallable` methods are entries** | Leave them out: Julia calls them, and nothing else read them |
| **A callable struct kept in a container whose type names it passes** (`push!(Cl[], Cl())`) | Not yet: any struct with a call method would be no data |

## What stays open

- **Calls inside Julia's code that it dispatches at run time**, with no package's code in sight (`map(abs, Any[x])`): accepted, as before (rule 18).
- **Foreign code:** a `ccall` given code is not yet; what other foreign code calls back is not seen.
- **A generator that returns** is run by the check, not read.
- Own code given to `finalizer`, `Task`, `Threads.@spawn`: not yet, with no other way to write it.
- 544 to 548; and of ne9's: 450 with 484, 453, 454, 455.

# ne8: the bounds check's verdict kept in the package's image (open issue 327; E-720 to E-724)

A dependent's obligation on a package loaded from its image is decided as in the session that checked the package.
Before this stage it was always "not yet".

- **julia** `ne5-review` d6bdd51ceb (`wt/ne5r-julia`, read only). No change.
- **TraitWorld** `ne8` (`wt/ne8-tw`, off fcf25c3): `src/bounds.jl`, `src/bounds_workload.jl`; commits 28b8dac, 992071b
  and 13ec341. The probe table, the settings, the costs, the corpus and the cores are at 13ec341 (logs `-r4`). The precompile
  times and the oracles are at 992071b: 13ec341 moves one call in `src/bounds.jl`, which is not compiled in without the
  preference, as the oracles run. Logs `-r1` to `-r3`, `-i1` to `-i3`: earlier heads, named in their headers.
- **experiments** `ne8` (`wt/ne8-exp`, off `main`): this directory and `../oracle-runs/ne8-q1`, `ne8-full`.
- **The setting:** `common.sh`. `SETTING=on` (the default) stacks `prefs-on/`, which compiles the engine in and makes it
  the engine of every module's end. `SETTING=off` is the library as users get it.

## How to run

From the workspace's root, each through `tools-local/onnode.sh -c 4 -m 24G --` (`arms.sh`: `-c 8 -m 40G`):

```
bash wt/ne8-exp/implementation/ne8/arms.sh <label>             # E-720, E-721, E-722: every arm of the probe table, the settings, the costs
bash wt/ne8-exp/implementation/ne8/probe.sh <label> [cases…]   # one arm; FROM=source: the checking session; LIB, DEPOT, SETTING: another arm
bash wt/ne8-exp/implementation/ne8/iso.sh <label>              # the extension and submodule cases, before and after
python3 table.py <label>                                       # the table, from the arms' logs
bash wt/ne8-exp/implementation/ne8/rows.sh <label>             # E-723: the corpus under the engine
bash wt/ne8-exp/implementation/ne8/cores.sh <label>            # E-723: TableCore and ODECore
bash wt/ne8-exp/implementation/ne8/gtab.sh <label>             # E-724: precompile times, ne7 and ne8 alternating
LIB=wt/ne7-tw DEPOT=<absolute path> bash wt/ne8-exp/implementation/ne8/gatesctl.sh <label> <gate>…   # a gate on another library
LIB=wt/ne8-tw DEPOT=wt/ne8-depot-oracles wt/ne8-exp/tools/oracles/oracles.sh wt/ne5r-julia ne8-full   # DEPOT relative
```

`pkgs/`: the probe packages; each says at its top what it is for. `ended.jl <package>`: which part of a kept verdict does
not hold in a process.

## What is kept, and when it holds

A checked package's root module keeps one object in its image (`__tw_bounds_check__`): whether the check passed and, per
entry, what the verdict rests on. A check is a function of what it reads:

| Kept per entry | What ends it |
|---|---|
| **The method table** at each call the entry's code makes: the lookup at the call's generalization, with the methods it found, their coverage and the ambiguity (limit 60) | a method added, replaced or deleted that changes this answer |
| **Julia's own results** the check read: the code instance, where an image holds it; for one inferred in the checking process, its edges, each as a lookup | Julia ends the code instance (`max_world`), or an edge's lookup answers differently |
| **The globals** named by the source of the methods read, but Julia's own | the binding was replaced |
| **Other packages' passes** it left an obligation to | that package's pass does not hold |
| The methods read and the number of residuals | nothing: they are the answer (`READ`, `RESIDUALS`) |

**The rule: a kept verdict holds in a world where each of these answers as it did.**

- It is asked where a check starts (`take_kept!`), never at a load, and in the world the check reads: after
  `TW._build_base()`, which at a session's first check adds methods to Base and ends some of Julia's code (finding 385). The packages are taken in load order, so a package's
  own dependencies are decided before it.
- An entry whose verdict does not hold is checked again there, by the same check. Until then nothing of the package is
  passed. If it passes, the package's pass stands; if not, the package is refused and the fault says why.
- A package whose check refused it is kept as refused. A package with nothing kept is "not yet": never checked, or
  checked with a control of the measurements on (`FTA2_CONTROL`).
- An entry that rests on something the check cannot name (`sure = false`) never holds, so it is always checked again.
  No probe met one.
- A dependency that changed or resolves to another version makes the image stale by Julia's own rule: the package is
  compiled and checked again. An image the present check wrote is not loaded by a library with the engine: the preference
  keys the library's image, and through it every dependent's.

Why not a code instance with edges that Julia validates at each load: every load would pay for it, Julia's validation has
no lookup in the engine's `could` mode, and a refusal could not say why.

### Constants (380, 355): what this form can carry

A later stage will type another owner's call at the constants its caller knows. Such a result also rests on the edges
behind it, which can be more than those at the call's types: at the types Julia may find too many methods, infer none and
keep no edge, where at the constant one method answers.

- **The form can carry them.** An entry's lists hold lookups, code instances and globals of any origin, and
  `code_rests!` already walks a list of edges in Julia's own form.
- **What has to change, about 20 lines:**
  - the constant's inference gives its edges with its result (in the trial `constall`, `const_result` drops them; they are
    the finished frame's `edges`);
  - a record row (`CallRow`) names that result, since a row holds only the call's types and `keep_entry!` finds Julia's
    result by them (`JRT`);
  - `code_rests!` takes an edge list as well as a code instance, and `keep_entry!` gives it the row's.
- **Until then such an entry must be kept as not sure** (`sure = false`: always checked again). Without either, a kept
  verdict would be accepted that the session refuses.
- **The cases are ready:** `constcall`, `constbad` (packages KB, KCst). The engine refuses KCst today, so both print nothing under it
  (the present check accepts the first and refuses the second).
- **Today there is no gap:** the engine passes no constant into another owner's method, so its result is the one at the
  types. Probed in six forms (`constdbg.jl`, `logs/constdbg-i1.log`: Julia types five of them `Int` at the constant only,
  and the engine refuses those five). A call Julia evaluates is evaluated only where its effects are proven at the types.
  A method that asserts its effects (`@assume_effects`) is outside this, as it is outside Julia's own edges.

## Results, 2026-12-22

Compute nodes csp14c01 to csp14c04, QoS standby. Each log's header names its node, load, julia and TraitWorld.

### E-720: the probe table

Small packages precompiled, then each case in a fresh process. `logs/probe-{image,source,before,present,presentsource}-r4.log`
(`python3 table.py r4`). fcf25c3 in the checking session, for the cases marked i: `logs/probe-beforesource-i1.log`.

- **Image**: the packages from their images. **Session**: the packages checked in the case's own process.
- "n again": entries of loaded packages checked again. "-": a package the case needs was refused, or the arm was not run.
- **Before** (fcf25c3), from the image: every obligation on a loaded package is refused, "not yet"; so the packages KD,
  KC2, KDEq and KDType, which depend on a checked package, cannot be precompiled.

| Case | Image | Session | Present check, image |
|---|---|---|---|
| **The verdict holds** | | | |
| `pass`, `unrelated`, `residual` | accepted | accepted | accepted |
| `twolevel` (KD's pass rests on KP's), `member` | accepted | accepted | accepted |
| `conone`, `bindnone` | accepted | accepted | - |
| `kdeq`, `kdtype` (a package that takes the image's verdict while it is precompiled) | loads | loads | loads |
| `ext`, `extnone` (KE's own method, with and without its extension) | accepted | accepted | accepted |
| `extfine` (i: a passing extension's method) | accepted | accepted | accepted |
| `editfine` (an edit in the package's own image, which passes) | accepted | accepted | accepted |
| `forward` (globals named before their definition) | accepted | accepted | - |
| `basedefs` (an entry on the printing of a `Vector`, at a process's first and second check) | accepted | accepted | accepted |
| **A later method, and the entry still passes** | | | |
| `sessfine` (by the session), `pkgfine`, `hash`, `resfine` (by another package) | accepted, 1 again | accepted | accepted |
| **A later method breaks an entry** | | | |
| `sessbad`, `sessbadinc`, `sesskind`, `redefine`, `delete`, `twice` after the method | refused, 1 again | refused | accepted |
| `pkgbad`, `hashbad`, `resbad` (another package's method) | refused, 2 again | refused | accepted |
| `deep` (inside Julia's own `isperm`) | refused, 1 again | refused | accepted |
| `deepfirst`, `cofirst` (the method's package loaded before the checked one) | refused, 1 again | - (the package is refused at its load) | accepted; - |
| `colast`; `twobad` (KD's pass ends with KP's) | refused, 1 again; 3 again | refused | -; accepted |
| **What no pass covers** | | | |
| `never` (never checked) | not yet | not yet | accepted |
| `failed` (refused in warn mode), `edit` (an edit in the image broke it) | refused | refused | accepted |
| `hidden` (a method no entry reaches), `own` (a later method of the entry's function) | refused | refused | accepted |
| `extmeth`, `extarg`, `extargbad` (i: methods of a refused extension) | refused | refused | accepted; accepted; refused |
| `kdhid`, `kdpir` (packages that must not load) | refused | refused | loads; refused |
| **A replaced constant** | | | |
| `constant`, `binding` | refused, 1 and 2 again | **accepted** (finding 370) | accepted; - |
| **Two checked submodules in one package** | | | |
| `twosubb` (i: the second) | accepted | accepted | accepted |
| `twosuba` (i: the first) | refused | refused (finding 374) | accepted |

- **No case is accepted from the image that the session refuses.** Two are stricter from the image, the replaced constants.
- The present check accepts nearly everything after a load. Of the cases a later method breaks, it refuses five in the
  checking session (`sessbad`, `sesskind`, `pkgbad`, `constbad`, `twice` after the method; `probe-presentsource-r4.log`),
  and of those only `constbad` from the image. Not this stage's.

### E-721: images written under another setting

`logs/settings-r4.log`.

| The image was written | In a process with the engine on |
|---|---|
| with `FTA2_CONTROL=library` | nothing is kept; the obligation is "not yet" |
| by the present check (engine off) | not loaded: the package is compiled and checked again, then accepted. The image of the engine-off run holds no mark, so **where the preference is not set the image is as before** |
| before a dependency's source changed | stale; compiled and checked again; refused |

Not run: a dependency resolved to another version. Julia treats it as the changed source (its own staleness check).

### E-722: the cost of keeping

Neither core passes as a whole, so neither keeps anything today. Measured over the entries that pass.

| | ODECore, 66 entries | TableCore, 10 entries |
|---|---|---|
| kept: lookups, code instances, globals | 92, 19, 57 | 148, 105, 34 |
| the check alone, then the check that keeps, warm (`logs/keepcost-r4.log`) | 40.0 ms, 43.4 ms | 6.9 ms, 7.9 ms |
| the first check that keeps, while an image is written (`logs/keepsize-r4.log`) | 40 ms, with it 131 to 133 ms | |
| the image | 231,448 bytes, with it 362,776 | |
| the package's load, 5 alternating runs | 1.9 to 2.1 ms, with it 2.1 to 2.5 ms | |
| asking whether it holds, in a new process at the first check | 13.7 to 15.0 ms, then 0.25 to 0.33 ms | |

- The library's own image with the engine compiled in: 23.60 MB, now 24.60 MB (`logs/libimage-r2.log`). Its load was not
  measured. Without the preference the source is not compiled in.
- `keepcost.jl` reports 3 of TableCore's entries ended in the process that kept them. The cause is
  Julia's test of a binding, true for one named before its definition in this process. From an image the test answers no
  (case `forward`: nothing checked again).

### E-723: the corpus and the cores

- **Corpus** (`logs/rows-r4.log`): 198 of 206 rows pass, 3 expected failures, FAIL F6A F6B P1 P2 YK; refused for the
  engine's own reason 126, by rule 10 at a not-yet result 12, only as not yet 6. Each row's line equals ne7's
  (`../ne7/logs/rows-f1.log`): no must-refuse row is accepted that was refused. Tripwire: 0 hits.
- **Cores** (`logs/cores-r4.log`): TableCore 10 pass, 4 refused, 7 not yet; ODECore 66, 2, 60. The same as ne7, entry by
  entry. Tripwire: 0 hits.

### E-724: the precompile time

`logs/gtab-r2.log`, ne7 and ne8 alternating, with the check, three runs each (nodes loaded; r1 agrees).

| | ne7 (fcf25c3) | ne8 (992071b) |
|---|---|---|
| TableCore | 4.0, 4.1, 4.1 s | 3.9, 4.3, 4.1 s |
| ODECore | 14.8, 14.8, 14.4 s | 15.0, 14.7, 14.4 s |

No difference beyond the runs' own spread. (ne7's README has 4.5 s and 15.6 s; `gtab-r1.log`: 4.4 to 4.7 s and 15.3 to
15.7 s for both.)

### The oracles

Two runs on `wt/ne5r-julia` (d6bdd51ceb), the library at 992071b, engine off as users get it:
`../oracle-runs/ne8-q1` (`--quick`) and `../oracle-runs/ne8-full` (the full matrix, 957 s).

| Oracle | Verdict (full) |
|---|---|
| corpus | known: 189 of 206, 17 expected failures of a deviation row |
| gates | **173 pass, 7 fail**: n75 (known, open issue 289) and n136 to n141, below |
| lib | 25 of 26 files, 1 known (309) |
| suites | known (E-373); the ODE port's suite passes |
| mbuilds | pass: 4 builds, 0 errors, equal output |
| base, scan, record | known only |
| sagc | skipped: no C file differs |

- **n136 to n141 fail without this stage too.** They are stage w336's gates, in `main` of the experiments, and this julia
  tree does not hold w336's change. Control: the same six gates, the same julia, the library of ne7 (fcf25c3): all six
  fail with the same errors (`gatesctl.sh`, `logs/gatesctl-ne7.log`). They say nothing about this stage; a run on a julia
  with w336 belongs to the merge.

## Findings

- **370. In a session, a replaced constant ends no pass.** `@eval KP const STEP = "a step"` after KP's check: a dependent's
  obligation is still accepted in the checking session. From the image it is refused. The rule: Julia keeps no edge from a
  method to a constant it names, and the session's edit path follows methods only. Probed (`constant`, `binding`). It is
  the present state of the edit path (as before this stage), and it stands.
- **371. A residual's declared function is an ordinary obligation under the engine.** "Not yet" for a declared function
  whose package has residuals (the present check's trust mark) is never reached for a package the engine checked. Session
  and image agree (`residual`). The number of residuals is carried in the image all the same.
- **372. Rule 19's second net gets no residuals from the engine.** Only the present check records `__tw_residuals__`.
  Reasoned, from the source; not probed.
- **373. An obligation at a third package's method was discharged without that package's pass.** A method of a refused
  extension, itself passing, was accepted (`extarg`, fcf25c3 in the session: `logs/probe-beforesource-i1.log`). Fixed in
  this stage: `discharged` asks for the pass of the method's own package too.
- **374. A package with two checked submodules keeps the last one's verdict only.** An obligation on the first submodule's
  entry is refused, though it passed (`twosuba`), in the session and from the image, before and after. A false refusal,
  never a pass: the verdict is recorded per root module and replaced. Not fixed here.
- **384, met by none of these probes.** A load of an image that a checking process wrote can crash in a later inference
  (another stage's finding, in julia's runtime). No probe here crashed.
- **T-180 stands for the definition itself.** A later method that breaks a loaded package's entry is not refused or
  reported when it is defined. Its effect on a dependent's obligation is closed: the next check sees it. Closing the rest
  needs the edit path's reach kept too, which is more than a little code.
- **Tool defect: `oracles.sh` misreads an absolute `DEPOT`.** Its line `DEP=$R/${DEPOT:-…}` puts the workspace's root
  before it, so the depot lands in `<workspace>/<absolute path>`; `LIB` takes both forms. The run `ne8-q1` was started that
  way. Its library was read from `wt/ne8-tw` at 992071b, as recorded, so its verdicts stand; the stray depot is deleted.
  No stage for it. Until it is fixed: give `DEPOT` relative to the workspace.

## Rule choices

Mine, each where users see it (with the engine on):

1. **An ended entry is checked again at the dependent's check**, not left "not yet". Another package's harmless method
   (its own `hash`) would otherwise block every dependent. Cost: the entries checked again, in each process.
2. **A loaded package that is refused says so, with the reason**: "its image's pass does not hold with the methods loaded
   since, and checked again it is refused: …".
3. **The pass is the package's.** One entry refused when checked again ends the whole package's pass, as at its own check
   (`sessbadinc`).
4. **A replaced constant ends a kept pass.** Stricter than the session (finding 370).
5. **A method of a third package needs that package's pass** (finding 373).

## Probed, reasoned, not run

- **Probed:** every row of the table, the three settings, the corpus, the cores.
- **Reasoned only:** that Julia ends a code instance of an image whenever something it rests on changes (its own
  guarantee; `deep` and `hash` are instances); that the forms of an edge read by `code_rests!` are all there are (they are
  those `verify_method` reads); finding 372.
- **Reasoned only, too:** that asking before `TW._build_base()` could give another answer than after it. `basedefs` gives
  the same answer at both checks, and did before 13ec341 (`logs/probe-image-i3.log`); the order follows from the rule.
- **Not run:** a dependency in another version; gate n36 with the engine on; a package of a real size that passes as a
  whole (none exists: ODECore's passing entries stand in).

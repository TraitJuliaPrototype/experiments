# E-1021, stage ux2: the demonstration session again, on the merged code

Written before the first run.

**The question:** where does the session of [the plan](../../../writeup/plans/2026-12-24-one-session.md) (a CSV file to a binary, all nine steps) stand against its criteria ("What decides") on the merged heads, and what does a new user meet on the way? The stage measures and reports. It repairs nothing.

**Build:** julia `next` f8d7124bbc (`wt/tjoin-julia`), TraitWorld eee5c84, TraitCSV 6e96d88, TraitTables 1167d9a, TraitMakie 54c8492, TraitDifferentialEquations aecc5dc (`wt/tjoin-root`), as `writeup/state.md` §1 has them. The product setting; the session store off (`JULIA_SESSION_STORE=0`), as `../opt/probe/demo.sh` runs it.

**Baselines:** plain Julia v1.13.2 (`julia-vanilla`, `wt/ux1-depot-plain`) and Python (`wt/ux1-pyenv`), by `ux1`'s session files, on the same node by turns with ours. Beside them `ux1`'s own numbers (julia 62d9fc68ef, E-971).

**Criteria** (the plan's, unchanged):

| # | Criterion |
|---|---|
| C1 | No line that is there only for the check or the build; where one is needed it is counted and named. The schema is stated once |
| C2 | The first step (load, table) within 2 s from the start of Julia; each later step within 1 s; beside plain Julia and Python |
| C3 | Step 6: nothing but the changed function and its callers is compiled again |
| C4 | Step 7: the binary builds the first time, from the code that ran in the session, with 0 errors, or the refusal names the user's line and what to write. Within 60 s |
| C5 | Step 8: the same output as the session's; below 20 MB; starts in 0.1 s; a wrong schema and a missing file each end with one readable line that names the column or the file, and a non-zero exit |
| C6 | No warning or trace that a user could not act on, in the whole session |

Step 9 (the small, fast binary by the full build, a heavier simulation) has no number of its own in the table; E-983 is beside it.

**What is run**

1. `sessions/` and `times.sh`: `../sch/sessions/target.jl` at a real prompt (`../sch/prompt.py`), one run not counted and five, plain and Python by turns; then one traced run.
2. `written.sh`: the same session as a user would write it today, without the lines that later stages made needless (`nothing` at the end of a right-hand side, the handler in `main`); this judges C1.
3. `nine.sh`: the session followed by step 9, and the binaries.
4. `frictions.sh`: `ux1`'s first attempt and habits sessions again, and what finding 1200 changes for values a user can make.

## Results (2027-01-01)

Node csp14c04 (the timed runs), load 45 to 55 of the others; 8 cores for the timed job. The head is `logs/times.log`'s.

### 1. The criteria

| # | Criterion | Result | Number here | `ux1`'s | Log |
|---|---|---|---|---|---|
| C1 | no line only for the check or the build; schema stated once | **met**, by the session as written today | 0 such lines; `struct Visit` once. The committed `target.jl` still has 15 needless ones (the handler in `main`, two `nothing`) | missed: about 20 of 77 lines; schema twice | `logs/written.log` |
| C2 | first step within 2 s, later steps within 1 s | **met**; 1 run of 5 was over 2 s | start, `using`, load and table: 1.71 s median (1.60 to 2.18). Slowest later step 0.46 s (the fits) | 1.22 s on a repeat, 2.1 to 2.3 s in the timed sessions; 0.74 s | `logs/times.log`, `times-runs.tsv` |
| C3 | step 6 compiles only the changed function and its callers | **met** | 4 instances, 156 ms: `simulate`, the library's wrapper of `decay!`, two broadcast helpers of the new formula. Plot again, more bins: 0 | 4 | `logs/session.trace`, `trace.py` |
| C4 | binary builds first time, 0 errors, within 60 s | **met** | 47.4 s (47.3 to 47.6); 45 to 51 s in other jobs. The check of `main` alone 5.2 s | 39.7 s, after three refused attempts (`sch`: 35.1 s) | `logs/times.log`, `split.log` |
| C5 | same output; below 20 MB; starts in 0.1 s; one readable line for a wrong schema and a missing file | **met**, without a handler in `main` | text and both PNG files byte-equal on three files; 10.4 MB; 0.059 s to a missing file, 0.094 s for a whole run; one line each, exit 1 | output and size met; the errors only with 14 more lines | `logs/nine.log`, `written.log` |
| C6 | no warning or trace a user could not act on | **met as worded** | no warning, no trace. The build prints three `Info` lines, of which two leave nothing to do (§4) | missed: three refusals of 51 to 177 lines, 8,017 characters of a solution | `logs/session.log` |

No criterion of the table is missed on the session's own path. One thing off that path is worse than before today's merge: §4, the first row.

### 2. Per input (median of 5, seconds; compiled instances from the traced run)

| Input | Ours | compiled | plain Julia | Python | `ux1` |
|---|---|---|---|---|---|
| start | 0.38 | 0 | 0.55 | 0.06 | 0.47 |
| `using` | 1.22 | 28 | 6.37 | 1.31 | 1.69 |
| load, to look | 0.11 | 21 | 4.42 | 0.01 | 0.11 |
| schema printed, stated, load | 0.06, 0.02, 0.02 | 10 | | | |
| `describe`, `dropmissing` | 0.15, 0.05 | 6 | 1.09 | 0.00 | 0.20 |
| histogram, save | 0.02, 0.04 | 4 | 9.47 | 0.06 | 0.10 |
| the fits | 0.45 | 19 | 1.63 | 0.01 | 0.65 |
| solve | 0.11 | 3 | 1.17 | 0.00 | 0.74 |
| data and solution | 0.12 | 2 | 5.07 | 0.05 | 0.12 |
| solve again | 0.15 | 4 | 0.11 | 0.00 | 0.16 |
| plot again, more bins | 0.02, 0.01 | 0 | 0.07, 0.04 | 0.04, 0.05 | 0.01 |
| the workflow as one function | 0.19 | 17 | 0.37 | 0.10 | 0.21 |
| the binary | 47.4 | 146 (the check) | refused: 1,082 errors after 24 s | none | 39.7 |
| binary on the second file | 0.21 | 4 | | | |
| the session on the second file | 0.02 | 0 | 0.53 | 0.10 | 0.03 |
| the inputs that plain Julia has too, and ours for the schema and `dropmissing` | 3.03 | | 31.1 | 1.78 | 5.0 / 30.3 / 1.2 |

The nodes and loads differ from `ux1`'s, so a difference of a few tenths to it says little.

### 3. Step 9 (`logs/nine.log`; five runs each by turns, 20,000 draws)

| | The draws | Whole run | Size | Built in |
|---|---|---|---|---|
| quick binary | 216 to 238 ms | 1.25 to 1.39 s | script and 6.2 MB | 13 to 14 s (no prepared image yet) |
| small binary (full build) | 84 to 86 ms | 0.14 to 0.18 s | 9.8 MB | 48 s |
| small, `compiled_for(decay!)` | 83 to 84 ms | 0.14 to 0.16 s | 9.7 MB | 52 s |

In the session 5,000 draws take 52 ms, with `compiled_for` 30 ms (E-983: 63 and 30 ms; its small binary 74 ms, 0.14 s). No baseline was run for step 9.

`bundle = true` at the prompt: 84 MB (`bin`: 84 MB). It runs in `../bin/alone.sh`'s namespace with the session's text (`logs/bundle.log`).

### 4. Frictions, the worst first

| What | Message | Since `ux1` |
|---|---|---|
| Two problems that differ in the type of their parameters give a `Vector{Any}`, and a `main` that solves them is refused; the base before `tjoin` takes it (`logs/joins.log`) | "`[… for …]` reaches code whose types are not known … → the value is made inside the library, so no type written here reaches it: do this step from values whose types are known, or tell the library's owner". What helps, `ODEProblem[…]`, is not said | **new today** |
| A script file that plots at top level and calls `make_executable` fails (`logs/bundle.log`) | "could not load symbol \"cairo_image_surface_create\": … undefined symbol" | not tried by `ux1` |
| A program that reads a table without its schema is refused | "`t.group` is a `Column`, known only by its trait", then "not refused: 34 without a method in other code (`nomethods_elsewhere`), 6 dispatched in a session only (`session_sites`)". It does not say `TraitCSV.read(path, Visit)` | 735, in part |
| `lines(sol)` | `MethodError: no method matching add_lines!(::Axis, ::ODESolution…)`, with a hint to `@implement Positions ODESolution{…}` | 743, 746: still |
| A scalar `ODEProblem(f, 2.0, …)` | `MethodError` with a list of candidates of several hundred characters a line | 746: still |
| A filter on `ismissing` keeps the cells `Option`; `mean` and `log.` of a column with gaps raise | "An `Option` may be missing, so only `==`, … Take the value out: `x[]`, `coalesce(x, d)`, `skipmissing(v)`; or `map(f, x)`." (says what to do) | 736: still; `dropmissing` is the way |
| `vcat(d.conc, t.conc)`, `[t.conc[1], 1.0]` are `Any` | none | with `opt`; the same before `tjoin` |
| Installing the packages prints lines a user cannot act on (`logs/setup.log`) | "fully typed, given 24 assumptions"; "fully typed, given 3 calls read from Julia's code, 1 of them with no method at some type" | new |
| The build prints | "main(::Vector{String}) is fully typed, given 3 calls read from Julia's code (`fully_typed` lists them)"; "the build replays the 9 definitions of the session that main depends on; 15 other statements are not replayed"; "decay runs only with this Julia … `bundle = true` writes a directory that runs without them" (the last says what to do) | the third is new, wanted |
| `?TraitCSV.read` | "Warning: The following bindings may be internal; they may change or be removed" | not seen by us before |
| The bundled program without a `HOME` | 14 to 68 "Fontconfig error: No writable cache directories" (57 to 273 lines on stderr); "WARNING: failed to select UTF-8 encoding, using ASCII" | new; none with a `HOME` |
| `make_executable` needs `using TraitWorld` | "`make_executable` not defined … Hint: a global variable of this name also exists in TraitWorld." | 747: still; no page of `intro/` goes from a file to a binary |

**Gone since `ux1`:** the dump of an uncaught error's fields (737: one line now, and `sprint(showerror, e)` builds); `@error` silent in a binary (738); `map` with `cov` refused (739: builds; that binary was not run); `nothing` at the end of a right-hand side (740); refusals of 177 lines, a misspelt name called "not constant" (742: "`raed` is not defined in `TraitCSV`"); the hint for a histogram of gaps (743: it names `dropmissing`); a figure, a summary and a solution printed as their fields (744); `t.conc`, `dropmissing`, `sol[i, :]`, `length(sol)`, `saveat` (746).

### 5. Finding 1200 (`vcat`, `map` over members give `Any`)

The session's own values have the same element types on the build and on its base (`logs/element-types.log`, 39 expressions; base `wt/opt-julia`, a7867d742d). One differs: the vector of two `ODEProblem`s above. It is not what 1200 says. Neither problem is joined through a trait: the two are one struct. `logs/joins.log`, reduced (`join-min.jl`): `struct W{P, X<:Marked}` with `M` a member by `@implement`; `typejoin(W{Int, M}, W{Float64, M})` is `Any`, on the base `W{P, M} where P`. By reading, not shown: the wrapper's bound is asked of the declared supertypes only, so `W{P, M} where P` is rejected.

### 6. How to run, and what this does not show

On a node, from this directory: `setup.sh` (package images), `times.sh`, `written.sh`, `nine.sh`, `bundle.sh`, `split.sh`, `frictions.sh`, `eltypes.sh`, `two-models.sh`, `join.sh`. Scratch and depots: `/p/tmp/$USER/tw/ux2/`.

- The inputs are typed by a script; reading and thinking are not timed.
- `using` once took 2.5 s in a first session: `Statistics` is not in the project, so one extension was compiled then. The timed rounds are after it.
- Why the build takes 47 s against `sch`'s 35 s is not known. The nodes differ; the load does not explain it (51 s at load 13).
- `two-models*.jl` ran the session's check (`fully_typed`), not a build.
- The other habits of `ux1` that print nothing new are in `logs/habits.log`, `habits2.log`, `variants.log`, `attempt-1.log`.

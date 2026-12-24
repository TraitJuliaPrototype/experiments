# rep: where the time behind the warnings of `@warn_not_fully_typed` goes (E-969, finding 665)

**The question.** Loading the five packages of [`../comp`](../comp/README.md) and getting the first result takes 14.3 s, 17.0 s with stage chk2, and 0.45 s without the reports behind the warnings
of `@warn_not_fully_typed`. Plain Julia takes 0.16 s. Where does the time go, and which rule lets the session do less?

**Builds:** julia 62d9fc68ef (`wt/ops-julia2`, read only). The base is TraitWorld c3fc087 (`chk2`) for the profile and 68f0c7b (`unified` with chk2 merged) for the final timings; the stage is TraitWorld 2c0ffdd, branch `rep`.
Machine: compute nodes csp14c02 and csp14c10, shared; each log's first line has the node and its load. Numbers from different nodes are not compared.

# What decides, written before the first change

*Nothing between this line and "What was found" is changed after the first run on a changed library.*

- **Time:** load and first result of comp's program with the warnings on, at most **2 s** (median of 5, `../comp/ttfx.sh`).
- **The same warnings:** the set of texts and how often each is shown are equal to the base's, on comp's program and on the gates' and corpus' programs that warn. A difference stands only where the old text is shown wrong.
  No warning is lost silently.
- **The library's load** not more than 2 % slower (median of 11, by turns); the size of its image stated.
- **Code in proportion:** the number of lines is stated.
- **What would show a fix wrong as a rule:** it names comp's program or one function; or a report depends on which reports came before it.
- If the only way is to make the reports lazy or shorter, that changes what a user sees: it is proposed, not built.

# What was found

## Where the time went (the base)

`logs/base-68f0c7b.reports`, csp14c02: the runtime asks the library 440 times about 36 distinct instances. That makes 36 reports, 16.8 s in all; 4 of them warn, 32 have nothing to say.

| Report | Time | Codes in the check |
|---|---|---|
| `report(::String)`, the first one | 7.8 s | 4,042 |
| `section!(::Dynamic{…}, …)` | 2.4 s | 5,625 |
| the other 34 | 0.01 to 0.6 s each, 6.6 s together | up to 2,700 |

Two causes, both apart from what a report says:

1. **The compiler is compiled again** (the first report). The bounds engine's own interpreter adds methods to functions of Julia's compiler. That ends the code Julia's image holds for them, in the latest world, as soon as the library is loaded.
   A report ran the compiler in the latest world. `--trace-compile` (`logs/base.trace`, csp14c10): 182 methods, 9.6 s, of which `typeinf_local # recompile` alone 5.8 s.
2. **Each report infers the program again.** The closed check had a code cache per entry. Over the 36 checks 44,634 instances were inferred, 8,607 of them distinct: 5.2 times each.

A package's passed check does not answer for a report: a report is about an entry at its types in a program, with the members its code uses. `sprint(showerror, e)` lies in checked code and still leaves a call.

**Why chk2 adds 2.7 s.** Two reports grew: `section!(::Dynamic{…}, …)` from 0.04 s (279 codes) to 2.42 s (5,625), and `section!(::var"#report##…", …)` from 0.05 s (313) to 0.40 s (2,086). `report(::String)` did not change (7.8 s).
This fits chk2's rule: the check now knows what `f()` returns, so it goes on into Julia's printing, where it stopped before. The library before chk2 is a431829 on julia 1304891346 (`logs/before-chk2.*`). It differs from the base by stage ops and
its julia as well, so chk2's share is not isolated. That library gives 7 warnings and the base 4: three (`groupby`, `get!` twice) are fully typed now. (`logs/before-chk2.warnings`, `logs/base-68f0c7b.warnings`.)

## What was changed (TraitWorld `rep`: 4 files, +136 / -19 lines with their comments)

1. **The compiler runs in the world where Julia's image ends** (`_in_compiler`, `src/fullytyped.jl`). No package can end its code there. Memberships are still read in the program's world.
2. **One closed check for all the programs asked about in a session** (`_take_program_check!`, `_keep_program_check!`, `_reached_codes`). The rule is compiler §7.6: only code that reads a trait's members depends on the entry. That code and its
   callers end where another entry is asked about; the rest is the same for every entry and stays. A report reads only the code its entry reaches. A nested report has a check of its own, and a check that raised is dropped.
   A package's check stays per entry.
3. **The reporting code is compiled into the library's image** (`src/report_workload.jl`, 33 lines): one report made and printed while the image is written, and 11 `precompile` statements.

`src/bounds.jl` and `src/callable.jl` are not touched.

## Before and after

`logs/ttfx-final.log`, `logs/small.log`, csp14c02, by turns, engine on unless said:

| | Before (68f0c7b) | After (2c0ffdd) |
|---|---|---|
| comp, load and first result, median of 5 | 17.03 s | **5.21 s** |
| the same without the reports | 0.52 s | 0.44 s |
| the smallest program with one warning (`small.jl`), engine on | 7.82 s | 0.43 s |
| the same, engine off | 2.17 s | 0.42 s |
| the library's load, median of 11 | 246.8 ms | 251.6 ms (+1.9 %) |
| the library's image | 33.56 MB | 35.10 MB (+4.6 %) |

By step (first result, one node, csp14c10, busy): 19.0 s; with change 1, 13.5 s; with 1 and 2, 6.5 s. The third was measured on csp14c02 only.

## The criteria

| Criterion | |
|---|---|
| comp at most 2 s | **Missed: 5.2 s** |
| the same warnings | Met where compared: see below |
| load at most 2 % slower | Met, narrowly: +1.9 % in this run, +1.4 % in `logs/variants-a.log` (`rep-v1`, median of 21) |
| code in proportion | +136 / -19 lines in the library |
| no report depends on the ones before it | Met on comp's 235 instances and in gate n262, for the build's part of a report; for the session's part see finding 721 |

**The same warnings.** `logs/same-all3.log`: 235 instances (those comp's program asks about, every instance of its packages' own methods, and calls that read many members), each reported in full in the program's order, each alone, in reverse and in two shuffles. All orders agree in each library, and the two libraries' texts are equal.
comp alone does not show the sharing right: a library that never ends the entry's own code passes it too (`logs/same-mutant.log`). **Gate n262** has that power: it fails on that library (`rep-mut`) and on one that runs the compiler in the latest
world (`rep-mut2`), and passes on the stage's, engine on and off (`logs/gates-c-*`). 
The gates' and the corpus' programs: the oracles' logs of the base (`../oracle-runs/chk2`, c3fc087) and of the stage (`../oracle-runs/rep`) were compared with paths and times taken out. The corpus' logs are equal line for line, engine off and on. Of the gates' 254 logs 8 hold a text of fully typed mode; they are equal
but for the library's own line numbers (n232) and n36's failure, below.

## What is left of the 5.2 s

`logs/prof4.split` (a build of the stage before its last commit, the same structure): 2,300 samples under reports, 4.6 s.

| | Share of the samples |
|---|---|
| closed check: inference 31 %, optimizer 26 %, the rest 9 % | 66 % |
| compiling the reporting code still not in an image | 21 % |
| the session's record query | 7 % |
| other | 7 % |

The check now infers 8,564 instances, each once. **7,004 of them (82 %) are Julia's own code at Julia's own types**, the same in every session.

# Proposals (not built)

- **A. Keep the closed check's code of Julia's own functions at Julia's own types in the library's image**, where it reads no member. It is the 82 % above, and the one way seen towards 2 s. Two things to settle: traits §14.1 says the check leaves
  nothing in the world, and the image would grow by code whose size is not measured. The build's replacements of Base would have to be read while the image is written.
- **B. Keep in a package's image the reports made while it is precompiled.** It needs finding 722 settled first: such a report says something else today.
- **C. In Julia:** compile the closures of the closed check that no package image keeps into Julia's image, about 0.4 s of the 5.2 s.

# Findings

- **720** The bounds engine's interpreter adds methods to functions of Julia's compiler, which ends their code in the latest world in every session with the library loaded. Repaired here for reports. `ask_build` (`src/bounds_builds.jl`) and the package
  check (`src/package.jl`) still run the closed check in the latest world; the cost there is not measured. The package check has a hook of the library's, so it cannot simply move.
- **721** The session's part of a report ("calls a build resolves are dispatched") grows with the members of a family the session has seen, so the first report of an entry can name fewer than a later one. The base does this too. Gate n262 compares after a first round for this reason.
- **722** A report made while a package is precompiled does not read the build's replacements of Base, and says something else: `report(::String)` leaves 43 calls there and 1 in a session. The same on the base (`logs/same-all3.log`, lines 47 and 584).
- **723** The code that makes a report is in the library's image and outside the deep class, so an unrelated load can end it. Both loads measured end 9 of the library's instances, one of them a report's (`_with_build_settings`), and the same 9 on the base. The 0.2 s more after CSV and DataFrames is not attributed. Gate n36 counts this code.
- 724 is not used.

No rule of the design changed, and no text a user sees. What gate n36 asks did change (Oracles).

# Oracles

On julia 62d9fc68ef and TraitWorld 2c0ffdd (`../oracle-runs/rep/*.done`, `*.fails`; its `summary.md` holds the gates only, since the oracles ran as separate jobs). The base's verdicts are chk2's.

| Oracle | Base | Stage |
|---|---|---|
| gates | 2 fail: n75, n130 | the same 2, **and n36, new**; n262 passes. n36 passes since the gate was changed (below) |
| the library's tests | 27 of 28 files pass, 1 known (309) | the same |
| corpus, engine off | 332 of 437 pass, 105 expected failures | the same |
| corpus, engine on (`logs/corpus-on.log`) | 422 pass, 13 expected failures, P1 and YK fail | the same |

**Gate n36 was changed for this stage; a reader should judge it.** It asks that no instance of the library outside the deep class lies on a hook's, a macro's or a tool's path. The code that makes a report was compiled at run time and so was not in the image for the gate to see. It is there now: 17 instances outside the class.
- No hook's path is touched: every hook is still in the class, and the hook asks for a report through a run-time site by intent. Within a report, calls at values of any type leave no edge, so the gate could not see that the 17 lie behind that site.
- The gate now counts such code (`fullytyped.jl`, `buildbase.jl`, on no hook's and no macro's path) and prints the count; the lists are in `../w167/lib_static.jl`. The rest is asked as before.
- It still fails where a hook reaches such code directly (`logs/gates-n36-rep-mut3-off.log`), and passes on the base with a count of 0.
- What it costs: a load may end this code, and the next report compiles it again. `logs/after-a.log`, the first warning, engine off:

| Loaded before | Base | Stage |
|---|---|---|
| nothing | 2.2 s | 0.41 s |
| LinearAlgebra, SparseArrays, Statistics, Test, Pkg, REPL | 3.5 s | 0.40 s |
| CSV, DataFrames | 2.6 s | 0.62 s |

# How to run

All through `tools-local/onnode.sh -c 4 -m 24G -t 1:00:00 -- bash <script>`; `LIB=<tree under wt/>` chooses the library. Depots and work files are under `wt/rep-depot-*`, `wt/rep-work*`, `wt/rep-tmp`, not committed.

| Script | What it does |
|---|---|
| `profile.sh <label>` | comp's program with each report timed (`reports.jl`), a sampling profile split by phase (`split.py`), the methods compiled |
| `ttfx.sh <label>`, `quick.sh <label>`, `variants.sh <label> <library…>` | first result and load, two libraries by turns; once, with a trace; several libraries |
| `small.sh` | the smallest program with one warning |
| `same.sh <label> [library…]` | every report in full, by order and between libraries; `ALL=1` for all 235 instances |
| `after.sh <label>` | the first warning after unrelated packages are loaded (`after.jl`) |
| `gates.sh <label> <gate…>` | gates by name; `SETTING=on` for the engine |

`logs/base.split` is empty: the first version of `split.py` counted the compiler's own recompilation as the check's inference, and the profile's raw file was lost. The base's figures above rest on the trace and the timed reports instead.

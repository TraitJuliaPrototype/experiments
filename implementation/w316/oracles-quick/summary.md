# Oracles: oracles-quick

Heads: julia a55497b908 (wt/w316-julia) TraitWorld 47e4f2b experiments d0581bfb vanilla 45b6d15e34

Run: # oracles w316-quick 2026-12-20T13:11:24+01:00 csp14c01 job 4094005 load 12.06 15.37 15.16 | julia a55497b908 (wt/w316-julia) TraitWorld 47e4f2b experiments d0581bfb vanilla 45b6d15e34 | corpus gates record sagc | 13:16:41 all done (317 s)

```
KNOWN(C-184, T-193, T-195, T-200) corpus   5 known; rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0) (77 s)
KNOWN(289)                   gates    1 known; gates in force and stage gates: 173 passed, 1 failed, 0 skipped (long) (317 s)
KNOWN(299, 308)              record   703 known; NOT READ (code of a package image: 33369 invokes); cases 34; (a) I1 below 317, I1 settled 386, code instances 2659377, dynamic calls 68490, invokes whose target's code is not kept 33369, named 67383, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9280, read 112896, records whose code is not kept 2683, targets whose code is not kept 4218, the oracle's own code (not read) 5599, with a record 117250; (b) reader 4: both 1234, checks 463, record 5704, record-only 4470, verifier 1234, verifier-only 0; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72 (203 s)
FAIL                         sagc     1 unexpected; 1 files against d5d6167518: checked: 1 files; findings: 2 (exit 0) (58 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200)

- 5 known; 77 s; logs `/p/projects/coen/julia-trait-bound/wt/w316-exp/implementation/w316/oracles-quick/corpus*`
- heads of this verdict: julia a55497b908 TraitWorld 47e4f2b experiments d0581bfb
- rows: 98 of 103 pass; 5 expected failures of a deviation row (exit 0)
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`

## gates: KNOWN(289)

- 1 known; 317 s; logs `/p/projects/coen/julia-trait-bound/wt/w316-exp/implementation/w316/oracles-quick/gates*`
- heads of this verdict: julia a55497b908 TraitWorld 47e4f2b experiments d0581bfb
- gates in force and stage gates: 173 passed, 1 failed, 0 skipped (long)
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## record: KNOWN(299, 308)

- 703 known; 203 s; logs `/p/projects/coen/julia-trait-bound/wt/w316-exp/implementation/w316/oracles-quick/record*`
- heads of this verdict: julia a55497b908 TraitWorld 47e4f2b experiments d0581bfb
- **Not read:** NOT READ (code of a package image: 33369 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 317, I1 settled 386, code instances 2659377, dynamic calls 68490, invokes whose target's code is not kept 33369, named 67383, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 9280, read 112896, records whose code is not kept 2683, targets whose code is not kept 4218, the oracle's own code (not read) 5599, with a record 117250; (b) reader 4: both 1234, checks 463, record 5704, record-only 4470, verifier 1234, verifier-only 0; record only by class: package: in a frame the build has 18, package: past a row the record leaves to dispatch (open issue 286) 4374, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 21 s; a: 3912 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 8 s; a: 1992 read, 10 in I1; b: 0 in I1
- app-report: exit 0 10 s; a: 2796 read, 10 in I1; b: 0 in I1
- app-table: exit 0 10 s; a: 2821 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 5 s; a: 1167 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1817 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 9 s; a: 2503 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 4 s; a: 892 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1057 read, 21 in I1; b: 0 in I1
- corpus: exit 0 105 s; a: 12140 read, 21 in I1; b: 0 in I1
- cprows: exit 0 24 s; a: 3914 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 8 s; a: 1502 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 9 s; a: 2353 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 640 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 772 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 772 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 8 s; a: 2132 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 9 s; a: 2453 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 10 s; a: 2410 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 9 s; a: 2484 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 4 s; a: 614 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 8 s; a: 2357 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 8 s; a: 2407 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1824 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 10 s; a: 2319 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 57 s; a: 11964 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 11 s; a: 3408 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 9 s; a: 2348 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 8 s; a: 2323 read, 13 in I1; b: 0 in I1
- odecore: exit 0 132 s; a: 21650 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 18 s; a: 2405 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 27 s; a: 6916 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 870 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 962 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 516: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting`; `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 259: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting`; `a app-ode settled Compiler.#abstract_call_gf_by_type#158 pc 516: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting` …
- Known, 308 (475): `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | `; `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 ` …

## sagc: FAIL

- 1 unexpected; 58 s; logs `/p/projects/coen/julia-trait-bound/wt/w316-exp/implementation/w316/oracles-quick/sagc*`
- heads of this verdict: julia a55497b908 TraitWorld 47e4f2b experiments d0581bfb
- 1 files against d5d6167518: checked: 1 files; findings: 2 (exit 0)
- **Unexpected (1):**
  - `sagc gf.c: 2 findings`


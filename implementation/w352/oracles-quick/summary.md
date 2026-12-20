# Oracles: oracles-quick

Heads: julia 21ea90d40f (wt/w352-julia) TraitWorld 6243555 experiments 40575b99 vanilla 45b6d15e34

Run: # oracles w352-quick 2026-12-20T21:24:14+01:00 csp14c02 job 4096195 load 3.07 2.88 2.40 | julia 21ea90d40f (wt/w352-julia) TraitWorld 6243555 experiments 40575b99 vanilla 45b6d15e34 | corpus gates record sagc | 21:32:59 all done (525 s)

```
KNOWN(C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206) corpus   10 known; rows: 180 of 190 pass; 10 expected failures of a deviation row (exit 0) (96 s)
FAIL                         gates    1 unexpected; gates in force and stage gates: 181 passed, 2 failed, 0 skipped (long) (525 s)
KNOWN(299, 308, T-207)       record   707 known; NOT READ (code of a package image: 35639 invokes); cases 34; (a) I1 below 317, I1 settled 386, code instances 2662250, dynamic calls 70604, invokes whose target's code is not kept 35639, named 69497, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 10158, read 133224, records whose code is not kept 8105, targets whose code is not kept 4774, the oracle's own code (not read) 5540, with a record 146082; (b) reader 4: both 1288, checks 580, record 5766, record-only 4478, verifier 1292, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4379, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72 (254 s)
PASS                         sagc     2 files against 4d0484c6b0: checked: 2 files; findings: 0 (exit 0) (68 s)
```

## corpus: KNOWN(C-184, T-193, T-195, T-200, T-203, T-204, T-205, T-206)

- 10 known; 96 s; logs `/p/projects/coen/julia-trait-bound/wt/w352-exp/implementation/w352/oracles-quick/corpus*`
- heads of this verdict: julia 21ea90d40f TraitWorld 6243555 experiments 40575b99
- rows: 180 of 190 pass; 10 expected failures of a deviation row (exit 0)
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-193 (1): `X14 XFAIL (T-193)`
- Known, T-195 (1): `Z9 XFAIL (T-195)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-203 (1): `RS5 XFAIL (T-203)`
- Known, T-204 (1): `Q20 XFAIL (T-204)`
- Known, T-205 (2): `RV2 XFAIL (T-205)`; `RV2B XFAIL (T-205)`
- Known, T-206 (1): `RV6 XFAIL (T-206)`

## gates: FAIL

- 1 unexpected; 525 s; logs `/p/projects/coen/julia-trait-bound/wt/w352-exp/implementation/w352/oracles-quick/gates*`
- heads of this verdict: julia 21ea90d40f TraitWorld 6243555 experiments 40575b99
- gates in force and stage gates: 181 passed, 2 failed, 0 skipped (long)
- **Unexpected (1):**
  - `FAIL n144_member_failed_in_compile_variants.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`

## record: KNOWN(299, 308, T-207)

- 707 known; 254 s; logs `/p/projects/coen/julia-trait-bound/wt/w352-exp/implementation/w352/oracles-quick/record*`
- heads of this verdict: julia 21ea90d40f TraitWorld 6243555 experiments 40575b99
- **Not read:** NOT READ (code of a package image: 35639 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 317, I1 settled 386, code instances 2662250, dynamic calls 70604, invokes whose target's code is not kept 35639, named 69497, operation (compiler §2.7: no fault) 721, other direction: dynamic where the code dispatches nothing 10158, read 133224, records whose code is not kept 8105, targets whose code is not kept 4774, the oracle's own code (not read) 5540, with a record 146082; (b) reader 4: both 1288, checks 580, record 5766, record-only 4478, verifier 1292, verifier-only 4; record only by class: package: in a frame the build has 21, package: past a row the record leaves to dispatch (open issue 286) 4379, program: in a frame the build has 6, program: past a row the record leaves to dispatch (open issue 286) 72
- app-ode: exit 0 47 s; a: 8896 read, 63 in I1; b: 0 in I1
- app-plot: exit 0 20 s; a: 5286 read, 10 in I1; b: 0 in I1
- app-report: exit 0 28 s; a: 6338 read, 10 in I1; b: 0 in I1
- app-table: exit 0 28 s; a: 4866 read, 7 in I1; b: 0 in I1
- c192-q1: exit 0 5 s; a: 1164 read, 16 in I1; b: 0 in I1
- c192-q2: exit 0 6 s; a: 1817 read, 17 in I1; b: 0 in I1
- c192-q3: exit 0 9 s; a: 2488 read, 15 in I1; b: 0 in I1
- c192-q5: exit 0 5 s; a: 891 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1072 read, 21 in I1; b: 0 in I1
- corpus: exit 0 126 s; a: 15248 read, 21 in I1; b: 4 in I1
- cprows: exit 0 23 s; a: 3895 read, 5 in I1; b: 0 in I1
- f294-p1b: exit 0 8 s; a: 1516 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 9 s; a: 2363 read, 31 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 629 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 760 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 4 s; a: 760 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 8 s; a: 2099 read, 7 in I1; b: 0 in I1
- fc1-p1: exit 0 8 s; a: 2418 read, 13 in I1; b: 0 in I1
- fc1-p10: exit 0 10 s; a: 2383 read, 7 in I1; b: 0 in I1
- fc1-p12: exit 0 9 s; a: 2491 read, 39 in I1; b: 0 in I1
- fc1-p13: exit 0 4 s; a: 587 read, 7 in I1; b: 0 in I1
- fc1-p15: exit 0 8 s; a: 2336 read, 15 in I1; b: 0 in I1
- fc1-p2: exit 0 9 s; a: 2380 read, 7 in I1; b: 0 in I1
- fc1-p3: exit 0 6 s; a: 1825 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 10 s; a: 2323 read, 49 in I1; b: 0 in I1
- fc1-p5: exit 0 57 s; a: 11967 read, 39 in I1; b: 0 in I1
- fc1-p7: exit 0 12 s; a: 3409 read, 30 in I1; b: 0 in I1
- fc1-p8: exit 0 8 s; a: 2309 read, 14 in I1; b: 0 in I1
- fc1-p9: exit 0 8 s; a: 2303 read, 13 in I1; b: 0 in I1
- odecore: exit 0 139 s; a: 23479 read, 76 in I1; b: 0 in I1
- sessionprogs: exit 0 17 s; a: 2379 read, 5 in I1; b: 0 in I1
- tablecore: exit 0 39 s; a: 8657 read, 11 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 902 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 6 s; a: 988 read, 30 in I1; b: 0 in I1
- Known, 299 (228): `a app-ode settled Compiler.abstract_call_known_impl pc 191: an invoke of an instance with no code (::typeof(Compiler.abstract_invoke), ::Compiler.DefinitionChec`; `a app-ode settled Compiler.abstract_call_known_impl pc 191: an invoke of an instance with no code (::typeof(Compiler.abstract_invoke), ::Compiler.DefinitionChec`; `a app-ode settled Compiler.closed_callable_split pc 268: an invoke of an instance with no code (::typeof(Core.kwcall), ::@NamedTuple{max_union_splitting::Int64,` …
- Known, 308 (475): `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | `; `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 ` …
- Known, T-207 (4): `b corpus package nomethod + at string:9 in MethodInstance for Main.E6_C1.finc1(::Main.E6_C1.CellC1{TraitWorld.Opaque{1}}) pc 3: the frame is not in the record's`; `b corpus package unresolved finalizer at string:10 in MethodInstance for e6c2(::Int64) pc 9: the frame's record calls the call settled | unresolved finalizer re`; `b corpus package nomethod convert at Base_compiler.jl:65 in MethodInstance for setproperty!(::Main.R5_P7.Cell7, ::Symbol, ::String) pc 15: the frame is not in t` …

## sagc: PASS

- no failing item; 68 s; logs `/p/projects/coen/julia-trait-bound/wt/w352-exp/implementation/w352/oracles-quick/sagc*`
- heads of this verdict: julia 21ea90d40f TraitWorld 6243555 experiments 40575b99
- 2 files against 4d0484c6b0: checked: 2 files; findings: 0 (exit 0)


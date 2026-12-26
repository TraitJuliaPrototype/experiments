# Oracles: late-on

Heads: julia eb4d8e700c (wt/late-julia) TraitWorld bf7c70a experiments af0de76d9+dirty vanilla 45b6d15e34

Run: us | # oracles late-on 2026-12-26T12:46:36+01:00 csp14c05 job 4166891 load 35.36 33.21 34.75 | julia eb4d8e700c (wt/late-julia) TraitWorld bf7c70a experiments af0de76d9+dirty vanilla 45b6d15e34 | base scan | # oracles late-on 2026-12-26T12:46:36+01:00 csp14c05 job 4166889 load 35.36 33.21 34.75 | julia eb4d8e700c (wt/late-julia) TraitWorld bf7c70a experiments af0de76d9+dirty vanilla 45b6d15e34 | sagc | 12:50:43 all done (249 s) | 12:51:13 all done (277 s) | 12:51:17 all done (281 s) | 12:54:52 all done (496 s) | 12:55:55 all done (559 s) | 12:58:50 all done (734 s) | 13:17:12 all done (1838 s)

```
FAIL                         corpus   1 unexpected; rows: 479 of 484 pass; 4 expected failures of a deviation row (281 s)
KNOWN(1051, 289, 670)        gates    3 known; gates in force and stage gates: 330 passed, 3 failed, 0 skipped (long) (1838 s)
PASS                         lib      files: 29 passed, 0 failed of 29 (123 s)
KNOWN(E-373)                 suites   2 known; tde (TDE edea15c): exit 0 |TraitDifferentialEquations tests passed (496 s)
PASS                         mbuilds  table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -; (249 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (249 s)
FAIL                         scan     6 unexpected; corpus: phiscan: 11686 codes, 1 sites (0 disjoint, 1 wider), 109 tested, 80 optional (exit 0) (734 s)
FAIL                         record   1 unexpected; NOT READ (code of a package image: 68135 invokes); cases 34; (a) I1 below 248, I1 settled 220, code instances 2996926, dynamic calls 39216, invokes whose target's code is not kept 68135, named 38301, operation (compiler §2.7: no fault) 695, other direction: dynamic where the code dispatches nothing 17444, read 394361, records whose code is not kept 113230, targets whose code is not kept 15821, the oracle's own code (not read) 5359, with a record 584109; (b) reader 4: both 3223, checks 316, record 20714, record-only 17491, verifier 3258, verifier-only 35; record only by class: package: in a frame the build has 164, package: past a row the record leaves to dispatch (open issue 286) 17229, program: in a frame the build has 18, program: past a row the record leaves to dispatch (open issue 286) 80 (559 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (277 s)
```

## corpus: FAIL

- 1 unexpected; 281 s; logs `implementation/oracle-runs/late-on/corpus*`
- heads of this verdict: julia eb4d8e700c TraitWorld bf7c70a experiments af0de76d9+dirty
- rows: 479 of 484 pass; 4 expected failures of a deviation row
- **Unexpected (1):**
  - `P1 FAIL`
- Known, 455 (1): `K40 XFAIL (455)`
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Exceptions that matched nothing (stale?): T-193 `^X14 XFAIL \(T-193\)$`; T-203 `^RS5 XFAIL \(T-203\)$`; T-204 `^Q20 XFAIL \(T-204\)$`; T-205 `^RV2 XFAIL \(T-205\)$`; T-205 `^RV2B XFAIL \(T-205\)$`; T-206 `^RV6 XFAIL \(T-206\)$`; T-195 `^Z9 XFAIL \(T-195\)$`; T-208 `^RX3 XFAIL \(T-208\)$`; T-208 `^RX3B XFAIL \(T-208\)$`; T-208 `^E7A2 XFAIL \(T-208\)$`; T-208 `^E7A3 XFAIL \(T-208\)$`; T-208 `^E7A5 XFAIL \(T-208\)$`; T-208 `^E7A6 XFAIL \(T-208\)$`; T-208 `^E7A7 XFAIL \(T-208\)$`; T-215 `^K1 XFAIL \(T-215\)$`; T-215 `^K3 XFAIL \(T-215\)$`; T-215 `^K5 XFAIL \(T-215\)$`; T-215 `^K6 XFAIL \(T-215\)$`; T-215 `^K7 XFAIL \(T-215\)$`; T-215 `^K9 XFAIL \(T-215\)$`; T-215 `^K11 XFAIL \(T-215\)$`; T-215 `^K13 XFAIL \(T-215\)$`; T-215 `^K14 XFAIL \(T-215\)$`; T-215 `^K15 XFAIL \(T-215\)$`; T-215 `^K16 XFAIL \(T-215\)$`; T-215 `^K17 XFAIL \(T-215\)$`; T-215 `^K18 XFAIL \(T-215\)$`; T-215 `^K19 XFAIL \(T-215\)$`; T-215 `^K21 XFAIL \(T-215\)$`; T-215 `^K22 XFAIL \(T-215\)$`; T-215 `^K23 XFAIL \(T-215\)$`; T-215 `^K25 XFAIL \(T-215\)$`; T-215 `^K26 XFAIL \(T-215\)$`; T-215 `^K27 XFAIL \(T-215\)$`; T-215 `^K28 XFAIL \(T-215\)$`; T-215 `^K29 XFAIL \(T-215\)$`; T-215 `^K34 XFAIL \(T-215\)$`; T-215 `^K35 XFAIL \(T-215\)$`; T-215 `^K37 XFAIL \(T-215\)$`; T-215 `^K38 XFAIL \(T-215\)$`; T-215 `^K39 XFAIL \(T-215\)$`; 450 `^K42 XFAIL \(450\)$`; 484 `^K43 XFAIL \(484\)$`; 484 `^K44 XFAIL \(484\)$`; 484 `^K45 XFAIL \(484\)$`; 484 `^K46 XFAIL \(484\)$`; 484 `^K47 XFAIL \(484\)$`; T-246 `^M12 XFAIL \(T-246\)$`; T-246 `^M16 XFAIL \(T-246\)$`; T-246 `^M17 XFAIL \(T-246\)$`; T-247 `^M40 XFAIL \(T-247\)$`; T-247 `^M41 XFAIL \(T-247\)$`; T-247 `^M42 XFAIL \(T-247\)$`; T-247 `^CB1 XFAIL \(T-247\)$`; T-247 `^CB4 XFAIL \(T-247\)$`; T-247 `^CB12 XFAIL \(T-247\)$`; T-247 `^CB15 XFAIL \(T-247\)$`; T-247 `^CB17 XFAIL \(T-247\)$`; T-247 `^CB19 XFAIL \(T-247\)$`; T-247 `^CB23 XFAIL \(T-247\)$`; T-247 `^CB24 XFAIL \(T-247\)$`; T-247 `^CB25 XFAIL \(T-247\)$`; T-247 `^CB26 XFAIL \(T-247\)$`; T-247 `^CB37 XFAIL \(T-247\)$`; T-247 `^CB44 XFAIL \(T-247\)$`; T-247 `^CB49 XFAIL \(T-247\)$`; T-247 `^CB54 XFAIL \(T-247\)$`; T-247 `^CB63 XFAIL \(T-247\)$`; T-247 `^CB64 XFAIL \(T-247\)$`; T-247 `^CB65 XFAIL \(T-247\)$`; T-247 `^CB66 XFAIL \(T-247\)$`; T-247 `^CB67 XFAIL \(T-247\)$`; T-247 `^CB68 XFAIL \(T-247\)$`; T-247 `^CB70 XFAIL \(T-247\)$`; T-247 `^CB71 XFAIL \(T-247\)$`; T-247 `^CB76 XFAIL \(T-247\)$`; T-247 `^CB78 XFAIL \(T-247\)$`; T-247 `^CB79 XFAIL \(T-247\)$`; T-247 `^CB80 XFAIL \(T-247\)$`; T-247 `^CB82 XFAIL \(T-247\)$`; T-247 `^CB83 XFAIL \(T-247\)$`; T-247 `^CB85 XFAIL \(T-247\)$`; T-247 `^CB86 XFAIL \(T-247\)$`; T-247 `^CB87 XFAIL \(T-247\)$`; T-247 `^CB89 XFAIL \(T-247\)$`; T-247 `^CB90 XFAIL \(T-247\)$`; T-247 `^CB93 XFAIL \(T-247\)$`; T-247 `^CB96 XFAIL \(T-247\)$`; T-247 `^CD1 XFAIL \(T-247\)$`; T-247 `^CD3 XFAIL \(T-247\)$`; T-247 `^CD4 XFAIL \(T-247\)$`; T-247 `^CD5 XFAIL \(T-247\)$`; T-247 `^CD6 XFAIL \(T-247\)$`; T-247 `^CD7 XFAIL \(T-247\)$`; T-247 `^CD16 XFAIL \(T-247\)$`; T-247 `^CD21 XFAIL \(T-247\)$`; T-247 `^CD22 XFAIL \(T-247\)$`; T-247 `^CE1 XFAIL \(T-247\)$`; T-247 `^CE2 XFAIL \(T-247\)$`; T-247 `^CE10 XFAIL \(T-247\)$`; T-247 `^CE16 XFAIL \(T-247\)$`; T-247 `^CE20 XFAIL \(T-247\)$`; T-247 `^CF3 XFAIL \(T-247\)$`; T-247 `^CF5 XFAIL \(T-247\)$`; T-247 `^CF9 XFAIL \(T-247\)$`; T-247 `^CF18 XFAIL \(T-247\)$`; T-247 `^CF21 XFAIL \(T-247\)$`; T-247 `^CF22 XFAIL \(T-247\)$`; T-247 `^CF23 XFAIL \(T-247\)$`; T-247 `^CF25 XFAIL \(T-247\)$`; T-247 `^Z6 XFAIL \(T-247\)$`; T-215 `^M44 XFAIL \(T-215\)$`

## gates: KNOWN(1051, 289, 670)

- 3 known; 1838 s; logs `implementation/oracle-runs/late-on/gates*`
- heads of this verdict: julia eb4d8e700c TraitWorld bf7c70a experiments af0de76d9+dirty
- gates in force and stage gates: 330 passed, 3 failed, 0 skipped (long)
- Known, 1051 (1): `FAIL n343_members_of_types_made_at_run_time.jl (exit 1)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: PASS

- no failing item; 123 s; logs `implementation/oracle-runs/late-on/lib*`
- heads of this verdict: julia eb4d8e700c TraitWorld bf7c70a experiments af0de76d9+dirty
- files: 29 passed, 0 failed of 29

## suites: KNOWN(E-373)

- 2 known; 496 s; logs `implementation/oracle-runs/late-on/suites*`
- heads of this verdict: julia eb4d8e700c TraitWorld bf7c70a experiments af0de76d9+dirty
- tde (TDE edea15c): exit 0 |TraitDifferentialEquations tests passed
- forks (forks c85c758): exit 0 | check_session: pass
- nd (ndport e8e1e00): exit 0 | massmatrix_test.jl pass=6 fail=0 error=0;doctor_test.jl pass=26 fail=0 error=0;diffusion_test.jl pass=108 fail=1 error=1;inhomogeneous_test.jl pass=39 fail=0 error=1;ports_callbacks_test.jl pass=14 fail=0 error=0;ports_fixpoint_test.jl pass=3 fail=0 error=0;
- Known, E-373 (2): `nd diffusion_test.jl fail=1 error=1`; `nd inhomogeneous_test.jl fail=0 error=1`

## mbuilds: PASS

- no failing item; 249 s; logs `implementation/oracle-runs/late-on/mbuilds*`
- heads of this verdict: julia eb4d8e700c TraitWorld bf7c70a experiments af0de76d9+dirty
- table : errors 0 , output equal: yes , PNG: -; report : errors 0 , output equal: yes , PNG: equal; plot : errors 0 , output equal: yes , PNG: equal; ode : errors 0 , output equal: yes , PNG: -;

## base: KNOWN(304)

- 2 known; 249 s; logs `implementation/oracle-runs/late-on/base*`
- heads of this verdict: julia eb4d8e700c TraitWorld bf7c70a experiments af0de76d9+dirty
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## scan: FAIL

- 6 unexpected; 734 s; logs `implementation/oracle-runs/late-on/scan*`
- heads of this verdict: julia eb4d8e700c TraitWorld bf7c70a experiments af0de76d9+dirty
- corpus: phiscan: 11686 codes, 1 sites (0 disjoint, 1 wider), 109 tested, 80 optional (exit 0)
- table: phiscan: 7160 codes, 1 sites (0 disjoint, 1 wider), 97 tested, 73 optional (exit 0)
- report: phiscan: 11360 codes, 1 sites (0 disjoint, 1 wider), 103 tested, 74 optional (exit 0)
- plot: phiscan: 8228 codes, 1 sites (0 disjoint, 1 wider), 89 tested, 71 optional (exit 0)
- ode: phiscan: 12856 codes, 3 sites (0 disjoint, 3 wider), 124 tested, 71 optional (exit 0)
- lib: phiscan: 4663 codes, 1 sites (0 disjoint, 1 wider), 110 tested, 84 optional (exit 0)
- **Unexpected (6):**
  - `scan corpus: session | wider | MethodInstance for TraitWorld.Bounds.tripwire!(::Compiler.InferenceState, ::TraitWorld.Bounds.State) | stmt 504  | φ :: Bool | value :(%492) :: Any`
  - `scan table: session | wider | MethodInstance for TraitWorld.Bounds.tripwire!(::Compiler.InferenceState, ::TraitWorld.Bounds.State) | stmt 504  | φ :: Bool | value :(%492) :: Any`
  - `scan report: session | wider | MethodInstance for TraitWorld.Bounds.tripwire!(::Compiler.InferenceState, ::TraitWorld.Bounds.State) | stmt 504  | φ :: Bool | value :(%492) :: Any`
  - `scan plot: session | wider | MethodInstance for TraitWorld.Bounds.tripwire!(::Compiler.InferenceState, ::TraitWorld.Bounds.State) | stmt 504  | φ :: Bool | value :(%492) :: Any`
  - `scan ode: session | wider | MethodInstance for TraitWorld.Bounds.tripwire!(::Compiler.InferenceState, ::TraitWorld.Bounds.State) | stmt 504  | φ :: Bool | value :(%492) :: Any`
  - `scan lib: session | wider | MethodInstance for TraitWorld.Bounds.tripwire!(::Compiler.InferenceState, ::TraitWorld.Bounds.State) | stmt 504  | φ :: Bool | value :(%492) :: Any`
- Known, E-615 (2): `scan ode: check | wider | MethodInstance for promote_type(::Type{Bool}, ::Type{<:Integer}) | stmt 10 promotion.jl:335 | φ :: Type{<:Integer} | value :(%8) :: An`; `scan ode: check | wider | MethodInstance for promote_type(::Type{<:Integer}, ::Type{Bool}) | stmt 12 promotion.jl:335 | φ :: Type{<:Integer} | value :(%10) :: A`

## record: FAIL

- 1 unexpected; 559 s; logs `implementation/oracle-runs/late-on/record*`
- heads of this verdict: julia eb4d8e700c TraitWorld bf7c70a experiments af0de76d9+dirty
- **Not read:** NOT READ (code of a package image: 68135 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 248, I1 settled 220, code instances 2996926, dynamic calls 39216, invokes whose target's code is not kept 68135, named 38301, operation (compiler §2.7: no fault) 695, other direction: dynamic where the code dispatches nothing 17444, read 394361, records whose code is not kept 113230, targets whose code is not kept 15821, the oracle's own code (not read) 5359, with a record 584109; (b) reader 4: both 3223, checks 316, record 20714, record-only 17491, verifier 3258, verifier-only 35; record only by class: package: in a frame the build has 164, package: past a row the record leaves to dispatch (open issue 286) 17229, program: in a frame the build has 18, program: past a row the record leaves to dispatch (open issue 286) 80
- app-ode: exit 0 51 s; a: 19733 read, 3 in I1; b: 0 in I1
- app-plot: exit 0 31 s; a: 18691 read, 3 in I1; b: 0 in I1
- app-report: exit 0 62 s; a: 20355 read, 3 in I1; b: 0 in I1
- app-table: exit 0 31 s; a: 15383 read, 3 in I1; b: 0 in I1
- c192-q1: exit 0 13 s; a: 13736 read, 12 in I1; b: 0 in I1
- c192-q2: exit 0 14 s; a: 14303 read, 13 in I1; b: 0 in I1
- c192-q3: exit 0 16 s; a: 14458 read, 11 in I1; b: 5 in I1
- c192-q5: exit 0 4 s; a: 887 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 5 s; a: 1062 read, 21 in I1; b: 0 in I1
- corpus: exit 1 556 s; a: ? read, 0 in I1; b: 0 in I1
- cprows: exit 0 71 s; a: 14197 read, 1 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1507 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 14 s; a: 14020 read, 27 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 635 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 3 s; a: 771 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 771 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 13 s; a: 13807 read, 3 in I1; b: 0 in I1
- fc1-p1: exit 0 12 s; a: 13975 read, 9 in I1; b: 0 in I1
- fc1-p10: exit 0 17 s; a: 14371 read, 3 in I1; b: 9 in I1
- fc1-p12: exit 0 16 s; a: 14479 read, 29 in I1; b: 1 in I1
- fc1-p13: exit 0 12 s; a: 13217 read, 3 in I1; b: 0 in I1
- fc1-p15: exit 0 14 s; a: 14144 read, 11 in I1; b: 0 in I1
- fc1-p2: exit 0 15 s; a: 14333 read, 3 in I1; b: 4 in I1
- fc1-p3: exit 0 5 s; a: 1815 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 15 s; a: 14049 read, 45 in I1; b: 0 in I1
- fc1-p5: exit 0 40 s; a: 18479 read, 26 in I1; b: 0 in I1
- fc1-p7: exit 0 15 s; a: 14830 read, 26 in I1; b: 0 in I1
- fc1-p8: exit 0 13 s; a: 13915 read, 10 in I1; b: 0 in I1
- fc1-p9: exit 0 13 s; a: 13904 read, 9 in I1; b: 0 in I1
- odecore: exit 0 217 s; a: 33653 read, 37 in I1; b: 16 in I1
- sessionprogs: exit 0 70 s; a: 14056 read, 1 in I1; b: 0 in I1
- tablecore: exit 0 35 s; a: 18948 read, 1 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 895 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 982 read, 30 in I1; b: 0 in I1
- **Unexpected (1):**
  - `case corpus: no scan (corpus exit 1 556 s)`
- Known, 1032 (19): `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1183 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th` …
- Known, 1099 (2): `a corpus below Base.reduce pc 4: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#reduce#280"(::Base.Pairs{Symbol`; `a corpus below Base.mapfoldl pc 18: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#mapfoldl#274"(::String, ::ty`
- Known, 299 (118): `a c192-q1 below Base.show_datatype pc 445: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOC`; `a c192-q1 below Base.show_datatype pc 445: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOS`; `a c192-q1 below Base._show_type pc 15: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOConte` …
- Known, 308 (353): `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | `; `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 ` …
- Known, 969 (16): `b odecore package asserted _declared_wider at dynamic.jl:45 in MethodInstance for getproperty(::Dynamic{ODEProblemTrait{TraitWorld.StandIns.Opaque_1_under_ODECo`; `b odecore package asserted _declared_wider at dynamic.jl:45 in MethodInstance for getproperty(::Dynamic{ODEProblemTrait{TraitWorld.StandIns.Opaque_1_under_ODECo`; `b odecore package asserted _declared_wider at dynamic.jl:45 in MethodInstance for getproperty(::Dynamic{ODEProblemTrait{TraitWorld.StandIns.Opaque_1_under_ODECo` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; 308 `^a corpus settled Main\.N_CF20\.take pc 3: a generic call of (eltype|_declared_result) .*\| rows [0-9]+:declared/`; 308 `^a \S+ below TraitWorld\.(#_build_sites#[0-9]+|_empty_program_check) pc [0-9]+: a generic call of convert \| .*CodeInstance for MethodInstance for Compiler\.closed_errors!\(::Compiler\.ClosedTables\)`; T-207 `^b corpus package nomethod .* in MethodInstance for (Main\.E6_C1\.finc1|Main\.R5_P7D\.fin7d|setproperty!\(::Main\.R5_P7\.Cell7,)\(?.* pc [0-9]+: the frame is not in the record's reach`; T-207 `^b corpus package unresolved finalizer at .* in MethodInstance for e6c2\(::Int64\) pc [0-9]+: the frame's record calls the call settled`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\._backtrace_[a-z_]+!?\(::Vector\{Any\}\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#_backtrace_remove_kwcall_frames!##0#_backtrace_remove_kwcall_frames!##1"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.var"#(show_backtrace|show_processed_backtrace|print_stackframe|show_tuple_as_call)#[0-9]+"\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#[0-9]+#[0-9]+"\)\(::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.Compiler\.IRShow\.append_scopes!\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.show_mi\(.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.StackTraces\.lookup\(::Base\.InterpreterIP\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Base\.displaysize_\(::IOContext\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for <\(::Int64, ::Timer\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for !=\(::Any, ::Nothing\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for >\(::Any, ::Int64\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for Pair\(::Symbol, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.BottomRF\{typeof\(Base\.add_sum\)\}\)\(::Any, ::Any\) pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package (unresolved|nomethod) \S+ at \S+ in MethodInstance for \(::Base\.var"#cvt1#convert##0"\{.* pc [0-9]+: the frame is not in the record's reach`; T-248 `^b corpus package unresolved [pq] at string:[89] in MethodInstance for Main\.N10_M2[0-3]\.[pq]\(.* pc [0-9]+: the frame's record calls the call settled`; T-248 `^b corpus package unresolved g at string:6 in MethodInstance for e\(::Int64\) pc 4: the frame's record calls the call settled`; T-248 `^b corpus package unresolved \S+ at string:[67] in MethodInstance for \(::Main\.N_CB(9|10)\.var"#g##0#g##1"\{TraitWorld\.Opaque\{1\}\}\)\(\) pc 3: the frame is not in the record's reach`; T-248 `^b corpus package unresolved h at string:15 in MethodInstance for e\(::Int64\) pc 11: keyed apart: the record names a fault at the line`; T-248 `^b corpus package unresolved argtail at (subarray|multidimensional)\.jl:[0-9]+ in MethodInstance for Base\.(rm_singleton_indices|IteratorsMD\._splitrest)\(::Tuple\{Vararg\{Bool\}\}, .* pc [0-9]+: the frame's record calls the call settled`; T-208 `^a corpus below Main\.E7_A3\.e7a3 pc [0-9]+: a generic call of mapfoldl_impl `

## sagc: PASS

- no failing item; 277 s; logs `implementation/oracle-runs/late-on/sagc*`
- heads of this verdict: julia eb4d8e700c TraitWorld bf7c70a experiments af0de76d9+dirty
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)


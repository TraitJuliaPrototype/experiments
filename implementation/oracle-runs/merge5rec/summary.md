# Oracles: merge5rec

Heads: julia c871c0bf98 (wt/result-julia) TraitWorld 21849c1 experiments b7bb8b7fc+dirty vanilla 45b6d15e34

Run: # oracles merge5rec 2027-01-02T01:48:48+01:00 csp14c10 job 4245906 load 19.50 19.89 27.29 | julia c871c0bf98 (wt/result-julia) TraitWorld 21849c1 experiments b7bb8b7fc+dirty vanilla 45b6d15e34 | record | 01:53:46 all done (298 s)

```
KNOWN(1032, 1099, 299, 308)  record   488 known; NOT READ (code of a package image: 70315 invokes); cases 34; (a) I1 below 264, I1 settled 205, code instances 3074576, dynamic calls 42920, invokes whose target's code is not kept 70315, named 41993, operation (compiler §2.7: no fault) 722, other direction: dynamic where the code dispatches nothing 16818, read 381918, records whose code is not kept 110603, targets whose code is not kept 16179, the oracle's own code (not read) 5608, with a record 562645; (b) reader 4: both 104, checks 4952, record 202, record-only 98, verifier 123, verifier-only 19; record only by class: program: in a frame the build has 18, program: past a row the record leaves to dispatch (open issue 286) 80 (298 s)
```

## record: KNOWN(1032, 1099, 299, 308)

- 488 known; 298 s; logs `/p/projects/coen/julia-trait-bound/wt/result-root/experiments/implementation/oracle-runs/merge5rec/record*`
- heads of this verdict: julia c871c0bf98 TraitWorld 21849c1 experiments b7bb8b7fc+dirty
- **Not read:** NOT READ (code of a package image: 70315 invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 34; (a) I1 below 264, I1 settled 205, code instances 3074576, dynamic calls 42920, invokes whose target's code is not kept 70315, named 41993, operation (compiler §2.7: no fault) 722, other direction: dynamic where the code dispatches nothing 16818, read 381918, records whose code is not kept 110603, targets whose code is not kept 16179, the oracle's own code (not read) 5608, with a record 562645; (b) reader 4: both 104, checks 4952, record 202, record-only 98, verifier 123, verifier-only 19; record only by class: program: in a frame the build has 18, program: past a row the record leaves to dispatch (open issue 286) 80
- app-ode: exit 0 46 s; a: 18273 read, 7 in I1; b: 0 in I1
- app-plot: exit 0 54 s; a: 17327 read, 3 in I1; b: 0 in I1
- app-report: exit 0 64 s; a: 19252 read, 3 in I1; b: 0 in I1
- app-table: exit 0 23 s; a: 14275 read, 3 in I1; b: 0 in I1
- c192-q1: exit 0 12 s; a: 12375 read, 12 in I1; b: 0 in I1
- c192-q2: exit 0 13 s; a: 13028 read, 13 in I1; b: 0 in I1
- c192-q3: exit 0 15 s; a: 12999 read, 11 in I1; b: 5 in I1
- c192-q5: exit 0 4 s; a: 873 read, 16 in I1; b: 0 in I1
- c192-q7: exit 0 6 s; a: 1048 read, 21 in I1; b: 0 in I1
- corpus: exit 0 192 s; a: 25043 read, 16 in I1; b: 0 in I1
- cprows: exit 0 66 s; a: 13197 read, 1 in I1; b: 0 in I1
- f294-p1b: exit 0 7 s; a: 1489 read, 48 in I1; b: 0 in I1
- f294-p2: exit 0 12 s; a: 12667 read, 27 in I1; b: 0 in I1
- f294-p5: exit 0 3 s; a: 619 read, 3 in I1; b: 0 in I1
- f294-p6: exit 0 4 s; a: 760 read, 11 in I1; b: 0 in I1
- f294-p6b: exit 0 3 s; a: 760 read, 11 in I1; b: 0 in I1
- f294-p7: exit 0 11 s; a: 12449 read, 3 in I1; b: 0 in I1
- fc1-p1: exit 0 12 s; a: 12621 read, 9 in I1; b: 0 in I1
- fc1-p10: exit 0 16 s; a: 13021 read, 3 in I1; b: 9 in I1
- fc1-p12: exit 0 14 s; a: 13127 read, 29 in I1; b: 1 in I1
- fc1-p13: exit 0 11 s; a: 11853 read, 3 in I1; b: 0 in I1
- fc1-p15: exit 0 13 s; a: 12777 read, 11 in I1; b: 0 in I1
- fc1-p2: exit 0 15 s; a: 12982 read, 3 in I1; b: 4 in I1
- fc1-p3: exit 0 6 s; a: 1801 read, 4 in I1; b: 0 in I1
- fc1-p4: exit 0 13 s; a: 12672 read, 45 in I1; b: 0 in I1
- fc1-p5: exit 0 46 s; a: 24592 read, 23 in I1; b: 0 in I1
- fc1-p7: exit 0 15 s; a: 13529 read, 46 in I1; b: 0 in I1
- fc1-p8: exit 0 12 s; a: 12555 read, 10 in I1; b: 0 in I1
- fc1-p9: exit 0 11 s; a: 12548 read, 9 in I1; b: 0 in I1
- odecore: exit 0 66 s; a: 22071 read, 1 in I1; b: 0 in I1
- sessionprogs: exit 0 65 s; a: 12739 read, 1 in I1; b: 0 in I1
- tablecore: exit 0 24 s; a: 14759 read, 1 in I1; b: 0 in I1
- w195a-p308: exit 0 5 s; a: 873 read, 32 in I1; b: 0 in I1
- w195a-p308b: exit 0 5 s; a: 964 read, 30 in I1; b: 0 in I1
- Known, 1032 (19): `b c192-q3 program unresolved kwcall at errorshow.jl:1198 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1198 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th`; `b c192-q3 program unresolved kwcall at errorshow.jl:1198 in MethodInstance for Base.show_exception_stack(::IOContext{IOBuffer}, ::Base.ExceptionStack) pc 49: th` …
- Known, 1099 (2): `a corpus below Base.reduce pc 4: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#reduce#280"(::Base.Pairs{Symbol`; `a corpus below Base.mapfoldl pc 18: a generic call of mapfoldl_impl | $(Expr(:invoke, CodeInstance for MethodInstance for Base.var"#mapfoldl#274"(::String, ::ty`
- Known, 299 (106): `a c192-q1 below Base.show_datatype pc 445: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOC`; `a c192-q1 below Base.show_datatype pc 445: an invoke of an instance with no code | $(Expr(:invoke, CodeInstance for MethodInstance for Base.show_type_name(::IOS`; `a c192-q1 settled Base.print pc 20: an invoke of an instance with no code (::typeof(print), ::IOContext{IOStream}, ::UnitRange{Int64}) | $(Expr(:invoke, MethodI` …
- Known, 308 (361): `a app-ode settled Base._searchindex pc 7: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 7:constant/101/0 | `; `a app-ode settled Base._searchindex pc 18: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_2) | rows 18:constant/101/0 `; `a app-ode settled Base.occursin pc 4: a generic call of firstindex (::typeof(firstindex), ::AbstractString) | Base.firstindex(_3) | rows 4:constant/101/0 | - | ` …
- Exceptions that matched nothing (stale?): 308 `^a corpus below Base\.#with_output_color#[0-9]+ pc [0-9]+: a generic call of show \| .*print\(::IOContext\{IOBuffer\}, ::Type\).*\| the invoked code is a row's target: false; its method has @nospecialize: false;`; 969 `^b odecore package asserted _declared_wider at dynamic\.jl:[0-9]+ in MethodInstance for getproperty\(::Dynamic\{ODEProblemTrait\{.*: (the frame's record calls the call settled|keyed apart: the record names a fault at the line)`; 308 `^a \S+ settled \S+ pc [0-9]+: _apply_iterate of \S+ \(.*\| rows [0-9]+:fact/1/0 [0-9]+:fact/1[89]1/0 \|`; 308 `^a \S+ below TraitWorld\.(#_build_sites#[0-9]+|_empty_program_check) pc [0-9]+: a generic call of convert \| .*CodeInstance for MethodInstance for Compiler\.closed_errors!\(::Compiler\.ClosedTables\)`


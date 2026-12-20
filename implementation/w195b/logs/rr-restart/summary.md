# Oracles: rr-restart

Heads: julia 45b6d15e34 (julia-vanilla) TraitWorld 47e4f2b experiments bb5af105 vanilla 45b6d15e34

Run: :31+01:00 csp14c01 job 4093575 load 8.06 7.93 9.89 | julia d5d6167518 (julia-next) TraitWorld 47e4f2b experiments a4cbad1e+dirty vanilla 45b6d15e34 | record | # oracles rr-restart 2026-12-20T12:02:56+01:00 csp14c01 job 4093578 load 7.06 7.66 9.62 | julia d5d6167518 (julia-next) TraitWorld 47e4f2b experiments a4cbad1e+dirty vanilla 45b6d15e34 | record | 12:05:58 all done (182 s) | # oracles rr-restart 2026-12-20T12:06:15+01:00 csp14c01 job 4093599 load 6.79 8.00 9.43 | julia 45b6d15e34 (julia-vanilla) TraitWorld 47e4f2b experiments bb5af105 vanilla 45b6d15e34 | record | 12:06:48 all done (33 s)

```
FAIL                         record   11 unexpected; NOT READ (code of a package image: ? invokes); cases 11; (a) ; (b) reader 4: ; record only by class:  (33 s)
```

## record: FAIL

- 11 unexpected; 33 s; logs `/p/projects/coen/julia-trait-bound/wt/w195b-exp/implementation/w195b/logs/rr-restart/record*`
- heads of this verdict: julia 45b6d15e34 TraitWorld 47e4f2b experiments bb5af105
- **Not read:** NOT READ (code of a package image: ? invokes). A PASS says: no line in code this session made; code in a package image has no kept code and is not read.
- cases 11; (a) ; (b) reader 4: ; record only by class:
- c192-q1: exit 1 3 s; a: ? read, 0 in I1; b: 0 in I1
- c192-q5: exit 1 3 s; a: ? read, 0 in I1; b: 0 in I1
- c192-q7: exit 1 4 s; a: ? read, 0 in I1; b: 0 in I1
- corpus: exit 1 3 s; a: ? read, 0 in I1; b: 0 in I1
- f294-p1b: exit 1 2 s; a: ? read, 0 in I1; b: 0 in I1
- f294-p5: exit 1 3 s; a: ? read, 0 in I1; b: 0 in I1
- f294-p6: exit 1 3 s; a: ? read, 0 in I1; b: 0 in I1
- f294-p6b: exit 1 3 s; a: ? read, 0 in I1; b: 0 in I1
- fc1-p1: exit 1 3 s; a: ? read, 0 in I1; b: 0 in I1
- w195a-p308: exit 1 3 s; a: ? read, 0 in I1; b: 0 in I1
- w195a-p308b: exit 1 2 s; a: ? read, 0 in I1; b: 0 in I1
- **Unexpected (11):**
  - `case c192-q1: no scan (c192-q1 exit 1 3 s)`
  - `case c192-q5: no scan (c192-q5 exit 1 3 s)`
  - `case c192-q7: no scan (c192-q7 exit 1 4 s)`
  - `case corpus: no scan (corpus exit 1 3 s)`
  - `case f294-p1b: no scan (f294-p1b exit 1 2 s)`
  - `case f294-p5: no scan (f294-p5 exit 1 3 s)`
  - `case f294-p6: no scan (f294-p6 exit 1 3 s)`
  - `case f294-p6b: no scan (f294-p6b exit 1 3 s)`
  - `case fc1-p1: no scan (fc1-p1 exit 1 3 s)`
  - `case w195a-p308: no scan (w195a-p308 exit 1 3 s)`
  - `case w195a-p308b: no scan (w195a-p308b exit 1 2 s)`
- Exceptions that matched nothing (stale?): 299 `^a \S+ settled \S+ pc [0-9]+: an invoke of an instance with no code.*/undecided`; 299 `^a \S+ below \S+ pc [0-9]+: an invoke of an instance with no code`; 308 `^a \S+ below \S+ pc [0-9]+: .*\| the invoked code is a row's target: false; its method has @nospecialize: true;`; 308 `^a \S+ settled \S+ pc [0-9]+: a generic call of typename \(::typeof\(Core\.typename\), ::(Type|Union\{Type\{[^|]*\})\) \|`; 308 `^a \S+ settled \S+ pc [0-9]+: a generic call of firstindex \(::typeof\(firstindex\), ::AbstractString\) \| .*\| rows [0-9]+:constant/`; 308 `^a \S+ settled \S+ pc [0-9]+: _apply_iterate of \S+ \(.*\| rows [0-9]+:fact/1/0 [0-9]+:fact/1[89]1/0 \|`; 308 `^a \S+ settled Base\.datatype_pointerfree pc 8: invoke \(`; 308 `^a fc1-p5 settled Main\.MR_PU9\.samekey pc [0-9]+: a generic call of (hash|isequal|_declared_result) .*\| rows [0-9]+:declared/`; 308 `^a c192-q2 settled Main\.call1 pc 2: a call of an unknown function \(Callable\{Tuple\{Float64\}, Float64\}\) .*\| rows 2:callable/`


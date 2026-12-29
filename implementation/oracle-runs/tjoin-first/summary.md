# Oracles: tjoin

Heads: julia 8ea6a53699 (wt/tjoin-julia) TraitWorld 4a29fc0 experiments 94e9f1a6b vanilla 45b6d15e34

Run: ia 8ea6a53699 (wt/tjoin-julia) TraitWorld 4a29fc0 experiments 94e9f1a6b vanilla 45b6d15e34 | suites mbuilds | # oracles tjoin 2026-12-27T01:37:13+01:00 csp14c06 job 4169252 load 35.57 37.60 34.71 | julia 8ea6a53699 (wt/tjoin-julia) TraitWorld 4a29fc0 experiments 94e9f1a6b vanilla 45b6d15e34 | scan | # oracles tjoin 2026-12-27T01:37:15+01:00 csp14c11 job 4169253 load 2.08 0.79 0.48 | julia 8ea6a53699 (wt/tjoin-julia) TraitWorld 4a29fc0 experiments 94e9f1a6b vanilla 45b6d15e34 | record | 01:46:06 all done (531 s) | 01:48:38 all done (685 s) | 01:50:40 all done (810 s) | 01:51:25 all done (858 s)

```
KNOWN(455, C-184, T-200, T-285) corpus   5 known; rows: 479 of 484 pass; 5 expected failures of a deviation row (162 s)
FAIL                         gates    7 unexpected; gates in force and stage gates: 336 passed, 9 failed, 0 skipped (long) (858 s)
PASS                         lib      files: 29 passed, 0 failed of 29 (160 s)
KNOWN(304)                   base     2 known; subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ; (260 s)
PASS                         sagc     14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0) (307 s)
```

## corpus: KNOWN(455, C-184, T-200, T-285)

- 5 known; 162 s; logs `/p/projects/coen/julia-trait-bound/wt/tjoin-root/experiments/implementation/oracle-runs/tjoin/corpus*`
- heads of this verdict: julia 8ea6a53699 TraitWorld 4a29fc0 experiments 94e9f1a6b
- rows: 479 of 484 pass; 5 expected failures of a deviation row
- Known, 455 (1): `K40 XFAIL (455)`
- Known, C-184 (1): `Y6 XFAIL (C-184)`
- Known, T-200 (2): `N13 XFAIL (T-200)`; `N14 XFAIL (T-200)`
- Known, T-285 (1): `P1 XFAIL (T-285)`

## gates: FAIL

- 7 unexpected; 858 s; logs `/p/projects/coen/julia-trait-bound/wt/tjoin-root/experiments/implementation/oracle-runs/tjoin/gates*`
- heads of this verdict: julia 8ea6a53699 TraitWorld 4a29fc0 experiments 94e9f1a6b
- gates in force and stage gates: 336 passed, 9 failed, 0 skipped (long)
- **Unexpected (7):**
  - `FAIL n241_compiler_asks_classed.jl (exit 1)`
  - `FAIL n297_the_ports_are_whole.jl (exit 1)`
  - `FAIL n298_variable_within_the_structs_bound.jl (exit 1)`
  - `FAIL n41_set_not_consistent.jl (exit 1)`
  - `FAIL n45_invariant_bound_equality.jl (exit 1)`
  - `FAIL n49_set_folds.jl (exit 1)`
  - `FAIL stage:w155b:gate_d11.jl (exit verdict)`
- Known, 289 (1): `FAIL n75_load_compiles.jl (exit 1)`
- Known, 670 (1): `FAIL n130_box_member_session.jl (exit 1)`

## lib: PASS

- no failing item; 160 s; logs `/p/projects/coen/julia-trait-bound/wt/tjoin-root/experiments/implementation/oracle-runs/tjoin/lib*`
- heads of this verdict: julia 8ea6a53699 TraitWorld 4a29fc0 experiments 94e9f1a6b
- files: 29 passed, 0 failed of 29

## base: KNOWN(304)

- 2 known; 260 s; logs `/p/projects/coen/julia-trait-bound/wt/tjoin-root/experiments/implementation/oracle-runs/tjoin/base*`
- heads of this verdict: julia 8ea6a53699 TraitWorld 4a29fc0 experiments 94e9f1a6b
- subtype : exit 0 317568 43 317611; core : exit 0 7354041 7 7354048; ambiguous : exit 1 153 6 3 162; worlds : exit 0 161 161; Compiler/inline : exit 0 358 4 362; Compiler/inference : exit 0 1846 10 1856; detect_ambiguities(Base) : 4 ;
- Known, 304 (2): `base ambiguous: exit 1 | 153 6 3 162 against vanilla's exit 0 | 155 3 158 `; `base detect_ambiguities(Base): 4 against vanilla's 0 `

## sagc: PASS

- no failing item; 307 s; logs `/p/projects/coen/julia-trait-bound/wt/tjoin-root/experiments/implementation/oracle-runs/tjoin/sagc*`
- heads of this verdict: julia 8ea6a53699 TraitWorld 4a29fc0 experiments 94e9f1a6b
- 14 files against 89d9f2c4a3: checked: 14 files; findings: 0 (exit 0)


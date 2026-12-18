# FT-A3: the record of each inferred call (E-596)

The probe of [move 3's design](../../../writeup/plans/2026-12-18-fta3-record-of-calls.md) (W-192 FT-A3; the registry's
E-596). Its question: does a record of the design's schema, written by inference, answer what the present readers
answer? Counts, no timings.

## What it is

- **The record** (julia branch `fta3`, `Compiler/src/callrecord.jl`): while `Compiler.CALL_RECORD[]` holds a table,
  inference keeps, per frame, each call a statement makes as the hooks meet it (`abstract_call_known`: the callee and the
  argument types, flow-sensitive, nested calls included; `abstract_call_gf_by_type`: whether the matches cover the call),
  the statement's result, effects and `CallInfo` (where `stmt_info` is set), the frame's typed code as written
  (`finishinfer!`), and per closed check its run (owner, entries, code instances, the verifier's errors). Off, it costs one
  global read per call and per frame. A probe's form: one global table, not the design's `analysis_results`.
- **The design's columns** (`probe.jl`): what settled each call (`stmt_kind`: a fact, a split, an operation, a declared
  function, a `Callable`, a builtin; or a run-time site, left to dispatch, no method, a covering match the build cannot
  invoke), the returning paths of the code as written, the line, the callee's code by the code as written (the instance a
  call invokes, never a constant's frame), the origin of an argument.
- **The comparisons**, per reader of [the review's §2.1](../../../writeup/reviews/2026-12-13-architecture-fable.md):
  - reader 4 (the verifier in a check, programs' and packages'): the verifier's errors by line and class (unresolved, only
    raises, no method) against the record's calls not settled in the frames reached from the entries;
  - reader 5 (the boundary pass): the uses the hook recorded during the check against the same pass replayed from the
    record's calls (TraitWorld branch `fta3`: `_boundary_at!`, `_boundary_abstract_at!`, the tap `_BOUNDARY_TAP`);
  - reader 12 (the session walk): its sites by line and kind, and its first root cause's class, against the record's of
    the frames it inferred;
  - reader 1 (the facts inference): each session code instance's `nortsite` and `nodyncall` against the rows that explain
    them;
  - reader 10 (the box check): open issue 251's ten cases (`../w158/g-probes/artifacts.jl`), faults by kind and line;
  - the size: the compact record (12 bytes a call, types only where a query names them) against the compressed typed code
    as written; the edges a verdict would carry; the calls whose result rests on a declaration or on a callee's code.
- **The rows:** A1, E, X6, Y4, Z3, Z5, N9, N12, P1 of the must-refuse corpus (`../must-refuse/rows/`), each package
  checked in `@warn_not_fully_typed` (the same check; the package defines, so its program is checked too); and
  `TableCore`'s package check.

## How to run

On a compute node, from the workspace root:

```
tools-local/onnode.sh -c 4 -t 0:45:00 -- bash <experiments tree>/implementation/fta3/run.sh <tag> [rows|box|tablecore]
```

`env/` names TraitWorld `wt/fta3-tw` and TraitTables; the depot is `wt/fta3-depot` (seeded from the workspace's). Each
case writes `logs/probe-<case>-<tag>.log`: per row and reader the counts and every disagreement, then the totals.

## Results

*To be completed.*

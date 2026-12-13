# callee_lint: a declared callee read as a function's instance

The tool for the pattern of [the Opus review of FT-T1](../../../writeup/reviews/2026-12-13-ftt1.md), H1: a declared
signature belongs to a callable, a function or a type called as a constructor (`IteratorSize(T)`; compiler §6.8). A
reader of declarations that takes the callee by `F.instance`, or names its owner by `typeof(f)`, raises `UndefRefError`
or names `Core` at a constructor. The library's helpers `_callee_object`, `_callee_type`, `_callee_module` and
`_entries_at` (`TraitWorld/src/declared.jl`) read both.

    python3 experiments/tools/callee_lint/callee_lint.py <TraitWorld tree> [--all]

It lists each `.instance` and `typeof(f)` in a function of the library that also reads declarations, outside the helpers,
and exits 1 where one is found; `--all` lists the others too.

| Date | TraitWorld | In functions that read declarations | Note |
|---|---|---|---|
| 2026-12-13 | `ftt1` e9a1185 (the review's build) | 4: `_act_on`, `_verdict_message` (three) | before H1's fix; `logs/lint-e9a1185.txt` |
| 2026-12-13 | `ftt1` after H1's fix | 0 | `logs/lint-h1.txt` |

A read guarded by `isdefined(F, :instance)` does not crash, but skips a constructor: the review's `_implicit_declaration!`
and `_reach_key` were of that kind, and are ported too. The lint does not find that kind: it needs the reader's intent.

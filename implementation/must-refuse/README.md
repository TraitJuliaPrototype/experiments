# The must-refuse corpus

A tool for one pattern ([the Fable review of 2026-12-11](../../../writeup/reviews/2026-12-11-fully-typed-fable.md), §5): the
package check of a fully typed package (traits §14.3) checks each method at an opaque stand-in, a sample of the types a
variable may take. Anything in Julia that tells types apart can make the sample a wrong answer. The gates are examples
that pass; this corpus attacks.

- **One small package per way a type can be told apart,** each with what breaks it: a program, or the declaration
  that the package's method breaks at run time.
- **A row passes** where the package check refuses the package (at its end, or at a later edit), or else the program's
  check passes: `fully_typed(main, (Vector{String},))` for a program; the declaration holding at run time for a method
  of a declared function.
- **A row marked `pass`** is a false refusal to avoid: the package defines and its check holds.
- A row may name the reason its refusal must give (`reason`): a refusal for another reason fails the row.

## How to run

On a compute node, after `source env.sh`; `ulimit -c 0`:

```
tools-local/onnode.sh -c 4 -t 0:30:00 -- bash -c 'ulimit -c 0; <julia tree>/julia --startup-file=no --project=<library tree> experiments/implementation/must-refuse/run.jl [-v] [row ids…]'
```

One line per row: its id, the way, what it must do, `PASS` or `FAIL`, and what happened. `-v` prints the refusal's
faults. The last line: `rows: n of m pass`. Each row is a file in `rows/`, a named tuple: `id`, `way`, `finding` (the
review's finding or probe), `expect` (`:refuse` or `:pass`), `package` (source evaluated in `Main`), optionally `after`
(an edit evaluated after the package's end), `program`, `reason`, and `check` (`(:fully_typed, :Program)` or
`(:holds, "expression")`).

## The rows

| Row | The way a type is told apart | Expect | Source |
|---|---|---|---|
| A1 | dispatch: an owner-only helper's second method, at `Int` | refuse | finding 1, probe A1 |
| A2 | dispatch: an owner-only helper's second method, at `AbstractString` | refuse | finding 1, probe A2 |
| A3 | dispatch: an owner-only function at `Type{T}`, a second method at `Type{Int}` | refuse | finding 1 (reasoned case) |
| A4 | dispatch in an owner-only callee of the entry | refuse | finding 1 |
| A5 | dispatch: an owner-only helper's second method, at an abstract family (`AbstractVector`) | refuse | finding 1 (ODECore's `enter_callbacks!`) |
| A6 | dispatch: an owner-only helper's second method, at `Tuple` (no stand-in stands under it: a fault) | refuse | finding 1 (ODECore's `enter_callbacks!`) |
| E | a builtin that raises at the stand-in, `getfield(x, 1)` | refuse | finding 2, probe E |
| R1 | reflection: `fieldcount(T)` decides a branch | refuse | §5 |
| R2 | reflection: `isbitstype(T)` decides a branch | refuse | §5 |
| L1 | a method added later by the owner, after the module's end | refuse | finding 1 (reasoned case), T-180 |
| C2 | rule 10: a callee's more specific method defined after the method | refuse | finding 3, probe C2 |
| C | rule 10: a callee defined below the method, its result outside (refused for "returns Int64") | refuse | finding 3, probe C |
| C-ok | rule 10: a callee defined below the method, its result within | pass | finding 3, probe C |
| D1 | rule 10: a narrowed branch returns its field | refuse | finding 4, probe D |
| D2 | rule 10: a narrowed branch returns another type | refuse | finding 4, probe D |
| D3 | rule 10: the narrowing test is in a callee of the same module | refuse | §3, choice 3 (T-187) |
| B2 | an abstract bound: a fresh subtype takes only the helper's generic method | refuse | findings 4, 5, probe B2 |
| V1 | rule 10: `Union{}` at the stand-in, a builtin that raises there | refuse | findings 4, 2 |
| V2 | rule 10: `Union{}` at the stand-in, a function with no method there | refuse | finding 4 |
| P1 | no false refusal: a raise on purpose beside a narrowed branch | pass | finding 4 |
| P2 | no false refusal: a helper's second method that agrees | pass | finding 1 |

Not in the corpus yet: finding 6's cases (a declared function called at a `where` variable, refused today: the work
queue's next item), a box's object after `unwrap` passed to an owner-only function, a method added by a package
extension, instances at composed types (finding 8).

## Results

The rows are the expected-failure checks of the Deviations rows they name (traits T-180, T-187, T-189 to T-192).

### 2026-12-12

Compute nodes, QoS standby, 4 cores, one run each.

| Build | Result | Log |
|---|---|---|
| julia `next` 8bc956f80f, TraitWorld `unified` 3d2513c (the current heads) | **5 of 19 pass**: R1, R2, V2 refused; P1, P2 hold. The 14 others fail: A1 to A4, E, L1 define and their programs meet a "no method" in the package's code; C2, D1 to D3, B2, V1 define and break their declaration at run time; C is refused for `Any` read before its callee exists, C-ok likewise (a false refusal) | `logs/run-heads-r1.log` |
| julia `fts1` f961bb34bd, TraitWorld `fts1` c6a4d07 (FT-S1, first head) | **19 of 19 pass**, each refusal for its row's reason (`-v`): the dispatch narrowings (A1 to A4, L1 at its edit), the builtin (E), rule 10 at the module's end (C "returns Int64", C2, D1 to D3, B2), `Union{}` at the stand-in not within (V1, V2) | `logs/run-fts1-r1.log`, `logs/run-fts1-r2.log` (`-v`) |
| the current heads, with rows A5, A6 (added from ODECore's report) | **5 of 21 pass**: A5, A6 fail as A1 does | `logs/run-heads-r2.log` |
| julia `fts1` f961bb34bd, TraitWorld `fts1` dce931b (FT-S1, the stage's head) | **21 of 21 pass**; A5 narrowed to a stand-in under `AbstractVector{…}`, A6 a fault (the check cannot narrow to `Tuple`) | `logs/run-fts1-r5.log` (`-v`) |

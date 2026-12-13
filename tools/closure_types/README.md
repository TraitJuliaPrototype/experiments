# closure_types: closures of the library compiled once per captured type value

The tool for the pattern of E-591's attribution (W-192 FT-T2, `experiments/implementation/ftt2/README.md` §3). A
closure that captures a type value has a type parameterized by that value:

```julia
tt = Tuple{F, c...}
any(e -> f(e, tt), es)       # the closure's type is var"#…"{Type{Tuple{F, …}}}
```

so the function it is passed to (`any`, `all`, `findfirst`, …), or a local function that captures it, is compiled
again for every distinct value. A type annotation on the captured variable does not help (`t::Any = x` still gives
`var"#g#…"{Type{Int64}}`). In code that runs at every call the package check meets, that compiling was most of the
code's cost: the warm `ODECore` check spent 587 snapshots below one such line, nearly all in
`jl_compile_method_internal_policy`.

The fix at the pattern: a loop, or a helper that takes the value as an argument (`@nospecialize`).

## Run

    tools-local/onnode.sh -c 4 -t 0:30:00 -- bash experiments/tools/closure_types/run.sh <label> [julia tree] [env] [depot]

`closure_types.jl <package> <module> [library]` runs the package check of the module once, then visits every method's
specializations and counts, for each closure type defined in the library with a parameter `Type{…}`, its distinct
instances, with the closure's definition. The default is FT-T2's setting: the ODE port's core, the stage's julia and
library, the measurement's depot. It exits after printing; a count above 0 names a closure to rewrite.

## Results

| Date | julia, TraitWorld | Closure types with a captured type value | Their instances | Note |
|---|---|---|---|---|
| 2026-12-13 | `ftt2` decdc142f0, `ftt2` 9931561 | 9 | 1,977 | `_boundary!`'s `add!` 1,264; `_outside_declarations`' two closures 302, 290; a narrowed branch's test 76; five closures run once per module 45. The check's first run 89.5 s. `logs/closure-types-before.txt` |
| 2026-12-13 | the same, TraitWorld `ftt2` 9396f54 | 0 | 0 | after the fix; the check's first run 71.9 s. `logs/closure-types-after.txt` |

What it does not find: a closure of Base or another package, a closure whose captured value is no type but varies in
its own type in the same way (a `Val{…}`), and a closure the run did not reach.

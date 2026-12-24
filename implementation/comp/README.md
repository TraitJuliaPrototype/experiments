# comp: do fully typed packages compose? (E-964 to E-966)

**The question.** Do several fully typed packages, written as an ordinary Julia author would write them, pass their own checks, work with each other's types though none
knew of the other, compile ahead to a binary with nothing left to dispatch, and keep their cached code when more packages are loaded?

The user's aim it decides: "The fundamental idea: Full typed packages that compose to ensure that we can compile ahead, that is what we need. And we need stable caches for code."
and "We get a small auditable set of assumptions that need to be separately checked for the composability to hold."

**Builds, read only:** julia 989ee30f56 (`wt/ftb-julia2`), TraitWorld a431829 (`wt/chk1-snap`, stage chk1, under review), v1.13.2 (`julia-vanilla`).

# The packages

Five packages and a program, written first in plain Julia with tests (`plain/`, the commit before this file's first version holds nothing else). Only Numerics uses another one (RingBuffers); the rest meet only in the program.

| Package | What | Lines |
|---|---|---|
| Uncertain | `Measurement{T}`, a number with an uncertainty: arithmetic, order, text | 157 |
| RingBuffers | `RingBuffer{T}`, a mutable vector of fixed capacity; `rolling(f, items, n)` | 130 |
| SortedMaps | `SortedMap{K,V}`, a dictionary with its keys in order; `groupby`, `mapvalues`, `countmap` | 174 |
| Numerics | statistics, a line fit, interpolation, quadrature, bisection, Runge-Kutta; generic in number, state and container | 203 |
| TextTables | tables with cells of any type, reports with parts of any type | 166 |
| Lab, the program's package | brings `Station` (a key of `SortedMap`, a cell of a table) and `Dual` (a number of Numerics) | 139 |

`plain/pairs.jl`: each of the ten pairs of packages at the other's types, 48 cases. `plain/prog.jl`: `main`.

# The criteria, written before the first run of a converted package

*Nothing between this line and "What was found" is changed after the first run of the check on converted code.*

**How a change is counted.** The conversion's log is `changes.tsv`, a row per place changed, with its kind:
- **D, a declaration:** it states what the code needs or gives (a bound, a result type, a field's type, a membership). Wanted.
- **R, a real fault** of the plain code: some call its signature admits raises a `MethodError`, gives a wrong value, or another type than meant.
- **A, an `@assume`,** with why.
- **F, a rewrite only to please the check** (a false refusal): the original line stands beside it as a comment.
- **S, a restriction:** something the plain package could do and the typed one cannot, given up at a rule.
- **L:** an entry left failing.
An entry is what `check_bounds` lists: a method of the package at its check signature.

**(a) The packages' own checks.**
- *Supports:* every one of the five packages and the program loads in `@enforce_fully_typed`, so every entry passes; F at most a quarter of D + R; at most 1 assumption in 10 entries, and `check_assumptions` settles at least three quarters of what it asks.
- *Against:* more than one entry in ten fails at the end in any package; or F ≥ D + R; or an idiom of ordinary code (a `for` over an iterator, a broadcast, a closure given to `map`, `sum` or `sort`, a keyword, `show`, a mutable container, an error path) has no form that passes.

**(b) Composition.**
- *Supports:* every case of `pairs.jl` that works in the plain twins works in the typed ones with an equal result, by memberships that the type's owner or the program can declare; no package's verdict changes and no entry is checked again when another package is loaded.
- *Against:* a case that works plain and cannot work typed because of what a package had to state to pass its check; or a verdict that changes by a load.

**(c) Compile ahead.**
- *Supports:* the program builds with `--trim=safe` with 0 errors and 0 calls left to dispatch, and prints what the session prints.
- *Against:* an error or a call left to dispatch in the code of an entry that passes: then the verdict promises nothing.
- Beside it, no threshold: the plain twin's build on both Julias, times and sizes.

**(d) Stable caches.**
- *Supports:* no cached instance of the packages' own code ends in any load order or by any later package, or only by a package that defines a method the package itself assumes at its own types; and the plain twins lose some. If the plain twins lose none either, the
  test says nothing for the design (undecided).
- *Against:* the typed packages lose as many instances as the plain ones, or one ends by an unrelated package's method for its own type.

**(e) Speed.**
- *Supports:* the time to the program's first result in a fresh session at most 1.5 times the plain twin's, and two hot loops at most 1.1 times.
- *Against:* either above 2 times.

**The whole:** the answer is yes if (a) to (d) support; no if any of (a) to (c) is against; else it says which part is missing.

# What was found

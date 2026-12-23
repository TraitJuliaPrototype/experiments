# arch2: the check at the bound on ported code (E-944 to E-946)

The report it serves: `writeup/reviews/2026-12-23-check-on-ported-code.md` (design repository, branch `arch2`). The first test: `../arch/README.md`.

- **The choice under test.** The bounds check's engine reads each public entry once at a hidden stand-in and promises for every member. **The alternative:** each entry
  built (the closed check, "0 dynamic calls") at each declared member, with the engine's rules for calls that raise read there too.
- **What the first test left out:** rule 20's path. A trait package holds the code, a plain package keeps the old API. So: port real code, and record what the check says on the way.
- **Builds, read only:** julia 09a15b530a (`wt/s475r-julia2`), TraitWorld 0624bcd (`wt/b5s1-tw`).

# The criteria, committed before the first run

*Nothing between this line and "The results" is changed after the first run. Anything later is labelled "added later".*

## The pieces and their methods

The unit is a **method of the original, as written in its source**. The lists are fixed here, before a line of a port is written. Left out: aliases and folds of a listed method (`push!` for `inc!`, `union(a, b, c...)`,
`nsmallest` beside `nlargest`), and what rule 20 puts in the plain layer from the start (named per piece). A listed method is served by one or more methods of the trait layer; `map.tsv` of each piece says which.

- **E-944, containers** (`DataStructures`, `accumulator.jl`, `heaps.jl`, `heaps/binary_heap.jl`, `heaps/arrays_as_heaps.jl`), 25:
  `Accumulator{T,V}()`, `counter(seq)`, `copy`, `length`, `get`, `getindex`, `setindex!`, `haskey`, `iterate`, `inc!(ct,x,v)`, `dec!(ct,x,v)`, `merge!(ct,other)`, `reset!`, `nlargest(acc,n)`, `setdiff`, `issubset`,
  `union!`, `intersect!`, `show`; `BinaryHeap(ordering, xs)`, `push!`, `pop!`, `heapify!`, `isheap`, `nextreme`.
  *Plain from the start:* conversion of a key, count or element to the container's type; generators; `counter(::Type)`; the pairs constructor; the keyword forms `lt`, `by`.
- **E-945, the TOML printer** (`base/toml/printer.jl`), 17: `print_toml_escaped`, `printkey`, `printvalue` at a vector, `DateTime`, `Time`, `Date`, `Bool`, `Integer`, `AbstractFloat`, `AbstractString`, `AbstractDict`;
  `print_inline_table`, `is_array_of_tables`, `is_tabular`, `print_table`, `print(io, a)`, `print(f, io, a)`.
  *Plain from the start:* the test of an `Any` for a valid TOML value and the user's function `f` applied to it (`to_toml_value`); `stdout` as the default.
- **E-946, `Statistics`' core,** 24: `mean(itr)`, `mean(f, itr)`, `mean(f, A)`, `mean(A)`, `mean(range)`, `var(itr)`, `varm(A, m)`, `varm(itr, m)`, `var(A)`, `varm(range, m)`, `var(range)`, `std(A)`, `std(itr)`, `stdm(itr, m)`,
  `middle` at an integer, at a float, at two numbers, at an array, at a range, `median!(v)`, `median(itr)`, `median(A)`, `median(range)`, `median(f, v)`.
  *Plain from the start:* `dims`, `missing`, `Complex`, `Any` elements, numbers given as functions. *The scope:* `Int8` to `Int128`, `UInt8` to `UInt128`, `Float16`, `Float32`, `Float64`; vectors, ranges, tuples.

## Step 1: the file as it stands

- **The check at the bound:** the file included as a checked module (`@warn_not_fully_typed @trait_module`), changed only so that it loads. All its public methods (for the printer, whose one public function is `print`: every function
  made public, and `print` alone beside it). A method passes where every reading of it passes.
- **The alternative:** the same methods, each built with the closed check at the types the original's own tests call it with. Clean: no call to dispatch, no call without a method in the listed owners (`sites`, `nomethods`, `nomethods_reported`).

## Step 2: the port

- **A round:** one commit of the piece's sources, then one run of the check over its trait layer. **Ten rounds at most.** The engine is not run on a piece's code outside a round. Julia's own running of the code (tests, the setting off) is free.
  The surface package is checked by itself; those runs are no rounds, and are logged too.
- **The author** knows the references of the traits and `intro/`, not the engine's source.
- **The behaviour:** the original's tests of the piece run through the plain layer (the original's source with the listed methods forwarding). Tests that call only what is plain count as the plain layer's.
- **The alternative beside it:** in each round the same sources are run at members too, `members.jl` (the closed check, and the engine's rules read at each instance in place of the stand-ins). Its log is not read before the piece's last round.
  **The port's own members:** the types the original's tests use, within the scope; lists in `<piece>/instances.jl`, committed with round 1.

## Step 3: the log of what the engine says

- **An item** is a distinct triple (kind of fault, the function or test the message names, the method of the port that holds the line), counted at its first occurrence. An item seen again after a rewrite is not new.
- **Its class,** the first that fits:
  - **R:** a real error, of the port or of the original: there is a call the signature admits that raises a `MethodError` (or the like), returns outside the declared result, or gives a wrong answer. Two kinds, given apart:
    **R-b**, only that a bound is missing (the call raises at types no one meant); **R-t**, at types the piece means to take.
    For each: does the alternative, at the port's own members, report a fault at that method too, and at which line?
  - **S:** a declaration of Base's (or a standard library's) settles it, and nothing else in the port's code changes but the name called.
  - **F:** a false refusal: the code as written holds at every type the signature admits. Also where I then rewrote it, and also "not yet" on such code.
  - **W:** the code was rewritten, and a Julia author would call the new form as good or better.
  - **X:** the code was rewritten, or a use given up, only to satisfy the engine.
  - What stands unrepaired at the end is classed the same way.
- **Causes:** items with one repair make one cause. The decision counts items; the causes are given beside them, and where the two disagree the report says so.

## What decides

For each piece: P = the listed methods that pass at the end, in every reading of every trait-layer method that serves them, of the listed ones. A listed method left in the plain layer does not pass.

| | per piece | over the pieces |
|---|---|---|
| **For** the check at the bound | P ≥ 80 %, and X + F < W + R | two or three pieces so, and at least one R that is the check's alone |
| **Against** it | P < 50 %, or X + F ≥ 2 (R + W) with X + F > 0 | two or three pieces so, or no R that is the check's alone |
| Undecided | otherwise | say which way each piece leans |

- **"Alone":** the alternative, at the port's own members and with the engine's rules for raises, reports nothing at that method in the round where the item first appears. If the only such items are R-b, the report says that the verdict rests on them.
- If both rows hold, the result is "undecided".
- **S counts for neither.** Given: how many declarations each piece needed, and how many the pieces after it still needed that no earlier one had. The order: containers, `Statistics`, the printer.
- Also given, with no threshold: the lines of the original (code lines of the listed methods and what only they use) against the two layers and the surface; one small loop per piece against the original.

# The second set of criteria, added after the first runs, at the user's question

**The question** (the user, 2026-12-23): "Wasnt the idea to have a fully typed Trait surface around base?" So the check is judged with that surface in place. **When this was written:** step 1 (the files as
they stand) had run and its logs had not been read; no port had been run. The first set stays as it is, and both are reported.

- **The surface.** Rules 21, 22, 23 and 26: a trait module sees `TraitBase` in place of Base. Containers, sorting and strings are planned tiers and not built. So the first set, and the first test, measure in part how far that surface is.
- **What changes in the port:** the trait layer is a module with `surface = …`. Where that option and the engine do not work together is said.
- **The completed surface** (`tier.jl`), one module the pieces share. What a piece needs and `TraitBase` lacks is written as the planned tier would hold it:
  - **in place** where that is possible from outside: a declared signature on Base's own function (rules 22, 23), entered as Base's own are (`Base._declare_base`);
  - **a trait,** where the function's result follows from a contract;
  - **a wrapper** (rule 20's stop gap) only where neither is possible. Each says why.
  - One declaration is one signature with its result, or one operation of a trait, or one wrapper. A membership of a type of Base's in a trait is counted apart.
- **Soundness:** Base's own methods must lie within each declaration. Tested as Base's gate `n86_base_declared` tests its own. One that Base breaks is a result and is listed. A declaration that could not be stated soundly is listed with the reason.
- **Broadcast** counts as surface if a declaration can state it; if none can, the report says why.
- **The order** of the pieces: containers, TOML, `Statistics`.
- **A round** is as before: one commit of the port and the surface, one run. Ten at most.
- **What decides:** the same table as in the first set, with P, R, W, X and F taken **with the surface completed**. S still counts for neither.
  Beside it: P of the last round's sources with today's surface (`TraitBase` alone, nothing of `tier.jl` declared).
- **New questions, no threshold:** how many declarations each piece needed; how many of them an earlier piece had brought; which could not be stated soundly, and why. Is the surface finite work or an open end?

## Added after the second set, before any port was run: whose property "fully typed" is

The user (2026-12-23): "In general fully typed should be a property of the package. It shouldn't change because another fully typed package adds a member. But it could change if a not fully typed package adds a member."

- **Counts and thresholds stay.** The report's question changes: not which of the two is the gate, but whether the check at the bound is practical on ported code with the surface completed, what the surface costs, and what a check at members adds beside it.
- **One probe, no threshold,** at the end state of the containers: a second fully typed module adds a member; then a module that is not fully typed adds one that breaks the contract. Does a verdict of the port change in the first case? Does anything say so in the second?

# The results

*(none yet)*

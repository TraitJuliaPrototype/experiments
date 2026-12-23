# arch: two tests of the check at the bound against its alternative (E-935 to E-938)

The report they serve: `writeup/reviews/2026-12-23-check-against-its-alternative.md` (design repository, branch `arch`).

- **The choice under test.** The bounds check's engine reads each public entry once at a stand-in and promises for every member. **The alternative:** declared
  signatures, and each entry built (the closed check, "0 dynamic calls") at each member where the membership is declared.
- **Builds, read only:** julia 21a661647d (`wt/t527-julia`), TraitWorld 014af5b (`wt/t527-tw`).

# The criteria, committed before the first run

*Nothing between this line and "The results" is changed after the first run. A rule added later is a new hypothesis, and is labelled so.*

## Test A: `Statistics`, written without knowledge of the engine (E-935, E-937, E-938)

- **The unit:** a public method: a method of an exported function as written in the source (47: `mean` 6, `mean!` 1, `var` 3, `varm` 5, `std` 2, `stdm` 2,
  `cov` 4, `cor` 4, `middle` 6, `median!` 2, `median` 4, `quantile!` 5, `quantile` 3). Its keyword method and its default arguments belong to it. It passes where every
  reading of it passes.
- **Setting:** the source included in a session as a module in `@warn_not_fully_typed @trait_module`. Changed: only what that needs, listed.
- **Classes,** each non-passing method by reading, by the largest thing it still needs, in the order (a) < (b) < (c) < (d); all it needs is listed:
  - **(a)** a declaration of Base's (or LinearAlgebra's) is missing. A trait of Base's that the author would name and that does not exist is (a) too.
  - **(b)** a signature: an argument's bound or a result. A bound is (b) if every type that `Statistics`' own documentation and tests call the method with is a member, or can be
    made one by `@implement` with no change of its behaviour. A bound that shuts one of them out is **(d)**.
  - **(c)** a fallback line: a method that throws, for the types a helper does not take.
  - **(d)** a change of the API or of the code's shape: which, and whether a Julia author would accept it.
  - **(e)** a false refusal: the code as written holds for every type at the bound, by a rule the engine has, and it says no. **(f)** a real error of `Statistics`.
  - A construct the engine calls "not yet" is classed by what an author would have to do today: write it otherwise is (d); a declaration missing is (a).
- **Then** a copy with only the signatures of (b) written (E-937): how many pass. Each message is judged in a word: *leads* (it names the line and the bound or result to
  write), *names* (the right line, not what to write), *misleads* (another line or another cause).
- **Against the design (either):**
  - A1: with (a) set aside, more than a quarter of the 47 (12 or more) are (d);
  - A2: fewer than half (23 or fewer) pass with signatures alone. Two counts: *strict*, those that pass; *surface set aside*, those that pass or are held by (a) alone.
    The strict count below half with the other above it says that the surface is what is missing, not that the rule is wrong.
- **Saturation (E-938):** the distinct functions of Base that the faults of the 47 name as undeclared at an open value, and how many of them are among those that the
  faults of `TableCore` and `ODECore` name (the engine's own runs, `../ne10/logs/cores-c5.log` or a run on this build). No threshold; "about as many new ones as the first
  package" is test 3 of the review of 2026-12-23.

## Test B: who catches an error (E-936)

- **The rows.**
  - The must-refuse corpus: the 246 rows whose expectation is not `:pass`, each classed by reading before any run in `classes.txt`: 72 *real*, 83 *dup* (a real mistake, the same as another
    row's, changed only in how it reaches the engine), 91 *contrived*. The 72 are sampled to 60 with a fixed seed (`sample.py`, `sample.txt`).
  - Open issue 273's five patterns and four further ways of the review of 2026-12-09 (C1 to C9, `rows.jl`), written here.
  - Twelve composing failures of a kind Julia's ecosystem has had (O1 to O12, `rows.jl`), written here before any run.
- **Every row has a repaired twin** (`rows.jl`): the lines at which a repair can be made, and one repair. A catcher that refuses the repaired row as well has told nobody anything.
- **The catchers:**
  1. **engine:** `check_bounds` at the end of each checked module.
  2. **alternative:** each entry of each checked module through `fully_typed` (the closed check) and its declared result, at
     - *strict:* its own signature where that is concrete; each member, declared where the check runs, of a trait; each declared concrete subtype of a package's own abstract type; the box;
     - *battery,* only at a variable or argument with no trait: `Int`, `Float64`, `String`, `Symbol`, `Nothing`, `Vector{Float64}`, `Tuple{Int,Int}`, `typeof(abs)`, `typeof(string)`,
       in a container also `Union{Missing,Float64}`, the module's own exported concrete structs; a count at 0 to 3; two variables at the same type and at `(Int, Float64)`, `(String, Int)`.
       No declaration asks for these. It is what a careful author might try, an upper bound.
     - A member declared in another package is built where one of the two packages depends on the other; else nobody builds it before the program.
     - Methods Julia calls on its own (`__init__`, `@ccallable`) are entries of both.
  3. **program:** `fully_typed(main, (Vector{String},))`, in a session. Each program reaches the error by construction.
  - What a declaration refuses by itself (`@implement`, `check_declared`) counts for 1 and 2 alike.
- **Caught:** refused as written, and the repaired twin is not refused by the same catcher (for 2: not at the same instance). For the engine: at least one fault that is not "not yet", or a "not yet" that the
  twin does not have. *Either way:* both refused; a *sensitivity* count adds those either-way rows where the row has a fault at a repair line that the twin has not.
- **Who receives it:** the author of the module whose check speaks; the program's author for 3. **At a line its author can act on:** the receiver owns a repair line, and the report names a repair line.
- **Thresholds,** over the rows (corpus, C and O together; also each apart), rows where no catcher and no run fails excluded and listed:
  - **For the engine (either):** F1, it alone catches a third or more. F2, it "names a clearly better line" in a third or more: it reaches the owner at a repair line, and neither 2 (strict) nor 3 does.
  - **Against:** 2 (strict) and 3 together catch nine in ten or more, and at a line their author can act on in nine in ten of those.
  - Neither: not decided. F1 and F2 are read with "alone" against 2 (strict) and 3; the battery's effect is given beside it.
- **The choice of rows favours the engine:** the corpus was written to test it, mostly at unbounded variables, where the alternative has no member to build. It favours the program's build too: each program reaches
  its error. The O rows use traits with declared members where the case allows.

# The results

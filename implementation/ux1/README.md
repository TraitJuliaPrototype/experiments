# E-971, stage ux1: the first user's session, from a CSV file to a binary

The plan and its criteria: [`writeup/plans/2026-12-24-one-session.md`](../../../writeup/plans/2026-12-24-one-session.md). A session at the real prompt loads a CSV file, plots a histogram, fits a decay per group, solves an ODE with the fitted parameters, plots data and model, changes the model, and builds a binary of the workflow. Nothing was repaired: the stage's product is what a user meets.

**Build:** julia `next` 62d9fc68ef (`wt/ops-julia2`), TraitWorld 68f0c7b, TraitCSV 094dcb2, TraitTables e1ec1f4, TraitMakie 1888698, TraitDifferentialEquations 21797a5. **Baselines:** Julia v1.13.2 (`julia-vanilla`) with CSV, DataFrames, CairoMakie, OrdinaryDiffEqTsit5; Python 3.12 with pandas 3.1.2, matplotlib 3.11.2, scipy 1.18.1. Shared compute nodes, 70 to 100 of 128 cores in use by others; medians of three fresh sessions after a warm-up, images written. Two settings: `off` as shipped, `on` with the bounds engine.

## 1. The criteria

| Criterion | Result | |
|---|---|---|
| No line only for the check or the build; the schema stated once | **Missed.** About 20 of the final session's 77 lines, and parts of four more (§3). The schema is written twice: the reader's candidate types, and each column's type | `sessions/final.jl` |
| Load and table within 2 s of Julia's start | **Met on a repeat, missed in the timed sessions.** 1.22 s (`off`), 1.27 s (`on`), ten sessions each. In the three timed whole sessions (`off`) it was 2.1 to 2.3 s, because `using` took 1.5 to 1.7 s there; a repeat on another node gave 1.2 to 1.5 s again, also right after a build. The cause of the slow three was not found, so the criterion is not safe | `logs/first.log`, `logs/after-build-loads.log`, `logs/final-off-*.tsv` |
| Each later step within 1 s | **Met in the final session:** at most 0.74 s (the solve). **Missed in the first attempts:** the fit took 1.14 to 1.20 s, of it 0.74 s compiling the user's function at cells that may be missing (group B) | `logs/final-off-*.tsv`, `logs/attempt-5-trace.trace` |
| Step 6 compiles only the changed function and its callers | **Met.** Four instances: `decay!`, `simulate`, and two small broadcast functions the new formula uses. Another bin count compiles nothing | `logs/final-off-trace.trace` |
| The binary builds the first time from the session's code, or the refusal says what to write | **Missed.** The code that had run in the session was refused three times (attempts 2 to 4; 9, 5 and 14 calls), and no refusal said what to write. A readable error message took three more refused builds (`variants`, `variants2`) | `logs/attempt-2.log` to `attempt-5.log`, `variants*.log` |
| Built within 60 s | **Met.** 40 s (`off`), 42 s (`on`): the check 13 s, the build 27 s | `logs/final-*.tsv`, `logs/p-split.log` |
| The same output as the session's | **Met.** The text and both PNG files, byte for byte, on three files | `logs/same-output.log` |
| Below 20 MB, starts in 0.1 s | **Met for the file:** 9.5 MB; 0.06 s to a refused file, 0.09 s for the whole run. **It runs only on this machine:** it needs 343 MB of libraries at fixed paths (group F) | `logs/binary-final-off.log`, `logs/closure.log` |
| A wrong schema and a missing file end in one readable line and a non-zero exit | **Missed as a user writes it:** a dump of the error's fields and a trace of about 10 to 20 lines, exit 1. **Met with 14 more lines** in `main` and one helper | `logs/binary-off.log`, `logs/binary-final-off.log` |
| No warning or trace a user could not act on | **Missed.** No warning, but three refusals of 51 to 177 lines (attempts 2 to 4), and the solution printed as 8,017 characters of internals | §4, C and G |

Against the baselines, the same session without the binary: 5.0 s (`off`), against 30.3 s in plain Julia and 1.2 s in Python (`on`: 5.5 s, 4.4 to 5.7). Plain Julia's `--trim` refuses the same program with 1,082 errors after 24 s (`logs/plain-trim.log`); Python has no such step.

With the bounds engine on, nothing on this path changes but the load (0.05 to 0.1 s more) and the build (2 s more): no package of the path is in a fully typed mode (finding 591), and neither is the user's code.

| Input (what was compiled) | `off` | `on` | plain Julia | Python |
|---|---|---|---|---|
| start | 0.47 s | 0.52 s | 0.36 s | 0.04 s |
| 1 `using` | 1.69 s (16); 0.74 s in `first.log` | 2.05 s (16); 0.80 s | 6.03 s (29) | 0.88 s |
| 1 load and show | 0.11 s (14) | 0.11 s (14) | 4.45 s (66) | 0.00 s |
| 2 describe | 0.20 s (14) | 0.20 s (14) | 1.10 s (44) | 0.00 s |
| 2 the histogram, saved | 0.10 s (5) | 0.09 s (5) | 9.47 s (404) | 0.05 s |
| 3 the fits | 0.65 s (21) | 0.66 s (21) | 1.66 s (41) | 0.00 s |
| 4 solve | 0.74 s (24) | 0.74 s (24) | 1.18 s (31) | 0.00 s |
| 5 data and solution, saved | 0.12 s (3) | 0.13 s (3) | 5.12 s (226) | 0.04 s |
| 6 solve again | 0.16 s (4) | 0.16 s (4) | 0.12 s (1) | 0.00 s |
| 6 plot again | 0.01 s (0) | 0.01 s (0) | 0.07 s (0) | 0.05 s |
| 7 one function of a path, run | 0.21 s (17) | 0.21 s (17) | 0.37 s (17) | 0.10 s |
| 7 the binary | 39.7 s | 41.5 s | refused | |
| 8 the session on the second file | 0.03 s (0) | 0.02 s (0) | 0.53 s (3) | 0.10 s |

The whole table: `python3 table.py off on plain python`.

## 2. The final session

The shortest version found that works. The lines `## n: …` are the inputs' names. `sessions/attempt-1.jl` is the session as first written, before anything was run.

```julia
## 1: using
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
## 1: load
t = TraitCSV.read("visit1.csv")
## 2: describe
describe(t)
## 2: histogram
histogram(t; bins) = hist(floats(t, "conc"; skipmissing = true); bins, xlabel = "concentration (mg/L)")
## 2: save
save("hist.png", histogram(t; bins = 30))
## 3: a column of the type it must have
column(t, name, T) = (c = t[name]; c isa T ? c : throw(ArgumentError("the column $name holds other values than expected")))
## 3: the schema
columns(t) = (; group = column(t, "group", Vector{String}), hour = column(t, "hour", Vector{Int}),
                conc = column(t, "conc", Vector{Union{Missing, Float64}}))
## 3: the columns
d = columns(t);
## 3: the fit: a function
# c = c0 * exp(-k * hour): a straight line through log(c), least squares
function fitdecay(hour, conc)
    k = -cov(hour, log.(conc)) / var(hour)
    c0 = exp(mean(log.(conc)) + k * mean(hour))
    return (; c0, k)
end
## 3: the samples of a group
function samples(d, g)
    rows = (d.group .== g) .& .!ismissing.(d.conc)
    return d.hour[rows], Float64.(d.conc[rows])
end
## 3: the fits
fits = [fitdecay(samples(d, g)...) for g in unique(d.group)]
## 4: the right-hand side
function decay!(du, u, p, t)
    @. du = -p * u
    nothing
end
## 4: the simulation: a function
simulate(fits) = solve(ODEProblem(decay!, [f.c0 for f in fits], (0.0, 24.0), [f.k for f in fits]), Tsit5())
## 4: solve
sol = simulate(fits)
## 5: the plot: a function
function fitplot(d, sol)
    fig = Figure()
    ax = Axis(fig[1, 1]; xlabel = "hours", ylabel = "concentration (mg/L)", title = "data and model")
    for (i, g) in enumerate(unique(d.group))
        scatter!(ax, samples(d, g)...)
        lines!(ax, sol.t, [u[i] for u in sol.u])
    end
    return fig
end
## 5: data and solution
save("fit.png", fitplot(d, sol))
## 6: another right-hand side
function decay!(du, u, p, t)
    @. du = -p * u / (1 + u / 20)      # saturates at high concentrations
    nothing
end
## 6: solve again
sol = simulate(fits)
## 6: plot again
save("fit.png", fitplot(d, sol))
## 6: more bins
save("hist.png", histogram(t; bins = 60))
## 7: one function of a path
function analyze(path)
    t = TraitCSV.read(path; types = (Int[], Union{Missing, Float64}[], String[]))
    d = columns(t)
    fits = [fitdecay(samples(d, g)...) for g in unique(d.group)]
    sol = simulate(fits)
    save("hist.png", histogram(t; bins = 60))
    save("fit.png", fitplot(d, sol))
    for (g, f, c) in zip(unique(d.group), fits, sol.u[end])
        println(g, ": c0 = ", round(f.c0; digits = 3), ", k = ", round(f.k; digits = 4), ", after a day ", round(c; digits = 3))
    end
end
## 7: it runs
analyze("visit1.csv")
## 7: a main
function main(args::Vector{String})
    try
        analyze(args[1])
        return 0
    catch e
        if e isa ArgumentError
            println(stderr, "decay: ", e.msg::String)
        elseif e isa SystemError
            println(stderr, "decay: ", e.prefix, ": ", Libc.strerror(e.errnum))
        else
            rethrow()
        end
        return 1
    end
end
## 7: the binary
make_executable(main, "decay")
## 8: the second file, the binary
run(`./decay visit2.csv`)
## 8: the second file, the session
analyze("visit2.csv")
## 8: a file with no missing cell
run(ignorestatus(`./decay full.csv`))
## 8: the wrong schema
run(ignorestatus(`./decay wrong.csv`))
## 8: the wrong type
run(ignorestatus(`./decay wrongtype.csv`))
## 8: no file
run(ignorestatus(`./decay none.csv`))
```

## 3. From the first attempt to the final session

| The first attempt | The final session | Why | Group |
|---|---|---|---|
| `@. du = -p * u` ends the right-hand side | then `nothing` (2 lines) | `solve` raises `TypeError` | E |
| `sol[i, :]` | `[u[i] for u in sol.u]` | not in the library | H |
| `scatter!(…; label = g)` | no legend | not in the library | H |
| `using TraitCSV, …` | also `TraitWorld`, added to the environment | `make_executable` is TraitWorld's | I |
| `t["conc"]` | the helper `column`, the schema `columns(t)`, `d = columns(t)` (4 lines) | the build does not know a column's type | A |
| `TraitCSV.read(path)` | `…; types = (Int[], Union{Missing, Float64}[], String[])` | a file with no missing cell has another type | A |
| `conc[rows]` | `Float64.(conc[rows])` | the cells left are still typed as maybe missing | B |
| `map(groups) do g … end` | a function and a comprehension | the build does not know `map`'s element type | D |
| `main(args) = (analyze(args[1]); 0)` | `try … catch` with a branch per error type (14 lines) | an error prints as a dump | C |
| `sprint(showerror, e)`, then `e.msg` | `e.msg::String` | refused, twice | C |

Each change was undone alone and asked again (`ablate.sh`, `logs/ablate-off.txt`; the same verdicts with the engine on). The check passes three of them undone, and each program is then worse when it runs: without the reader's `types` it refuses a right file, without `nothing` it raises on every file, and with `t[name]::T` in place of the helper it ends in a dump.

What the build took without a word: string interpolation, `@printf`, `sort`, a `Dict` of fits, `parse(Int, args[2])`, writing a file with `open … do`, `println` of a named tuple and a vector, `sol(24.0)`, printing the table and its summary.

## 4. The frictions, by the rule or the missing part that causes them

Ranked by weight for this user. "From memory" marks what is said of another language without a source at hand.

### A. A column's type is decided by the file, not by the program (735)

- **Smallest program:** `t = TraitCSV.read(path); unique(t["group"])`. It runs; the build refuses it: `unique(::Column)`, "its argument types are not known when compiled" (`logs/attempt-2.log`).
- **The refusal does not say what to write.** It says "give the values concrete types (a typed field or container, a function barrier)". What works is `t["group"]::Vector{String}`, or a function whose signature states the types (`schema-in-a-signature`). A struct of typed fields, the advice taken literally, is refused (`schema-in-a-struct`).
- **A right file is refused by the binary.** With `conc::Vector{Union{Missing, Float64}}` stated, a file of the same schema in which no cell is missing ends with "the column conc holds other values than expected" (`full.csv`; an earlier final session, commit 8a69aea6, `logs/binary-final-off.log` there). The reader takes the first type whose cells all parse, so the data decides. A `conc` that holds whole numbers only becomes `Vector{Int}`, by reading.
- **The way round is half there.** `types = (…)` as a tuple fixes it (`logs/p-types-given-as-a-tuple.log`). The vector that the docstring shows is refused by the build: `addtype!(::Vector{CSVColumn}, ::Vector)`. The list says nothing about which column has which type.
- **Weight:** every program over a table meets it. It is the only friction that makes a finished binary wrong on a right file.
- **Known:** no.
- **Others (from memory):** Rust reads rows into a struct that derives `Deserialize`, `conc: Option<f64>`; the error names the row and the field. Swift does the same with `Codable`. Mojo has no settled answer that I know of. In all of them the schema is one type, written once.
- **The repair I see:** the schema is a type, and the reader takes it: `TraitCSV.read(path, Visit)` with `struct Visit; group::String; hour::Int; conc::Union{Missing, Float64}; end`. The table's type then carries it, so `t.conc` has a known type in a session and a build. A cell that does not parse raises an error that names the column, the row and the cell. `read(path)` stays for looking, and prints the struct to paste.

### B. What a filter established is not in the type (736)

- **Smallest program:** `log.(conc[.!ismissing.(conc)])` at `conc::Vector{Union{Missing, Float64}}`: `Union{Vector{Missing}, Vector{Union{Missing, Float64}}, Vector{Float64}}` (`probes/map-type.jl`, `logs/p-map-type.log`).
- **In the session** it costs time: the user's `fitdecay` compiles in 736 ms at such cells and in 178 ms at `Float64` (`logs/attempt-5-trace.trace`, `logs/final-off-trace.trace`). That is the only step that missed 1 s.
- **In the build** it is a refusal: the fit's named tuple has fields that may be missing, so its vector has no known element type (attempt 3; `missing-not-converted`). The message names `_similar_for` and `Base.Generator`, never `missing`.
- **Weight:** every column with gaps.
- **Known:** no. Plain Julia types it the same way.
- **Others (from memory):** Rust's `filter_map` and `flatten`, Swift's `compactMap` and `if let`: dropping the empty ones and changing the type are one operation.
- **The repair I see:** the same here. The table library gives rows without gaps with the type to match (`dropmissing(t, :conc)`), typed through the schema of A. DataFrames has the function; the port's table does not.

### C. A program's errors (737, 738)

- **Smallest program:** `main(args::Vector{String}) = (read(args[1], String); 0)` on a missing file prints `Base.SystemError(prefix="opening file \"none.csv\"", errnum=Int32(2), …)` and 16 lines of frames (`logs/binary-off.log`). For a column of the wrong type it prints the column's cells, one per line.
- **The usual handler is refused:** `sprint(showerror, e)`, since `e` is `Any` (`logs/variants.log`, 7a). So is `println(stderr, e.msg)`, since `ArgumentError`'s `msg` is declared `AbstractString` (7b). What builds is a branch per error type and `e.msg::String`.
- **`@error` prints nothing in the binary** (738; `logs/variants2.log`, 7e): the program ends with exit 1 and no text. The build says nothing about it. Open issue 181 lists "logging off" among the build script's replacements; that a program loses its messages is not recorded.
- **Weight:** every program, on its first wrong input.
- **Known:** in part: open issues 181 and 212's line on reduced printing, and `comp`'s row on `showerror`.
- **Others (from memory):** Rust's `main` returns a `Result`; the error is printed by its `Debug` and the exit is 1, and `Display` is the trait a handler prints by. Swift prints an error that leaves `main`.
- **The repair I see:** a contract for showing an error, `showerror(io::IO, e)::Nothing`, with every exception type of Base a member, `msg::String` in Base's own. A build then branches over the errors the program can raise. The program's entry prints that one line and exits 1; the frames come when asked for. `@error` prints through the same path, or the build refuses it.

### D. Whether a program builds depends on where inference stops (739)

- **Smallest program:** `f = map(g -> cov(h, c), groups)`, then a use of `f`'s elements. `map` returns `Vector`. The comprehension `[cov(h, c) for g in groups]` returns `Vector{Float64}` (`probes/map-nested.jl`, `logs/p-map-nested.log`). Plain Julia v1.13.2 gives the same two answers.
- **Why, as far as read:** `cov` uses `map` itself, and inference widens a recursion through the same function. A `map` inside `sum(map(…))` does not trigger it, so the depth matters too. Not located in the compiler.
- **What the user sees:** 14 refused calls in terms such as `Base._iterator_upper_bound` and `φ (%33 => %32)`, none at the word `map` (attempt 4). I found the cause only by taking the program apart (`probes/map-*.jl`, `logs/p-map-*.log`).
- **Weight:** rarer than A to C, and the worst to find: nothing in the user's code is wrong.
- **Known:** the class (open issue 273, pattern 3), not this case.
- **Others:** Rust states the result in the signature, `map<B, F: FnMut(Self::Item) -> B>` (from memory), so no limit of an analysis decides it.
- **The repair I see:** `map` gets a declared result: the elements are what the function returns at the vector's element type. It is the first row the typed surface of Base should have.

### E. A function called for its effect must end with `nothing` (740)

- **Smallest program:** `f!(du, u, p, t) = @. du = -p * u; solve(ODEProblem(f!, …), Tsit5())` raises `TypeError: in Callable, in end the function with `nothing`, …` (`logs/attempt-1.log`).
- **The message is good:** it says what to write. But it comes at `solve`, not at `ODEProblem` or the definition, with a trace of ten frames; and the first right-hand side of nearly every SciML tutorial ends so.
- **The build's check passes it,** and the binary raises on every file (`logs/built-rhs-without-nothing.log`). The same with a field that does not exist (`logs/built-a-field-that-does-not-exist.log`): finding 589's class, now with a binary that always stops.
- **Known:** the rule yes (a declared result is asserted, never converted). The cost to a user, no.
- **Others (from memory):** Swift accepts a one-expression closure where `Void` is expected and drops the value. Rust refuses at compile time and suggests the semicolon.
- **The repair I see:** `Callable{A, Nothing}` says the function is called for its effect, so its result is dropped, as in Swift. No information is lost: the caller stated that it reads none.

### F. The binary cannot be given to anyone (741)

- **What happens:** the 9.5 MB file maps 343 MB of libraries: 125 MB LLVM and 71 MB of Julia's code generator, which a trimmed program does not use, and the rest from this Julia's build tree and this depot, at absolute paths. With another depot path it stops in `Libiconv_jll`'s start (`closure.sh`, `logs/closure.log`).
- **Weight:** "a binary that runs on other files" is met; "for a colleague" is not, and nothing says so.
- **Known:** no entry found.
- **Others (from memory):** Rust links statically; Swift has `-static-stdlib`. Julia's own JuliaC has a bundle option.
- **The repair I see:** `make_executable(main, path; bundle = true)` puts the libraries beside the program, with relative paths, and leaves the code generator out. Without it, one line says that the program needs this Julia.

### G. What a refusal and a value look like (742 to 745)

- **A refusal is long and names the wrong thing (742).**
  - 51 to 177 lines at the prompt, one cause repeated up to 14 times with the same advice.
  - `println(stderr, "decay: ", e.msg)` is reported as "argument 1 is IO, the global `Main.stderr`, which is not constant". The cause is argument 3: with `e.msg::String` the line builds (`logs/variants.log` 7b, `logs/variants3.log`).
  - A misspelt function is "the global `Main.colums`, which is not constant", not "not defined" (`logs/ablate-off/a-function-never-written.log`).
  - Several lines call TraitWorld's own methods "a pirate's".
- **Hints that mislead (743):** `hist(t["conc"])` advises `@implement Sample Vector{Union{Missing, Float64}}`, a membership the user does not own; `scatter` with a missing cell says that `Missing` is no `MarkerShape` (`logs/habits.log`). What helps is `floats(…; skipmissing = true)`.
- **Values print as their fields (744):** a figure, a summary (`ColSummary("group", "String", 1000, false, NaN, …)`), a problem (1,168 characters), a solution (8,017 characters). Compiling this printing is most of the solve's 0.74 s: the simulation's own three instances take 99 ms (`logs/final-off-trace.trace`).
- **The prompt compiles its own printing step anew for each type of result (745):** 36 to 72 ms each time, for each new function too. Plain Julia v1.13.2 has it. The prompt could take the value untyped.
- **Others (from memory):** Rust's messages have one cause, the user's line, and a "help" that is code.
- **The repair I see:** one entry per cause, at the user's line, with the code to write where the rule knows it (A's assertion). `show` methods for the four types.

### H. Functions a user of the original packages expects (746)

From `logs/attempt-*.log`, `logs/habits.log` and `logs/habits2.log`:
- **The table:** `t.conc` (the error lists the struct's own fields), `t[rows, :]`, `dropmissing`, grouping, a column of strings with its type (`floats` exists for numbers only).
- **The solution:** `sol[i, :]`, `length(sol)`, `lines(sol)`; `saveat = 1.0` raises a `MethodError` in `Vector{Float64}(::Array{Float64, 0})`; a scalar problem.
- **The plots:** `label` and a legend; `hist` and most plotting functions have no docstring.
- **The repair:** library work. The table's part follows from A.

### I. Nothing tells a user the way (747)

- `TRY.md` and the package READMEs do not show an environment with the four packages, nor one program over them. `make_executable` occurs twice in `intro/`, with no call and no word that TraitWorld exports it. Its docstring is good; one has to know its name.
- The README of TraitCSV says that the first type whose cells all parse is taken. It does not say what that means for a program that is built.
- **The repair:** `intro/` gets this session, once it is what a user would write.

## 5. Ranking, and what to repair first

1. **A**, with B's half in the table library: a schema as a type. It removes 5 of the lines, both refusals that a table causes, and the only wrong answer.
2. **C**: errors. It removes 14 lines.
3. **G**, the refusals (742): one cause, the user's line, the code to write. It decides whether a user gets past anything else on this list.
4. **D**: `map`'s declared result.
5. **E**: drop the result where `Nothing` is declared. Small.
6. **F**, **H**, the rest of **G**, **I**.

## 6. Findings

| ID | What | Known |
|---|---|---|
| 735 | A column's type follows the file's cells: the build refuses its use, and a type stated in the program refuses a right file with no missing cell; the reader's `types` as a vector, its docstring's form, is refused by the build | no |
| 736 | A filter on `ismissing` leaves the cells typed as maybe missing: 736 against 178 ms to compile the user's function, and a refusal that never says `missing` | no; plain Julia has the typing |
| 737 | An uncaught error in a binary prints as a dump of its fields; `sprint(showerror, e)` and `println(e.msg)` are refused | in part (181, 212) |
| 738 | `@error` prints nothing in a binary, and the build does not say so | the replacement is in 181, the effect not |
| 739 | `map` with a function that uses `map` itself (`cov`) has no element type; the comprehension has one. The build refuses the first | the class (273); v1.13.2 has it |
| 740 | `Callable{A, Nothing}` refuses a function whose last expression has a value; the check passes the program, the binary always raises | the rule; 589's class |
| 741 | A binary needs 343 MB of libraries at fixed paths, the code generator among them, and says nothing about it | no |
| 742 | A build's refusal: up to 177 lines, one cause repeated, the wrong argument named, an undefined name called "not constant", TraitWorld's own methods called a pirate's | no |
| 743 | Hints that advise a membership the user does not own, or name an unrelated trait | no |
| 744 | `Figure`, `ODESolution`, `ODEProblem` and `ColSummary` have no `show`: up to 8,017 characters, and most of the solve's 0.74 s | no |
| 745 | The prompt compiles its printing step per result type, 36 to 72 ms | v1.13.2 has it |
| 746 | Functions missing in the table, the solution and the plots (H) | no |
| 747 | No page shows the way from a file to a binary | no |

748 and 749 are not used.

## 7. How to run it

From the workspace root, on a node (`tools-local/onnode.sh -c 4 -- …`). The trees: `wt/ux1-root/` (the packages at their heads, `work/`, `work-on/`, `work-plain/`), the depots `wt/ux1-depot-{off,on,plain}`, Python in `wt/ux1-pyenv`.
- `images.sh` writes the package images (`SET=off|on`): 34 s and 59 s.
- `run.sh <label> <session>` types a session into a real prompt through `prompt.py`, which times each input from Enter to the next prompt. `TRACE=1` counts what is compiled.
- `same-output.sh`: the session's output against the binary's. `measure.sh off|on|plain|python`, `table.py`, `first.sh`, `after-build.sh`, `loads.sh`: the timings. `binary.sh`, `closure.sh`: the binary. `ablate.sh`, `variants-built.sh`: one line changed at a time. `plain-trim.sh`: plain Julia's build.
- `gendata.py` writes `data/`.

**Limits.** The sessions are typed by a script that knows the next input; reading and thinking are not timed. `python.py` puts each function on one line, since Python's basic prompt takes no paste. The Python and plain sessions run the same task with their own libraries, whose features are far wider. The other languages' behaviour marked "from memory" was not checked against a source. Nothing was profiled by sampling: the step over its time (the fit) was read from the compile trace, and the slow `using` could not be reproduced.

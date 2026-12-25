# A simpler Julia: my picture, before reading the others' (E-992)

Written from the goals, the rationale, the introduction, the references as needed, the dossier (E-991) and the code:
julia `next` 580bb7066a, TraitWorld 5df2936, plain v1.13.2. Not read before this was committed: the architecture
review, its judge's probes, the plan of one session, the session notes, the findings list, the alternatives and the
lessons. Numbers marked *census* and *tails* are this stage's own first runs (`logs/`); the review says what they
do and do not show.

## 1. Where the weight is

Julia keeps things: compiled code, answers about types, package images, cache files. Each thing kept can go stale,
because **anything loaded later may change anything kept earlier**. So each kept thing has a guard, and the guard is
a mechanism of its own:

| What is kept | What can make it stale | Its guard |
|---|---|---|
| a compiled call | any method defined later | edges, backedges, the scan at each definition, worlds |
| an answer "this type is not in this trait" | any membership declared later | absence edges, cells, the walk and the replay at each membership, the world of a question |
| a package image | any package loaded before it | every edge looked up again at each load |
| a cache file | any change of source, dependency, flag or preference | up to ten candidates per package, each opened, parsed and checked for staleness |
| the verdict "this program builds" | any member the program adds | inference of the whole program by closed rules, in rounds, in the session and again in the build |

The prototype shows that the first column can be made safe. It proved a theorem (only an owner, or a pirate, changes
a fact) and measured it (no instance in the deep class is ended by an unrelated load). **But it kept every guard, and
added the second row's.** Of the 27,813 lines added to Julia, the mechanisms that guard answers which change over time
(memberships declared, activated and ended; absences; invalidation and lookup; the member check's queue; the closed
build's rounds) are about 12,400 by the dossier's own table. Plain Julia's guards are still all there below them.

The picture below turns this round: **make what is kept true by construction, then delete its guard.** The guards
stay only where a person edits code under a running session, which is a different activity with a different budget.

## 2. Three ideas

### Idea 1. Loading only adds

*A load never changes what code that does not name the loaded package does.*

Four rules give it. Three exist in the design as options or defaults for trait modules. Here they are the language.

1. **Only owners define.** A method names a function or a type of its definer. A membership is declared by the
   trait's owner or the type's. A pirate is refused where it is defined, always. (Today: followed by default, refused
   under strict mode.)
2. **Internals are sealed.** A function a package neither exports nor declares `public` takes methods from its
   owner only. (Today: the default for trait modules and Base.)
3. **A package is closed when its load ends.** Nothing is added to it afterwards, except by its own extension, or
   in development (rule D below). (Today: Julia refuses evaluation into a closed module while precompiling, and
   warns otherwise.)
4. **Every definition is new with its unit.** A package's definition names something the package defines. An
   extension's definition names something of a trigger. On a function it does not own, a method names a *type* of
   its definer; a trait of its definer is not enough. (New. It is Rust's orphan rule with its clause for blanket
   implementations, and Cargo's rule that a feature only adds.)

**Rule D, development.** The prompt (`Main`), a package under Revise, and `Core.eval` into another module are
development. There the present machinery works as it does: edges, backedges, worlds. It is the only place where it
works. A loaded image's backedges are put in when the first development event needs them.

**What follows, each a deletion:**
- *No invalidation at a load.* A method or membership of a new unit names something no earlier code could name. So
  the scan at each method's activation (plain `jl_method_table_activate`: a type intersection per specialization of
  each method it meets) and the walk at each membership have nothing to find. They are skipped by rule, not run and
  found empty.
- *No validation of an image at its load.* An image's code rests on facts whose stakeholders are its dependencies.
  The cache key already says their builds are the ones it was compiled with. Nobody else may change a fact. So
  `insert_backedges` and `verify_call` are not run at a load. In a plain load they and the activation are about 40
  to 60 % of the CPU time (dossier §4.5; evidence E-185).
- *No absences.* "T is not in X" is final once the owners of T and of X are closed and their joint extension, if
  any, is loaded: nobody else may declare the pair. Before that, the answer is not folded. So no absence edge, no
  cell, no world of a question, no replay for a negative. *Census:* the session with the four ports loaded holds 103
  absence edges in 109,311 code instances.
- *The two tiers of G2 become one,* and its list of exceptions shrinks to rule D.
- *A cache is found by its key.* What an image rests on is its source and the keys of its dependencies. So the key
  can be computed before the file is opened, and a file that exists under its key is valid. The search over
  candidates and the staleness check go, for every package that is not under development.
- *The session store, the kept checks and the images are one store,* since each entry is valid wherever its key
  matches.

### Idea 2. A declaration is the whole boundary

*Code on one side of a declaration rests on the declaration, never on what is behind it. Each side is checked once,
where it is written.*

This is the design's fully typed packages, taken as the architecture and not as a layer on top:

1. **One check.** A method's body is checked once against its declared signature and its variables' bounds. A
   membership is checked once against the contract, for a family (`Vector{T} where T`) with `T` open. An
   instantiation never checks again. (Rust's rule. Today: five checkers. The member check runs at each first use,
   as a C++ template's does; the package check infers at stand-in types; the bounds engine is a second
   interpreter; the program's check infers the whole program in rounds; the trim verifier reads the result.)
2. **The check stops at a declaration.** A call of a declared function is typed by the declaration. The callee is
   not inferred. So a program's check reads the program's own code, and a package's check its own.
3. **A value known only by its trait is called through a table.** The table of a (type, trait) pair is made where
   the membership is declared, and lives in that package's image. The caller's compiled code is the same whoever
   the members are. (Rust's `dyn`, Swift's witness table. Today: a split over the first four candidates in a
   session, over every member counted in a build, with the callers inferred again when the count grows.)
4. **Declared signatures say what an image holds.** No workload is needed for a typed package.

**What follows:**
- *The verdict "it builds" is local.* It needs no inference of the whole program: not in the session, not kept
  across sessions, not again in the build.
- *A build has no rounds.* What a binary holds is found by one walk from `main`: the code reached, and the tables of
  the pairs whose type the reached code turns into a value of the trait. Members are not counted, flows are not
  followed, nothing is inferred twice.
- *The member check's queue goes,* with its waits and leases: nothing is checked at first use.
- *Stand-ins go:* one engine reads a variable as a variable.

### Idea 3. One set of rules, from the prompt to the binary

*Code is compiled the same way wherever it ends up.*

1. **A binary is linked, not compiled again.** With idea 2, fully typed code is compiled in a build exactly as in a
   session. So a build takes the images' machine code and adds the program's own. The second inference of every
   package by closed rules goes, and with it the image per set of packages that the quick build prepares.
2. **One policy.** Code depends on the method table only through facts, everywhere. Speculation over a sealed
   function's methods stays, since it is a fact. Speculation over an open function at an abstract type goes; a
   declared result takes its place.

Part 1 can be had now. Part 2 is the far end and is conditional. *Tails:* under today's setting `all`, plain code
that is not fully typed runs 8 to 27 times slower in four of thirteen small workloads. Sealing the script's own
functions brings one back to plain speed. The profile puts two others on patterns that are not the rule's
(`return_type` run at each call in Base's `Stateful`; a run-time site that costs about 700 ns). So the rule's own
cost is smaller than the raw numbers, and it is not yet separated. Until Base has its declared surface, two
policies stay, and the deletion (the policy per method, the G2 bit, the deep class, the second system image) waits.

## 3. A session under them

- **Install.** Pkg resolves, and computes each package's key from its tree and its dependencies' keys.
- **Precompile.** A package's image holds its methods at their declared signatures, its members' tables, and the
  verdict of its check. Errors against a contract come here, at the line.
- **Start, `using`.** An image found by its key is mapped. Its methods and memberships are added. Nothing is
  scanned, verified or ended.
- **The first call.** Package code is in images. The prompt's own code is compiled as now.
- **Defining and redefining at the prompt.** Development: edges and backedges, as now. A redefinition ends the
  prompt's code that rested on it, as now. It cannot be a pirate.
- **Editing a package.** Development for that package and what names it: its key changes, its dependents' entries
  are stale by key, and in the running session their backedges are put in and used.
- **A second session.** The same keys, the same files, plus what the first session added to the store.
- **Tests.** The same images (not shown; see the review on cache flags).
- **A binary.** The check of `main` is local. The build links.

## 4. What no longer exists

For a user: invalidation at a load; piracy; a load that changes what loaded code does; workloads for typed
packages; the default and the strict tier; a build that fails after the session said it would work.

In the implementation, largest first (sizes: the dossier's table, a reading of names):
- memberships' walk, replay and removal; absences; cells; the world of a question (most of 3,960 + 1,401 lines);
- the closed build's rounds, members by use, flows, saturation (2,125), and the program's check as rounds (most of 921);
- the member check at first use, its queue, waits and leases (1,752 + 181 in Julia, 1,825 in the library);
- the split in inference and in the inliner (about half of 2,797);
- of the two check engines one, and the stand-ins (6,127 or 6,689 in the library; 1,689 of stand-ins);
- validation and activation scans at a load (plain Julia's own: `reinfer.jl` 660 lines, most of
  `jl_method_table_activate`), kept for development only;
- the staleness search in `loading.jl` (about 600 lines) for packages not under development;
- at the far end: the policy per method, the G2 bit, the deep class (1,579), and the second system image.

## 5. What I am least sure of

- Whether rule 4's last clause (a trait of yours is not enough on a function you do not own) costs the ports more
  than it saves. It forbids `Base.show(io, ::MyTrait)`.
- Whether not folding a negative before both owners are closed loses anything that matters. The census says 103
  edges; it counts images after a load, not a working session.
- How much of real packages rule 1 refuses. The census on upstream's packages is the first number.
- Whether images' machine code can be linked into a small binary without a second compile.
- Part 2 of idea 3.

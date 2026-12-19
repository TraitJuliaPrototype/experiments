# w197-review: the Opus review's probes of stage w197 (W-197, open issue 312; E-638, E-639)

The fresh Opus review of W-197 before its merge: the library's module, whose `__init__` Julia runs where a process that
writes an output that is not incremental loads it (compiler §10.1), and a failed member refused and named by a closed
build (compiler §7.6; traits §16). The review itself: `writeup/reviews/2026-12-19-w197.md` in the design repository,
branch `w197-review`.

- **Heads:** julia `w197` d5d6167518 (`wt/w197-julia`) with TraitWorld `w197` c5445ac (`wt/w197-tw`), against julia
  `next` fe608c8e02 (`julia-next`) with TraitWorld `unified` 929d206 (`TraitWorld/`). The stage's experiments `w197`
  6fcc9a1e (this branch is off it).
- **Where:** compute nodes csp14c01 and csp14c02 (partition `priority`, QoS `standby`), 4 cores each, one run each; the
  load of the shared nodes is in each log's header.
- **Depots:** `wt/w197-review-depot/<run>` stacked before the workspace's depot. The binaries `locate.sh` keeps are in
  `wt/w197-review-bin/` (not committed).

## How to run

From the workspace root, `source env.sh`; each on a compute node (`tools-local/onnode.sh -c 4 -m 16G -t 1:00:00 -- …`):

    bash experiments/implementation/w197-review/ways.sh <label> <julia tree> <library tree> [prog ...]   # E-638, logs/ways-<label>.log
    bash experiments/implementation/w197-review/sessions.sh <label> <julia tree> <library tree>          # E-638, logs/sessions-<label>.log
    bash experiments/implementation/w197-review/sessions2.sh                                            # E-638, logs/sessions2-{fix,next}.log
    bash experiments/implementation/w197-review/sysimg.sh <label> <julia tree> <library tree>            # E-638, logs/sysimg-<label>.log
    bash experiments/implementation/w197-review/sysimg2.sh <label> <julia tree> <library tree>           # the same, --compile=min
    bash experiments/implementation/w197-review/sysimg3.sh <label> <julia tree> <library tree>           # the same, an image with native code (-c 8)
    bash experiments/implementation/w197-review/locate.sh <app> <label>:<julia tree>:<env>:<variant> ... # E-639, logs/locate-<app>.log
    bash experiments/implementation/w197-review/symbols.sh                                              # E-639, logs/symbols.txt (login node, seconds)
    bash experiments/implementation/w197-review/checks.sh <label> <julia tree> <library tree>            # E-639, logs/checks-<label>.log
    bash experiments/implementation/w197-review/sagc.sh                                                 # E-639, logs/sagc-*.log

- `prog/`: the programs. `direct.jl` is the stage's `faultmember.jl`; `split.jl`, `splitmethod.jl`, `unused.jl`,
  `box.jl`, `forwarder.jl`, `callable.jl` reach a member whose check fails in other ways; `splitgood.jl` has members
  that hold only; `start.jl` prints what a binary has of the library's state; `boxsession.jl`, `boxsession2.jl` are
  session probes; `sysbuild.jl`, `sysafter.jl` the system image's.
- `tdriver.jl`: a trimmed build's driver that times the phases of the build's process (the packages' load, the build
  script with the program and its replacements of Base's methods, the output's compile as the rest) and switches one
  part of the library's work off (`W197R_VARIANT`: `nomember`, `nocb`, `noimage`, `nodef`), or samples the build
  script's phase (`W197R_PROFILE=<file>`). It then runs the tree's `juliac-buildscript.jl` as it is.
- `env_next/`, `env_fix/`: `../w156/env_demo` and `../w197/env_demo`, their paths moved to this directory.

## 1. The ways a program reaches a member whose check fails (E-638; `logs/ways-{next,fix,next2,fix2}.log`)

`FW{P}` is a member of `Grow` by its pattern, its `gsz` returns `1.5` where `::Int` is declared. Each program as a
trimmed build (`--trim=safe`, the tree's `juliac-buildscript.jl`, which asks nothing: no `trim_program!`), the library
from its image; the binary and the program in a session at three arguments (FW where the program chooses):

| Program: the way | `next`: build; binary | fix: build; binary | Session (both trees) |
|---|---|---|---|
| `direct`: a method at the set at the concrete member | exit 0; `3.0` | refused: `unresolved call: the member FW{Int64} of Grow failed its check` at `gtwice((…)::FW{Int64})` | `ImplementError` |
| `split`: a value stored in a field `g::Grow`, an operation's call at it | exit 0; `MethodError` (at FW, and at GW with one argument) | refused, named, at the store `Place((…)::FW{Int64})` | **`1.5`** |
| `splitmethod`: the same through a method at the set | exit 0 with 2 named warnings (`_declared_disjoint`); `TypeError` | refused, named, at the store | `ImplementError` |
| `unused`: FW only past five arguments | exit 0; `MethodError` at GW (the path taken) | refused, named, at the store | `2` |
| `forwarder`: a trait with `@default_dynamic`, `gtwice(FW(n))` | exit 0; `3.0` | refused, named, at `gtwice((…)::FW{Int64})` | `TypeError` (the box's assertion) |
| `box`: `gsz(Dynamic{Grow}(FW(n)))` | exit 0; **`1.5`** | **exit 0, 0 errors; `1.5`** | **`1.5`** |
| `callable`: `half(n) = n / 2` at `Callable{Tuple{Int}, Int}` (no member check: the box asserts) | exit 0; `2.5` | exit 0; `TypeError` (`_callable_result`), as the session | `TypeError` |
| `splitgood`: members that hold only (GW, HW), stored in a field `g::Grow` | exit 0; `MethodError` | exit 0; **`MethodError`** (`Main.Grow: split with 0 candidates`) | `2`, `3` |

- The fix refuses and names the member on every way but the box. The box made where the operation's call is compiles to
  the member's value in a session too: `boxed(n) = gsz(Dynamic{Grow}(FW(n)))` is `return 1.5`, typed
  `Union{Float64, Int64}`, while the library holds the member's failure (`logs/sessions2-fix.log`). A value read back
  from a field typed by the trait is called dynamically and its result asserted to `Union{Float64, Int64}`, not to `Int`
  (`field(3): 1.5`). On both trees alike.
- `splitgood`: the closed build counts no member by use of `Grow` for a value stored in a field `g::Grow` through the
  struct's constructor, so the binary raises `MethodError` where the session returns; on both trees (deviation C-86, in
  a case its row does not list).
- `start.jl` (`logs/ways-*.log`, `start:`): the binary's start runs `__init__` (the cursor 0), the library's load
  callback is installed once; the binary holds the 53 kept answers of the build's process on the fix, 0 on `next`.

## 2. The library in a system image (E-638; `logs/sysimg-{next,fix}.log`, `logs/sysimg2-fix.log`, `logs/sysimg3-fix.log`)

A process writes a system image (`prog/sysbuild.jl`: the library from its package image, a member used at its top
level); a session starts from that image, and a process started from it writes an output (`prog/sysafter.jl`).

- **The writing process** (`sysimg.sh`, `--output-ji`): on the fix `__init__ ran: true`, `cursor 64 of 64`, `kept
  answers: 1; at Shape: Sq{Int64}=passed`; on `next` `__init__ ran: false`, `cursor 0 of 64`, `kept answers: 0`. So the
  member's answer is made in the writing process and goes into the image.
- **A process started from the `.ji`** compiles all it runs: the session did not end in 900 s on `next`
  (`sysimg-next.log`: `exit 137 after 900 s`); the runs were stopped, and `sysimg2.sh` (`--compile=min`) after 11
  minutes.
- **An image with native code** (`sysimg3.sh`, `logs/sysimg3-fix.log`; written in 103 s at 8 threads):
  - a session started from it: `__init__ ran: true`, every hook installed, `kept answers carried: 1; at Shape:
    Sq{Int64}=passed`, and a method that would break that check is refused (`area(::Sq{Int64}) returning an Int, defined
    after: refused: ImplementError`);
  - **a process started from it that writes an output: no hook** (`hooks: member=none … check_endings=false`), while it
    prints `__init__ ran: true` and `library callbacks 5; hints 3`: the callbacks and hints the writing process
    installed are in the image, and the runtime's `__init__` of the image's modules is deferred there (`init.c`), where
    `jl_run_library_initializer` is not called.
  - `next` as the control (`logs/sysimg3-next.log`): the writing process has no hook and makes no answer; the session
    started from the image has the hooks and refuses the breaking method too; the process started from it that writes
    an output has none (`__init__ ran: false`, `library callbacks 0`).

## 3. Where the builds' time and size go (E-639; `logs/locate-{table,ode}.log`, `logs/symbols.txt`)

One node, the builds one after another, `tdriver.jl` (the program's packages loaded before the build script):

| Build (table) | Whole (s) | Build script's phase (s) | Output's compile (s) | Member checks | Bytes | `.ldata` | `.text` |
|---|---|---|---|---|---|---|---|
| `next` | 47.9 | 1.0 | 46.9 | none | 4,875,392 | 2,652,060 | 570,280 |
| fix | 93.4 | 28.6 (compile 26.0) | 64.8 | 52; 41, 11 | 4,917,928 | 2,676,964 | 573,128 |
| fix, `nomember` | 75.7 | 26.7 | 49.0 | 0 | 4,913,304 | 2,672,364 | 573,192 |
| fix, `nodef` | 59.7 | 4.2 | 55.5 | 52; 41, 11 | 4,912,336 | 2,671,372 | 573,128 |
| fix, `nocb` | 87.4 | 27.9 | 59.5 | 52; 41, 11 | 4,917,768 | 2,676,828 | 573,192 |
| fix, `noimage` | 78.8 | 26.0 | 52.8 | 52; 41, 11 | 4,917,840 | 2,676,900 | 573,192 |

| Build (ODE) | Whole (s) | Build script's phase (s) | Output's compile (s) | Member checks | Bytes | `.ldata` | `.text` |
|---|---|---|---|---|---|---|---|
| `next` | 57.8 | 1.3 | 56.5 | none | 6,782,752 | 4,060,484 | 720,040 |
| fix | 83.7 | 27.4 | 56.3 | 54; 43, 11 | 6,827,224 | 4,086,204 | 726,424 |

- **The build script's phase (+26 to +27 s):** the definition hook (`nodef`: 4.2 s). The profile of that phase
  (`logs/locate/table-fixprof-none.profile.txt`, 12,750 samples at 2 ms): 10,940 under `_definition_hook` →
  `_definition_checks` → `implement.jl:511`, rule 10's check of a result after its module's end
  (`_rule10_after_needed(m) && _runtime_site(_rule10_after_definition, m)`), inside the include of the build script's
  replacements of Base's methods (`juliac-trim-base.jl`'s `@eval Base`); 8,608 of them in inference
  (`typeinf_ext_toplevel`), 2,267 in the run-time site's own frame (code generation, C frames hidden).
- **The output's compile (+18 s, the table only):** the 52 member checks of Base's numbers (`nomember`: 49.0 s). The
  ODE program's output phase does not change.
- **The bytes:** `.text` +2.8 kB (table), +6.4 kB (ODE): `__init__`'s new code, `_hint_once!` at its three hints,
  `_report_init!`, `_strict_init!` compiled apart, two more bounds errors (`logs/symbols.txt`; the variants have the
  fix's functions). `.ldata` +24.9 kB (table): the member checks 4.6 kB, the definition hook's work 5.6 kB, the load
  callbacks 0.1 kB, the image hook none; 14.6 kB not located by a variant.
- **The output's sets and members are the same:** the closed build's report sorted (`logs/locate/*-none.build.log`)
  differs only by `__init__`'s new flows (`_hint_once!`, two `BoundsError` sites), and for the ODE program one site's
  type (`diagind`).

## 4. The checks (E-639)

- Gates n123 and n124 as committed (`logs/checks-next.log`, `logs/checks-fix.log`): both fail on `next` fe608c8e02
  (n123: `the binary printed a value outside the declared Int: 3.0`; n124: the session's hooks unreadable on `next`, and
  `image`/`sysimage`: `__init__ ran false`) and pass on the fix (81 s, 27 s).
- Open issue 314 in a session: `Rational{Int64}`, `Rational{BigInt}`, `Complex{Int64}` at `Equatable` raise
  `ImplementError` on both trees; `__init__` run again: callbacks 5, hints 3 on the fix, 10 and 6 on `next`. A session of
  `hookstate.jl` checks one member (`Sq{Int64}`), none of Base's numbers.
- Julia's static check of GC roots over `gf.c`, `module.c`, `toplevel.c` (`logs/sagc-w197-julia.log`,
  `logs/sagc-julia-next.log`): 0 findings on both.

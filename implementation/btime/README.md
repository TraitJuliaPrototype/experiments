# btime (E-1030): where a build's time goes, and a load's

The question: where do `make_executable`'s 47.4 s go, and the 1.22 s of `using` at the prompt? Which parts are ours, and what follows from a rule?
What would change the design: a large part that a rule of the design makes necessary.

**State: in progress.** What is next is the last section.

- Base: Julia `next` ad32c3a416 (`wt/wrap-julia`), the library eee5c84, TraitCSV 6e96d88, TraitTables 1167d9a, TraitMakie 54c8492, the ODE port aecc5dc.
- The program: the plan's session (`ux1`), `main(args)` that reads a CSV, fits, simulates and draws two plots.
- Machine: compute nodes, 8 cores of a shared node; each log names the node and its load.

## 1. The build

`logs/one.log`: 50.4 s and 58.8 s at the prompt, the check of `main` (5.4 s) not in it: it was made before and is kept.

The phases, sampled at 499 Hz with C frames (`logs/phases-build.txt`; the object's process only, 49.2 s):

| Phase | Seconds | Share | Whose code |
|---|---|---|---|
| The process starts: packages, the program, the build script | 24.65 | 50 % | mostly ours: 16.8 s compile of our hooks' code, again and again |
| The output's inference in 5 rounds, with the verifier | 19.03 | 39 % | Julia's compiler; the rounds are ours (compiler §7.6) |
| LLVM: optimize, write the machine code | 4.35 | 9 % | Julia's |
| Code generation to LLVM IR | 0.77 | 2 % | Julia's |
| The image's data | 0.41 | 1 % | Julia's |

Outside the object's process: `_source_of` 0.43 s, `julia-config` 0.58 s, the link 0.10 s (`logs/one.log`, `logs/parts.log`).
LLVM's part already runs in 4 threads (13.7 s of CPU, `logs/parts.log`).

The output's inference by round (`rounds.py`, `logs/rounds.txt`): 7.28, 3.25, 2.49, 2.38, 3.63 s. The first holds 3.0 s of hints for 42 `__init__`.

## 2. `using`

`logs/using.log`, `logs/p-base.log`: 0.90 to 1.05 s in a script, 1.05 to 1.06 s at the prompt with 28 instances compiled. Sampled at 2999 Hz in a script (`logs/phases-using.txt`; 1.20 s of CPU, start and exit too):

| Phase | Seconds | Share | Whose code |
|---|---|---|---|
| Images: types made unique, data copied | 0.265 | 22 % | Julia's, by the size of the images |
| Images: edges checked | 0.204 | 17 % | Julia's |
| Start, exit, the script | 0.122 | 10 % | Julia's |
| Images: methods activated | 0.119 | 10 % | Julia's |
| Images: memberships replayed | 0.116 | 10 % | ours |
| Compile | 0.110 | 9 % | ours: the load's checks |
| Garbage collection | 0.096 | 8 % | Julia's |
| Cache files checked | 0.057 | 5 % | Julia's |
| The library's checks at a load | 0.052 | 4 % | ours |
| Ambiguities at a load | 0.028 | 2 % | ours |
| Files opened, `__init__`, the rest | 0.031 | 3 % | both |

By package (`@time_imports`, `logs/using.log`): TraitWorld 178 ms (an image of 53 MB), ODECore 100, TraitMakie 87, TraitArrayTools 62.

## Next

Repairs are written and being measured: branches `btime` of Julia and of the library.

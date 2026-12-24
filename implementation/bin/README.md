# E-975, stage bin: a program that can be given away

The finding it answers: 741 ([`../ux1/README.md`](../ux1/README.md), group F). The plan: [`writeup/plans/2026-12-24-first-user-repairs.md`](../../../writeup/plans/2026-12-24-first-user-repairs.md) §5. The change is in the library only: TraitWorld, branch `bin`, `src/bundle.jl` and the keyword `bundle`. Julia is not changed.

**Build:** julia `next` 62d9fc68ef (`wt/ops-julia2`), TraitWorld `unified` 76fc0f6, the ports as merged with stage `sch`.

## 1. The criterion, written before the first change

1. **It runs elsewhere.** The target session's program (`../sch/sessions/target.jl`) and the four demonstrators' programs (`../w135/apps`: table, report, plot, ode), built with `bundle = true`, run where neither Julia's trees nor any depot can be seen. Their output and PNG files are byte-equal to the session's.
   - The isolation is a mount namespace that holds the bundle, the input files and the system's C library, and nothing else; what it does not show is said.
   - The bundle is also copied to the local disk of another node and run there with no `JULIA_*` set.
   - *Sharpened:* it also runs where `JULIA_DEPOT_PATH` and `LD_LIBRARY_PATH` name other places, as on a cluster with modules.
   - *Sharpened:* it does not ask for the build machine's processor. What it asks for is stated.
2. **Size,** by library, against 343 MB. The aim is below 60 MB for the target program, fonts not counted. **Start** as before, 0.06 to 0.09 s.
3. **Refused at the build, by name:** a library that cannot be found; an artifact chosen when the program runs, or marked lazy and not installed; a library at a path of this machine.
4. **Without `bundle`** the build writes what it wrote before, byte-equal, plus one line at its end.
5. **A gate** (n270) with a small program and one JLL library, about a minute, that fails without the change; and the library's test.

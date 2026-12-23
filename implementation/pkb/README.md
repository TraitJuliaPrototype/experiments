# pkb: the check of a program's own modules at every build (findings 615, 618)

Heads: julia `next` 989ee30f56 (built at 43a229c634, which it equals but for an empty macro; `wt/ftb-julia2`), TraitWorld `unified` 5987069. Vanilla is v1.13.2.

## 1. The program's modules in a package (E-963)

*Written before the run.*

- **The question.** A module of a script is checked at every build, a package once, at its precompile. If the program's own modules are a package, and the build's
  script only loads it and names the entry, is a rebuild still slower than plain code's?
- **The programs** (`gen.py`, from `../ftb/p2`'s templates): the package `FTP<n>` of n blocks as before; the program's n modules in a second package, `FTA<n>`, which uses the first and adds
  its own members; a script of three lines. The plain twins are `PTP<n>` and `PTA<n>` in the same layout. The program with its modules in the script (`prog<n>.jl`) stands beside them.
- **What is timed** (`layout.sh`): sizes 4 and 16, three runs each, a process per step, one image thread, all side by side on one node.
  - *First build:* the precompile of the program's package, then the object. The images of the first package and the library are there already, their time given apart.
  - *Rebuild, nothing changed:* the precompile step again, which finds nothing to do, then the object.
  - *Rebuild after a one-line edit* in one function of the program's package: the precompile, then the object.
- **The criterion.** If a rebuild of the fully typed layout takes at most 1.5 times its plain twin on our Julia, the repeat is a matter of layout and guidance, and no mechanism is built for it.
  Judged on the whole rebuild, precompile and object, for both kinds of rebuild at both sizes. The twin on v1.13.2 is shown, not judged.

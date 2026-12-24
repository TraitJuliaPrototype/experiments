# E-978, stage quick: a binary in a second or two, for the work

The user, 2026-12-24: "As part of the session work, Try to figure out the quickest way to create a binary at the price of binary size and runtime speed if need be." The measurement this stage turns into a feature: [E-977](../quick/README.md). The bundle it uses: [E-975](../bin/README.md). The plan: `writeup/plans/2026-12-24-first-user-repairs.md` §5a. The change is in the library only (TraitWorld, branch `quick`, `src/quick.jl`); Julia is not changed.

**Build:** julia `next` 62d9fc68ef (`wt/ops-julia2`), TraitWorld from `unified` 509b97d, experiments from `main` e4a0f6f8, the ports as merged with stage `sch`.

## 1. What decides, written before the first run

The program is the target session's (`../sch/sessions/target.jl`), typed at a real prompt.

| # | Point | Decided by |
|---|---|---|
| 1 | the first quick build of a session | within 5 s, from Enter to the prompt, on an idle share of a node, with the prepared image there; where the time goes, by a profile |
| 2 | a quick build after an edit of the right-hand side | within 2 s, the same |
| 3 | the first quick build of all, without a prepared image | it works and says so; its time is stated, no limit |
| 4 | right | text and both PNG files byte-equal to the session's and to the trimmed binary's; a wrong file and a missing file end with the trimmed binary's line and exit code; arguments with spaces, quotes and a leading `-` arrive as given; an uncaught error ends with a non-zero code and its message |
| 5 | nothing compiled at the first run | `--trace-compile` empty for the fully typed target program, with standard output a file, a pipe and a terminal |
| 6 | a stale prepared image is never used | tests that change a package's source, an extension's source, a preference, a version in the manifest, Julia; each must refuse the image |
| 7 | the prepared image is written once, whole or not at all | a job killed in the middle leaves nothing that is used and does not block the next; two asked for at once write one |
| 8 | a program not fully typed | builds, runs, and one line says that the trimmed build would refuse it; tested: no program is accepted without the line that the trimmed build's check refuses |
| 9 | with `bundle = true` | runs in E-975's namespace (`alone.sh`), where neither this Julia nor its depot is, with equal output |
| 10 | without `bundle` | nothing of Julia or the packages is copied |
| 11 | plain Julia | the same way tried on a plain program with no trait: works or not, stated; PackageCompiler's sysimage and app and `juliac` without trim, the same program, measured once |
| 12 | Rust, Swift, Mojo | what each does for the same need, from primary sources |
| 13 | gates n271, n272 | about a minute each; fail on 509b97d |

A missed point is written down as missed.

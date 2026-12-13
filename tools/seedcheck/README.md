# seedcheck: what a seeded julia tree takes from the tree it was copied from

A julia worktree is seeded from a built tree by copying `usr/`, `deps/scratch` and `deps/srccache`
([the playbook](../../../writeup/record/playbook.md) §9), so that its build is incremental. The symlinks are repointed.
The files under `usr/manifest/` are not links: each holds the uninstall line of an install rule, with the absolute path
of the tree the files were copied from (`JuliaSyntax-… symlink-uninstaller /…/julia-next/base`). When one of the seeded
tree's install rules fires again (`deps/tools/common.mk`, `symlink_install`; the standard libraries' installs), make runs
that uninstaller first, and deletes the source tree's `base/JuliaSyntax` link (or its standard libraries).

Found at W-192 FT-L (2026-12-13): `julia-next`'s, `wt/ftl-julia`'s and `wt/w158-julia`'s `base/JuliaSyntax` links were
deleted by builds of trees seeded from them; `julia-next` then failed to build ("opening file
…/base/JuliaSyntax/src/JuliaSyntax.jl").

    bash seedcheck.sh [--fix] <julia tree> [...]

lists each manifest that names another tree and each tree whose `base/JuliaSyntax` link is missing; `--fix` rewrites the
manifests to the tree's own path and makes the link again. Run it on a seeded tree before its first build, and on the
source tree before building it.

| Date | Trees | Findings |
|---|---|---|
| 2026-12-13 | `julia-next`, `wt/ftl-julia`, `wt/ftl-load-julia`, `wt/ftl-bisect`, `wt/w158-julia` | see `seedcheck-2026-12-13.txt` |

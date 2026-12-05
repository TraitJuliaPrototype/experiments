# W-187: Revise and memberships (lowering §3, traits §5.13; L-64 retired)

`@implement X S` enters a mark, a method of the declarer's `#implement#` at `(::Type{X}, ::Type{S})`. Revise deletes
the methods of a definition its file no longer has; the library's deletion hook takes a deleted mark's membership
back. No extension for Revise.

    julia --project=experiments/implementation/w187/env experiments/implementation/w187/session.jl

The session tracks a file with `includet` in Revise's mode `:eval` (a package's mode; `includet`'s default `:evalmeth`
evaluates method definitions only), removes one `@implement` and changes another's trait.

| Date | Build | Result |
|---|---|---|
| 2026-12-05 | julia `next` cb2b43514a, TraitWorld ac5a949, Revise 3.13 (env/Manifest.toml) | `w187: OK`: the removed declaration's membership taken back, the changed one moved (`logs/run2.log` is the run before the mark's fix, `logs/` holds the edited files) |

Two findings on the way: an internal error of inference at Revise's `watch_manifest` (a `Vararg` tail in a builtin's
argument types; julia `next` cb2b43514a, gate `n66_vararg_builtins`, the audit `../audit/vararg_argtypes.py`); and a
mark guarded in a session is invisible to Revise, which reads a file's definitions again after it ran, so the guard
holds only while an image is built.

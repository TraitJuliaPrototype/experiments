# Edits found in trees that were removed on 2027-01-01

Julia builds of finished stages were removed from `wt/` to free space. Six held edits to Julia's C source that no commit has. They are kept here as found; nobody has reviewed them. To look at one: check out the commit, then `git apply <patch>`.

| Patch | Julia commit it applies to | Branch | Size |
|---|---|---|---|
| `sites-lab.patch` | c45688476e | none | 4 files changed, 69 insertions(+), 156 deletions(-) |
| `sites-rt.patch` | c45688476e | none | 4 files changed, 56 insertions(+), 155 deletions(-) |
| `sites-verify.patch` | c45688476e | none | 4 files changed, 100 insertions(+), 155 deletions(-) |
| `pkb-julia.patch` | 989ee30f56 | pkb | 1 file changed, 51 insertions(+), 1 deletion(-) |
| `w352r-julia.patch` | a842dc7181 | w352b-review-exp | 2 files changed, 112 insertions(+), 4 deletions(-) |
| `drops-lim.patch` | bda90cfc52 | drops | one line of `src/staticdata.c`, from `drops-lim/t/` |

`price-lab` also held two wrappers, `skip-on/julia` and `skip-off/julia`: its `julia` with and without `-L implementation/price/skip/on.jl`.

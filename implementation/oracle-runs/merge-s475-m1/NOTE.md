# The merge of s475

- julia `s475-merge` 09a15b530a (`next` 21a661647d + s475 + its review's fixes + the order of families), TraitWorld 014af5b, experiments 2d54b9ad. Only known failures (`verdicts.txt`); each oracle a job of its own, side by side; the gates 16 in parallel in 32 cores.
- The review's programs on this build: `extra/` (`fam.jl`: a call at a member of two families is ambiguous). m510's random programs: `../../m510-review/logs/{odd,fuzz}-merge-s475.log`: 0 wrong, 14 of 14 seeds right.
- The bounds engine on: `../../ne10/logs/{rows,table}-merge-s475.log`: the corpus 299 of 317 with the same five not passing, the standing test PASS.
- The trimmed builds: `../merge-s475-co`: 0 errors, outputs and PNGs equal to a session's.

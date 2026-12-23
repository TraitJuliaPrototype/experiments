# The merge of ne10

- julia `next` c7ca8b0cfd, TraitWorld b67e710, experiments c26ef447. Only known failures (`verdicts.txt`). The engine is off here.
- `mbuilds` reads the workspace's checkout of TraitWorld, so it is run after the checkout has moved to b67e710: `../merge-ne10-co`.
- The engine on, on the same heads: `../../ne10/logs/next/`: the corpus 299 of 317 with the same five not passing (`rows-r1`), the four gates n170, n185, n231, n232 (`gates-g1`), the standing test PASS (`table-t1`). As on 377500eb5a.

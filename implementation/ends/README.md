# ends: every "no" that a call was given ends when a later definition makes it a "yes" (E-988, finding 750)

**Builds.** Base: julia fcec20aeef (`wt/rec-julia`), TraitWorld f665c26. Stage: julia branch `ends`. The first line of each log names its build.

## What decides (written before the first run on a changed build)

1. 750 answers as when the membership came first, in the session and from an image. The sweep has 0 wrong answers, or each one left is named with its cause.
2. It ends no more than needed: the instances ended by loading the usual packages and by unrelated memberships are as at the base, or each more is named with the rule that requires it.
3. Plain code is untouched: the time of an ordinary method definition and of a package load without traits is within the noise. No plain instance is ended that v1.13.2 does not end.
4. An `@implement` at the prompt is at most 5 % slower. The target session (`sc2/sessions`) is at most 2 % slower without its builds: by turns, 5 runs, medians.
5. The full oracles show known failures only; `comp/run.sh` gives the verdicts of `rec/logs/comp`.

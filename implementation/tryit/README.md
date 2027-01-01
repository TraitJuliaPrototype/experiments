# E-1029, stage tryit: the one session, for someone who has never seen it

**The aim:** a stranger sets up and sees the session of [the plan](../../../writeup/plans/2026-12-24-one-session.md) (a CSV file to a program) with one command. The pages and scripts are in the design repository, branch `tryit`: `TRY.md`, `try/one-session.sh`, `try/play.jl`, `try/session/`, `try/pack.sh`, `try/env/`, `writeup/intro/one-session.md`.

**What was built**
- **The archive:** julia `next` ad32c3a416 for the release's four CPU targets, the five trait packages at their heads, the registered packages with their artifacts, and every package's compiled image. Made by `try/pack.sh`. Nothing is published.
- **`try/one-session.sh <folder> [play|prompt|setup]`:** unpacks it, then types the session into a real prompt and times each step (`play`), or opens the prompt.
- **`stranger.sh`:** runs that as a stranger: an empty home, an empty environment, and a mount namespace in which `/p`, `/home` and `/tmp` are empty but for the clone and the archive; no network.
- `extra.jl`, `extra-run.sh`: what the pages say beside the session, run.

**Next:** see the end of this file.

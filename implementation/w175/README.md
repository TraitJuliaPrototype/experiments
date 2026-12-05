# W-175: a principled way of closing a package's internal parts

The rule: a constructor is owner-only where its type is (facts §1, §3; compiler §1.2). The type is one that a trait module neither exports nor declares `public`, or one that its owner declares `@owner_only`. Julia's IR and lattice types in Core are declared the compiler's. Measured first on julia `e547` behind a switch (E-547, E-548); the census and Base's internals are E-549.

## The census (E-549)

- `census.jl`: the methods of Base's functions that Base neither exports nor declares `public`, defined outside Base, in the ports' environments.
- The logs: `census-*.log`; the 120 names that packages extend: `internal-names.txt`. Whether Base closes its internals is a question for the user (Q-3).

## The rule in `next` (2026-12-05)

Built in julia `next` 0561dbcddb and TraitWorld `unified` cc205e3. The binary was built from the working tree with the commit's two files, before the commit; its version string names 7fdfa7e0f8*.

| Check | Log | Result |
|---|---|---|
| the gates | `gates-next.log` | 97 and 9 pass |
| the library's suite | `suite-next.log` | 121 testsets pass, "owner-only constructors" among them |
| the ODE port's suite | `ode-suite-next.log` | passes |
| the forks' session check | `check-session-next.log` | digests equal at 26 steps; 20 of 20 marks; no error |
| the forks' session, 3 runs | `session-next.log` | 2.37–2.39 s |

**The regression control** (E-552; `../w159/logs/g1-loads-w175h.log`, `ALLOW_BINARY_MISMATCH=H` for the version string above): the forks after nine unrelated loads, against E-550's row on 7fdfa7e0f8 (`../w159/logs/g1-loads-w176h.log`):

| | 7fdfa7e0f8 | 0561dbcddb |
|---|---|---|
| the eight packages' image instances | 5,703 (facts 4,302, deep 4,025) | 5,746 (facts 4,346, deep 4,051) |
| lost to the loads | 150 | 147 |
| the work first | 150–153 ms | 148–149 ms |
| the work after the loads | 2.38–2.39 s | 2.19–2.33 s |

The work's digests are equal. One more check: the forks' session time, 2.37–2.39 s, is within this night's spread for builds without the rule (E-551's off arm, 2.38–2.41 s).

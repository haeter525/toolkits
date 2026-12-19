# Report PRs and fix commits

Reviewed report PRs in `ev-flow/quark-engine`, with the family and the commits that fixed review findings. The original chat records and screenshots are not in this repo.

| Chat dates | PR | Family | Notes |
|---|---|---|---|
| 10/23 | #985 | BTMOB RAT | Comments were left inline on the PR. |
| 10/30–31 | #986 | BrasDex | |
| 11/06–10 | #988 | CapraRAT | |
| 11/12–13 | #991 | FurBall | |
| 11/18–20 | #993 | Escobar | |
| 11/27–12/01 | #994 | WyrmSpy | |
| 12/09–11 | #1001 | Zanubis | No comments. Approved 12/11. |
| 12/18 | #1002 | Xbot | Not reviewed at the time. See `reviews/examples/1002-xbot.md`. |

## Fix commits (ev-flow/quark-engine)

| PR | Fix commits |
|---|---|
| #985 | fca434f4 merged two gap groups |
| #986 | 020db706 → 5b1c268c (added T1516, renamed titles) → 7ee4234b → 5b70acf4 (merged three gap groups, rewrote the SDK paragraph) |
| #988 | 4f76bdde ("All 10 techniques ...", renamed two titles) |
| #991 | 800e8dfb, 18eab6b8, d54589db, 5c8fe45b (the SpyAgent wording was revised repeatedly) → 9d6fba51 (rebuilt from public analyses) → ff1af996, 98b26699 |
| #993 | e6863f66 → dbb94146 (gave the reason for T1461) → c8f5c17c (merged gaps) → 75b074f2 (removed "this run") |
| #994 | Single commit 5c180970 (review fixes already folded in) |

Get PR comments and commit contents with `gh api repos/ev-flow/quark-engine/pulls/<N>/{comments,reviews}` and `compare/<a>...<b>`. The latest merged full text is at `https://raw.githubusercontent.com/ev-flow/quark-engine/master/docs/source/malware_report.rst`.

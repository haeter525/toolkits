# Open and unconfirmed items

## Need a decision from the reviewer or Xiang-ge

| # | Item | Basis |
|---|---|---|
| O1 | What is the threshold for a new rule: "hits every sample", "hits at least half", or "score is not negative"? Reports and workflow must agree. | BrasDex 10/31 17:17, Escobar T1461; see `reviews/docs/new-rule-mechanism.md` |
| O2 | Whether to include rules with a negative score. The reviewer said on 11/13 21:00 he would discuss it with Xiang-ge. There was no conclusion afterward. FurBall T1532 fails the standard "explain why no rule was added". The reviewer confirmed on 12/19 that this was an oversight in the review at the time. | FurBall T1532 |
| O3 | (Confirmed 12/19) Zanubis T1636.003: the rule is probably tied to the sample's code. T1629.002, T1426 and T1521.001 are mechanism limits. T1437.001 and T1509 have weak explanations: they can only guess that the sample runs through a library and cannot be classified. This was an oversight in the review at the time. Explanations still need to be added. | |
| O4 | (Resolved 12/19) WyrmSpy T1636.003, highlighted sentence "two APIs ... inside one method": the error is that "the same method" is not a required condition (see A4.3 and A4 case 1 for the correct mechanism). This mapping is my inference. | CHECKLIST A4 case 2 |
| O6 | Treating the author `aiden00713` and the chat's Jacky Chung as the same person is an inference. | GLOSSARY |

## Merged reports that need fixes

| Report | Problem | Standard |
|---|---|---|
| BTMOB RAT (#985) | The technique list comes from "a few VirusTotal verdicts mention SpyNote → S0305". This is the same approach that was rejected for FurBall. | B1.1 |
| BrasDex (#986) | The technique list uses S0480 Cerberus directly, with no explanation of why it was chosen. | B1.1 |
| BrasDex (#986) | The SDK paragraph only says "the hit is in a third-party library". It does not say "the sample does not use that library". T1418, T1406, T1417.002 and T1629.003 may be wrongly excluded. | B4.4 |
| FurBall (#991) | It still has the two kinds Escobar was asked to merge: "code contains the behavior, but Quark did not confirm it" and "evidence ... does not demonstrate the technique". | B3.2 |
| FurBall (#991) | T1532 does not explain why no rule was added (the new rule holds on the sample, but the overall training score is negative). | B4.1 |
| WyrmSpy (#994) | Headings are one-sentence reasons each (5 or more kinds), different from the four G1–G4 categories. | B3.2 |
| Zanubis (#1001) | See O3. | B4.5 |
| Zanubis (#1001) | For T1437.001 and T1509, add an explanation of how the sample runs this behavior through a library, and place them in one of G1–G4. | B3, C3.2 |
| WyrmSpy (#994 T1407), Zanubis (#1001 T1646 "under one caller") | Statements like "the two APIs must be in the same method" are wrong. Correct mechanism: Quark detects them when the child methods share a parent method within three levels (inclusive) upward. Check other reports (including Xbot #1002) for the same statement. | A4.3 |
| Zanubis, WyrmSpy | The RST links and `:ref:` syntax are probably not rendered (F1, unverified). | C4.2 |

## Internal terms still in merged reports

Numbers are the count of lines containing the term (`grep -c`), taken from master on 2026-12-19.

| Term | BTMOB | BrasDex | CapraRAT | FurBall | Escobar | WyrmSpy | Zanubis |
|---|---|---|---|---|---|---|---|
| cluster | 0 | 0 | 5 | 13 | 7 | 2 | 0 |
| this run | 5 | 0 | 3 | 0 | 0 | 0 | 0 |
| run's | 2 | 0 | 1 | 0 | 0 | 0 | 0 |
| behavior-map step | 1 | 0 | 0 | 1 | 1 | 0 | 0 |
| threat-intelligence | 1 | 0 | 1 | 0 | 0 | 1 | 0 |
| behaviour (British spelling, only in BTMOB) | 1 | 0 | 0 | 0 | 0 | 0 | 0 |
| rule pool (should become built-in rule set) | 0 | 0 | 0 | 3 | 2 | 0 | 0 |

The reviewer confirmed on 12/19 that `rule pool` is an internal term. Change it to "Quark built-in rule set" or "built-in rule set".

## Not yet reviewed

- Xbot (#1002): not yet reviewed. It can be the first trial run of this list.

## Candidate check items (weak evidence, not added to CHECKLIST yet)

| Candidate | Possible location | Basis |
|---|---|---|
| Whether the one-sentence description of "what this technique covers" in each technique-table row is accurate (example: "Getting the device location and appending it to a string") | A5.4 or A3.1 | No case |
| MITRE ATT&CK version: whether old IDs were converted to current IDs | A3.1 | The FurBall report says the ESET table was originally v10 |
| Consistent capitalization of the same term (Technique / technique, Behavior Map / behavior map, Coverage-gap / Coverage gap) | C1.5 | Existing reports mix them; the reviewer never raised it |

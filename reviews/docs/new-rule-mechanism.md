# New-rule generation mechanism (reference, last known version)

Purpose: when reviewing CHECKLIST A6 "The description of the new-rule generation mechanism is accurate", compare it with what the report says about new rules.

Status: **not verified against source code**. Everything comes from the author's (Jacky Chung's) explanations in chat, and from the text of merged and submitted reports. Xiang-ge (宇翔) maintains the workflow. If the report-generation workflow changes, his explanation prevails (`reviews/OPEN-ITEMS.md` O1).

## 1. Purpose (reviewer 10/31 17:24)

In the past, a new rule was added if it served either of these purposes:

1. Make every sample rate High Risk.
2. Give every malicious behavior (technique) a matching behavior map.

On 10/31 the author said "adding a new rule now has more conditions to meet". The reviewer noted this the same day. There was no clear conclusion afterward.

## 2. Currently known workflow

Compiled from the last statement of each element.

| Step | Content | Last source |
|---|---|---|
| 1 Existing rules first | If existing rules already rate every sample High Risk and the technique has a behavior map, no new rule is added (the report says "Quark's existing rule set detects this family") | Several reports |
| 2 Generate candidate rules | Generate candidate rules for uncovered behaviors. BrasDex produced 68 candidates | Author 10/31 17:17 |
| 3 Hit threshold | A candidate rule is kept only if it hits **at least half** of the family's samples (Escobar: 5 of 9) | Escobar T1461 report (added 11/18, commit dbb94146) |
| 4 Score adjustment | Rules that pass the threshold are rescored on the whole corpus. Negative score → not included. No extra detection contribution → pruned | Author 10/31 17:17, 11/13 20:46 |
| 5 Generality | The rule holds on the family's samples but also hits many ordinary apps → not included | WyrmSpy T1533 (from 11/29), Xbot T1424, T1471 (PR #1002, not yet reviewed) |
| 6 State the reason | When no new rule is added, the report must give the specific failing condition (CHECKLIST B3.1) | Reviewer 11/18 |

## 3. Changes and conflicts in the statements

| Element | Earlier statement | Newer statement | Conclusion |
|---|---|---|---|
| Hit threshold | Every sample must hit (BrasDex 10/31; 66 candidates failed the threshold for this reason) | At least half the samples hit (Escobar 11/18) | Follow the newer statement. Whether the difference is a workflow change is unconfirmed (O1) |
| Score | One rule that passed the threshold was pruned for "no extra detection contribution", another for a negative score | FurBall T1532: the new rule holds on the sample, but its score is negative after retraining | Consistent. Both exclusion reasons exist |
| Generality | None | WyrmSpy 11/29, Xbot 12/18 | A new exclusion reason. Its threshold has not been seen |

## 4. Known cases

| Case | Situation |
|---|---|
| BrasDex (2 samples, from two different apps) | 68 candidates, 66 failed the hit threshold. Of the 2 that passed, 1 was pruned for no extra contribution and 1 had a negative score. None was included |
| FurBall T1532 | The new rule holds on the sample, but the score is negative after retraining on the corpus. The reviewer wanted to discuss with Xiang-ge whether to include negative-score rules. No conclusion |
| Escobar T1461 | 1 of 9 samples hit, below 5/9. Not included |
| WyrmSpy T1533 | The rule completes on 7 of 8 samples, but ordinary apps copy files the same way. Not included |
| Xbot T1424, T1471 | The rule hits the samples but also hits many ordinary apps. Not included (PR #1002 not yet reviewed) |
| Zanubis T1509 | A rule matching port 8000 only flags one server setting. That is an indicator, not a behavior (#1001) |

## 5. Still unknown

- What "corpus" means (malicious samples only, or benign samples too).
- How the "score" is computed, and the threshold for a negative score.
- How "generality" is judged (what share of ordinary apps must hit).
- Whether "at least half" in step 3 is still the current threshold.

---
name: review-quark-report
description: Review a Quark malware analysis report (a family section added to docs/source/malware_report.rst in ev-flow/quark-engine, usually as one PR). Use when asked to review, audit or check a malware analysis report or PR, for example "review PR #1002" or "review the Xbot report". reviews/CHECKLIST.html is the only standard.
---

# Reviewing a Quark malware analysis report

There is one standard: `reviews/CHECKLIST.html` (no Markdown version; edit only the HTML). Do not review from memory. Go through the checklist item by item.

## 1. Read first (in order)

1. `reviews/README.md`: background, reading order and rules.
2. `reviews/CHECKLIST.html`: read the whole file with `read` (A Factually correct / B Soundly reasoned / C Concise and clear, plus "How to use").
3. `reviews/GLOSSARY.md`: the table of forbidden internal terms for C1.2.
4. `reviews/OPEN-ITEMS.md`: when you meet the same issue, look here first. Do not rule on items already listed as unconfirmed.
5. For A4 and A5, read `reviews/docs/quark-engine-mechanism.md` (Quark engine mechanism, with clone command and commit). For A6, read `reviews/docs/new-rule-mechanism.md`.
6. To decide whether a suggestion is worth raising, see past review examples in `reviews/examples/` (for example `1002-xbot.md`). Examples are reference only. If one conflicts with `reviews/CHECKLIST.html`, the checklist wins.

## 2. Get the report content

- Input is a PR number: `gh pr view <N> -R ev-flow/quark-engine --json title,state,body,files`. Get the diff with `gh api repos/ev-flow/quark-engine/pulls/<N>/files --jq '.[0].patch'`.
- Review only the newly appended section. Do not review old merged sections.
- **New rules are in a PR in `ev-flow/quark-rules`, not in master.** When the report mentions added rules (`#000xx` in the intro), first search that repo for a PR of this family: `gh pr list -R ev-flow/quark-rules --state all --search "<family name>"`. Then read the rule content with `gh pr view <N> -R ev-flow/quark-rules --json title,state,files` and `gh pr diff <N> -R ev-flow/quark-rules` (example: Xbot is quark-rules#101. Such a PR often also contains large changes to many existing rules from "sync score-adjusted rules". Look only at the IDs the report mentions). While the PR is OPEN, not finding the rule file in master is normal. Do not flag it. A6.1 follows the rule files in that PR; note the PR state.
- Input is a file or pasted text: review that text directly.

## 3. Review rules

- **Answer item by item**: for the new section, go through every check item in A1–A6, B1–B4, C1–C4. Answer each with "pass / fail / to be confirmed" plus location (section, sentence).
- **Pass condition**: an item (such as A5 or B2) passes only if all its check items pass.
- **Lenient reading**: anything the checklist does not state is free for the report to decide. Do not list it as a problem. Do not extend the standard yourself.
- **Anything that needs a Quark run to verify** (confidence, number of hit samples, whether a rule hit, behavior map figures and text): assume it is correct. Note "needs an actual Quark run to verify" in the result. Do not treat it as a problem.
- **Check facts against sources**: family background, MITRE definitions, the source of the technique list, sample hashes and numbers all need checking against the original source (MITRE page, vendor report). Do not judge by fluent wording. Use `curl` to fetch pages for checking.
- **When failing an item, cite an existing case**: write the matching standard ID and case (example: "same as A5.7, BrasDex 10/31").
- **Take the reader's view**: the reader cannot see this checklist. Phrase suggestions to the author in the report's own language and locations. Do not ask them to mark checklist IDs or category IDs.
- For a new problem the checklist does not cover, or standards that conflict: do not decide yourself. List it under the "Checklist issues" in your report and wait for the reviewer to confirm.
- Do not edit `reviews/CHECKLIST.html` unless the reviewer asks.

## 4. Output format

Give, in order:

1. **Conclusion**: pass / needs changes, in one sentence.
2. **Per-item result table**: standard ID, result, location, explanation. Expand only failed and to-be-confirmed items. List passed ones together in one line.
3. **Review suggestions**: for each, write "Current text (what the report says) / Problem / Suggested fix".
4. **Items that need an actual Quark run to verify**: list them.
5. **Checklist issues met during review**: omissions, vagueness and conflicts in the checklist, with a suggested handling.

## 5. Replying on the PR (needs user review)

After you output the full review result, the next step is to reply with the review suggestions on the report PR.

1. **Give the user a draft first**: the draft holds only the review suggestions for the author (item 3 of section 4) and the statement of items that need an actual Quark run. Do not include checklist IDs, checklist issues or internal discussion.
2. **Language and format**: English. Write each suggestion as "Now / Problem / Suggestion". Keep failed items and optional suggestions separate.
3. **Fixed closing note**: the last line is `Reviewed by Claude code`.
4. **Publish only after explicit user consent**: `gh pr comment <N> -R ev-flow/quark-engine --body-file <file>`. Never publish without consent. If the user asks for changes, edit the draft first, then ask the user to confirm.
5. After publishing, report the comment link.

## 5.1 Wrap-up: write a review example

At the end of the task, add `<PR number>-<lowercase family name>.md` to `reviews/examples/` to record this review as a reference case. Follow the format of `reviews/examples/1002-xbot.md`. It must contain:

1. Title, review date, comment link.
2. Result: conclusion, number of suggestions, publishing language and note.
3. Table of verification items: what was checked, how, result.
4. Edit history of the suggestions: for each suggestion, its versions from first draft to final and why it changed (who pointed it out, on what basis). Also write down withdrawn or downgraded ones.
5. Issues discussed but not raised, and why they were not raised.
6. Reusable practices (what you learned and will do next time).
7. If this review changed `reviews/CHECKLIST.html`, `reviews/OPEN-ITEMS.md` or the skill, say where.

Rules:
- Write only what actually happened. Mark inferences "inference".
- The edit history follows the user's corrections. Do not polish the first draft.

## 6. Tool notes

- To view images: images in the report are external URLs. Download them before checking. If you cannot get them, mark "to be confirmed".
- When you need the source code, the clone command is at the top of `reviews/docs/quark-engine-mechanism.md`.

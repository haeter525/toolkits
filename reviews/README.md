# Reviewing Quark Malware Analysis Reports

A checklist and an agent skill for reviewing the malware analysis reports in [`docs/source/malware_report.rst`](https://github.com/ev-flow/quark-engine/blob/master/docs/source/malware_report.rst) of `ev-flow/quark-engine`.

That file has one report section per malware family. For each new family, the author (currently `aiden00713`) opens a PR that appends a new report at the end of the file. The author then asks the reviewer (呂昇峰, GitHub `haeter525`) to review it. This kit turns that review into a fixed set of check items, so a human or an AI agent gets the same result.

## Goals

A reviewed report must convince security people from any field that it is:

- **Factually correct**: every fact in the report holds up under verification. Scope: family, sample behavior, Quark mechanism, detection results, numbers, sources.
- **Soundly reasoned**: every judgment the report draws from the facts holds up under scrutiny. Scope: what Quark detected, what it did not detect, the reasons it did not detect, Gap classification.
- **Concise and clear**: the report reads clearly in one pass. Scope: vocabulary, sentences, paragraphs, layout and consistency. Too much or too little information both hurt clarity.

## Contents

```
reviews/
  README.md             This guide
  CHECKLIST.html        Review checklist (A Factually correct / B Soundly reasoned / C Concise and clear). Open it in a browser.
  GLOSSARY.md           Vocabulary and forbidden internal terms
  OPEN-ITEMS.md         Open items and to-do list for merged reports
  review-map.md         Report PRs, families and fix commits
  docs/                 Background on Quark and on new-rule generation
  examples/             Examples of past reviews (suggested edit history from first draft to final)
```

The agent skill `review-quark-report` lives in `.agents/skills/review-quark-report/SKILL.md`, because agents load skills from that path.

## Read first

1. `reviews/CHECKLIST.html`: the review checklist. Each standard comes with cases (PR, report location, date, fix result).
2. `reviews/GLOSSARY.md`: vocabulary, including the table of forbidden internal terms.
3. `reviews/OPEN-ITEMS.md`: items awaiting the reviewer or Xiang-ge, and the to-do list for merged reports. When you meet the same issue in a review, look here first.
4. `reviews/review-map.md`: map of report PRs, families and fix commits (the original chat logs and screenshots are not in this repo).
5. `reviews/docs/new-rule-mechanism.md`: the new-rule generation mechanism (last known version). Use it when reviewing A6.
6. `reviews/docs/quark-engine-mechanism.md`: source-code investigation of the Quark engine (rules, five-stage confidence, three levels of parent method, risk level). Use it when reviewing A4 and A5. It includes the clone command and commit.

## Review a report

Ask an agent that loads project skills (for example Claude Code), from the repo root:

```
Review PR #1002 of ev-flow/quark-engine
```

The skill `review-quark-report` then:

1. Reads the checklist and background files.
2. Fetches the PR diff (`gh pr view <N> -R ev-flow/quark-engine`, `gh pr diff <N> -R ev-flow/quark-engine`) and reviews only the newly added section.
3. Goes through `reviews/CHECKLIST.html` item by item. Answers each with "pass / fail + location". For each failed item, cites the matching standard ID and an existing case (for example "same as A5.7, BrasDex 10/31").
4. Checks facts in the report (family background, MITRE definitions, command names) against sources. It does not judge by fluent wording.
5. Drafts review comments for you to approve. Nothing is posted to the PR without your explicit consent.
6. Adds a record of the review to `reviews/examples/`.

It needs the GitHub CLI (`gh`) with access to `ev-flow/quark-engine` and `ev-flow/quark-rules`.

Items that need an actual Quark run (confidence scores, matched sample counts, behavior map figures) are assumed correct and marked "needs an actual Quark run to verify".

## Change the checklist

`reviews/CHECKLIST.html` is the only copy. Edit the HTML directly. If you meet a new problem the checklist does not cover, or standards conflict, do not decide alone. Report it to the reviewer with its source, and list it in `reviews/OPEN-ITEMS.md`. Update the checklist after the reviewer confirms.

## Rules

- When adding a case, state the PR number, report location and date. Attach the original text and the fix result. Do not invent cases for a standard that has none.
- Facts in a case follow the chat logs, PR comments and commits. Mark inferences as "inference".
- When review standards conflict or are uncertain, list them in `reviews/OPEN-ITEMS.md`. Do not rule on them yourself.

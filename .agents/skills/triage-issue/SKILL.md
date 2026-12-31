---
name: triage-issue
description: Triage open Issues of ev-flow/quark-engine. Tags each unprocessed Issue with type and area labels, checks duplicates, asks the author for missing information, or closes invalid and duplicate Issues. Use when asked to triage Issues, for example "triage issue 949" or "run the daily Issue triage". Dry-run by default.
---

# Triage Issues

Standard: `triage/TAGS.md` (tags, combination rules, definition of unprocessed). Read it fully first. Do not triage from memory.

## Mode

- **dry-run (default)**: only read GitHub. Print, per Issue, the decision, the labels to add or remove, and the comment draft. Write nothing to GitHub.
- **apply**: write to GitHub. Use only when the user said "apply" explicitly in this request.

Reading uses `gh` read commands only (`gh issue list`, `gh issue view`, `gh api` with GET). Writing means `gh issue edit`, `gh issue comment`, `gh issue close`, `gh label create`. Never write in dry-run. Never run `triage/labels.sh` yourself.

## 1. Pick the Issues

- Input is an Issue number: use that Issue only. Still require it to be unprocessed; if not, say so and stop.
- No number: list all unprocessed Issues.

```bash
R=ev-flow/quark-engine
ME=$(gh api user --jq .login)
gh issue list -R $R --state open --limit 500 \
  --json number,title,author,labels,createdAt,comments
```

Keep an Issue when it has no label starting with `type:`, and either it has no `status:needs-info`, or its author has a comment newer than the latest comment by `$ME`.

## 2. Judge each Issue

Read the title, body, comments and, when needed, the code of `ev-flow/quark-engine`. Choose one outcome:

| Outcome | Meaning |
|---|---|
| Sufficient | About Quark, and has the information needed to choose `type` and `area`. |
| Insufficient | About Quark, but lacks that information. |
| Invalid | Not about Quark, and more information would not change that. |

### Sufficient

1. Choose `type:*` and `area:*` by `triage/TAGS.md`.
2. Check duplicates (below).
3. Not duplicate: add the labels, remove `status:needs-info` if present. No comment needed.
4. Duplicate: see "Duplicate".

### Insufficient

- Add `status:needs-info`. Add no `type:*`, no `area:*`.
- Comment: name exactly what is missing (for example Quark version, command, APK hash or error output) and say the Issue is reviewed again after the author replies.
- Leave the Issue open.

### Invalid

- Add `type:invalid`, remove `status:needs-info` if present.
- Comment with the reason in one or two sentences. Close with `gh issue close <N> -R $R --reason "not planned"`.

### Duplicate

Compare against all open Issues and Issues closed in the last 90 days. Search by key terms, error text and API names (`gh issue list -R $R --state all --search "<terms>"`), then read the candidates.

- Same problem or same proposal, high confidence: keep the older Issue. Add `type:duplicate` to the newer one, remove `status:needs-info`, comment with a link to the kept Issue, close it as not planned.
- Not sure: do not close. Tag normally and, in dry-run output or in the comment, name the suspected Issue so a human decides.

## 3. Comments

English, polite, short, no checklist IDs. Do not add a signature line. Never reveal internal tag logic beyond what the author needs.

## 4. Output

Per Issue: number, title, outcome, labels to add / remove, duplicate candidates checked, comment draft, and whether it would close. In dry-run end with "No change was made to GitHub."

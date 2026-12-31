---
name: triage-pr
description: Triage open PRs of ev-flow/quark-engine. Tags each unprocessed PR with type and area labels, checks duplicates, asks the author for a linked Issue when needed, or closes invalid and duplicate PRs. Use when asked to triage PRs, for example "triage PR 1002" or "run the daily PR triage". Dry-run by default.
---

# Triage PRs

Standard: `triage/TAGS.md` (tags, combination rules, definition of unprocessed). Read it fully first. Do not triage from memory.

## Mode

- **dry-run (default)**: only read GitHub. Print, per PR, the decision, the labels to add or remove, and the comment draft. Write nothing to GitHub.
- **apply**: write to GitHub. Use only when the user said "apply" explicitly in this request.

Reading uses `gh` read commands only (`gh pr list`, `gh pr view`, `gh pr diff`, `gh api` with GET). Writing means `gh pr edit`, `gh pr comment`, `gh pr close`, `gh label create`. Never write in dry-run. Never run `triage/labels.sh` yourself.

## 1. Pick the PRs

- Input is a PR number: use that PR only. Still require it to be unprocessed; if not, say so and stop.
- No number: list all unprocessed PRs.

```bash
R=ev-flow/quark-engine
ME=$(gh api user --jq .login)
gh pr list -R $R --state open --limit 500 \
  --json number,title,author,labels,createdAt,comments,isDraft,body,closingIssuesReferences
```

Keep a PR when it is not a draft, has no label starting with `type:`, and either it has no `status:needs-info`, or its author has a comment newer than the latest comment by `$ME`.

## 2. Judge each PR

Read the title, body, files and diff (`gh pr diff <N> -R $R`). Choose one outcome:

| Outcome | Meaning |
|---|---|
| Related, has Issue | About Quark, and linked to an existing Issue, or exempt (below). |
| Related, no Issue | About Quark, not exempt, and no Issue. |
| Unrelated | Not about Quark. |

**Linked Issue**: `closingIssuesReferences` is not empty, or the title or body references an existing Issue (`fixes #N`, `closes #N`, `resolves #N`, `#N`). Check that `#N` exists in `$R`.

**Exempt from the Issue requirement**:

- `type:release`
- `area:dependencies` (for example Dependabot PRs)
- Typo-only changes, and changes only in `area:readme` or `area:docs`

### Related, has Issue

1. Choose `type:*` and `area:*` by `triage/TAGS.md`.
2. Check duplicates (below).
3. Not duplicate: add the labels, remove `status:needs-info` if present. No comment needed.
4. Duplicate: see "Duplicate".

### Related, no Issue

- Add `status:needs-info`. Add no `type:*`, no `area:*`.
- Comment: ask the author to open or link an Issue that describes the problem, and say the PR is reviewed again after the reply.
- Leave the PR open.

### Unrelated

- Add `type:invalid`, remove `status:needs-info` if present.
- Comment with the reason in one or two sentences. Close with `gh pr close <N> -R $R`.

### Duplicate

Compare against all open PRs. Also compare against open Issues, but only to find another PR that already solves the same Issue: a PR that fixes an Issue is normal, not a duplicate.

- Same change, high confidence: keep the older PR. Add `type:duplicate` to the newer one, remove `status:needs-info`, comment with a link to the kept PR, close it.
- Not sure: do not close. Tag normally and name the suspected PR in the dry-run output or the comment.

## 3. Comments

English, polite, short, no checklist IDs. Do not add a signature line.

## 4. Output

Per PR: number, title, outcome, labels to add / remove, duplicate candidates checked, comment draft, and whether it would close. In dry-run end with "No change was made to GitHub."

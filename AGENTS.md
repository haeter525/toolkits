# Agent guide

## Reviewing Quark malware analysis reports

Everything about reviewing Quark malware analysis reports is in `reviews/`. Start with `reviews/README.md`: goals, reading order, directory layout, review steps and rules.

When asked to review a report, use the skill `review-quark-report` (`.agents/skills/review-quark-report/SKILL.md`). The review standard is `reviews/CHECKLIST.html`.

## Triaging Quark Issues and PRs

Everything about triage is in `triage/`. Start with `triage/README.md`.

When asked to triage Issues, use the skill `triage-issue` (`.agents/skills/triage-issue/SKILL.md`). For PRs, use `triage-pr`. The tag standard is `triage/TAGS.md`. Both skills are dry-run unless the user says `apply`. Never write to GitHub without it.

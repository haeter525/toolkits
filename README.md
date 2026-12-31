# Kits

This repo collects bots that help people and AI agents do repeatable work around Quark. Each kit lives in its own directory with its own README.

| Kit | Directory | Purpose | How to use |
|---|---|---|---|
| Reviewing Quark malware analysis reports | [`reviews/`](reviews/README.md) | A checklist and an agent skill for reviewing the family reports in `docs/source/malware_report.rst` of `ev-flow/quark-engine`. | Ask an agent: `Review PR <N> of ev-flow/quark-engine`. The skill `review-quark-report` runs the checklist. See [`reviews/README.md`](reviews/README.md). |
| Triaging Quark Issues and PRs | [`triage/`](triage/README.md) | A tag system and two agent skills that tag, de-duplicate and route the Issues and PRs of `ev-flow/quark-engine`. | Ask an agent: `Triage issue <N> of ev-flow/quark-engine`. The skills `triage-issue` and `triage-pr` run in dry-run mode unless you say `apply`. See [`triage/README.md`](triage/README.md). |

## Layout

- Each kit keeps its material under its own directory. Start with that directory's `README.md`.
- Agent skills live in [`.agents/skills/`](.agents/skills/) so that agents can load them. A kit's README names its skills.
- [`AGENTS.md`](AGENTS.md) is the entry point for agents. It points to each kit.

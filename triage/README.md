# Triage Quark Issues and PRs

Two agent skills and a tag system that triage the Issues and PRs of [`ev-flow/quark-engine`](https://github.com/ev-flow/quark-engine).

## Goals

For each unprocessed Issue or PR:

1. Judge its type and where it belongs, and tag it.
2. Judge whether it duplicates another Issue or PR.
3. Ask the author for missing information, or close invalid and duplicate items.

Tags are the hand-off. This kit does not wake any other agent.

## Contents

```
triage/
  README.md   This guide
  TAGS.md     Tag definitions, combination rules, definition of "unprocessed"
  labels.sh   Create the tags as GitHub labels (writes to GitHub)
```

Skills live in `.agents/skills/` so that agents can load them:

| Skill | Use |
|---|---|
| `triage-issue` | Triage Issues. |
| `triage-pr` | Triage PRs. |

## Flow

```mermaid
flowchart LR
    A["Pick unprocessed items"] --> B["Judge content"]
    B -- "sufficient" --> C["Add type and area tags"]
    C --> D{"Duplicate?"}
    D -- "no" --> E["Done"]
    D -- "yes" --> F["Tag type:duplicate, comment, close"]
    B -- "insufficient" --> G["status:needs-info, comment"]
    G --> H["Author replies, item is picked again"]
    B -- "invalid" --> I["Tag type:invalid, comment, close"]
```

For PRs, "sufficient" means related to Quark and linked to an Issue (release, dependency and documentation PRs are exempt). "Insufficient" means related to Quark but with no Issue. See each skill for details.

## Setup

1. Create the labels once, after the maintainer agrees: `triage/labels.sh ev-flow/quark-engine`. It is idempotent. Legacy labels are not touched.
2. Authenticate `gh` as the account that should post the comments. The skills never hard-code an account.

## Use

Ask an agent that loads project skills (for example Claude Code), from the repo root:

```
Triage issue 949 of ev-flow/quark-engine
Triage all unprocessed PRs of ev-flow/quark-engine
```

The default is **dry-run**: the agent only reads GitHub and prints what it would do. Add `apply` to write:

```
Triage all unprocessed Issues of ev-flow/quark-engine, apply
```

Run a dry-run first on a new batch, especially when back-filling existing Issues and PRs.

## Schedule

Triage is meant to run daily. Run the skill from your own scheduler (cron, launchd), for example:

```
claude -p "Triage all unprocessed Issues of ev-flow/quark-engine, apply"
```

This kit does not install a schedule.

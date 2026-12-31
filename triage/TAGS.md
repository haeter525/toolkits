# Triage tags

The tag system for Issues and PRs of `ev-flow/quark-engine`. Each tag is a GitHub label with the same name. `labels.sh` creates them.

- `type:*` answers what: what the Issue or PR is.
- `area:*` answers where: where the problem is.
- `status:*` answers how far: how far triage got.

Labels that do not start with `type:`, `area:` or `status:` (for example `bug`, `enhancement`, `need triage`) are legacy. Triage never reads, adds or removes them.

## Combination rules

- Exactly one `type:*`.
- At least one `area:*`, several allowed. Exception: `type:duplicate` and `type:invalid` carry no `area:*`.
- `type:performance` always comes with at least one `area:perf-*`. `area:perf-*` never comes with another type.
- `status:needs-info` is the only `status:*`. An item with it carries no `type:*` and no `area:*`, because triage could not decide them.
- When a decision is unclear, prefer the lower-risk tag and say why in the comment or the dry-run output. Never guess an `area:*`: use `area:other` when none fits.

## type

| type | Definition |
|---|---|
| `type:bug` | An existing feature gives an unexpected output. |
| `type:performance` | An existing feature uses memory, CPU or time beyond expectation. |
| `type:enhancement` | Wants to adjust the output of an existing feature. |
| `type:new-feature` | Wants a feature that does not exist yet. |
| `type:question` | Asks how to use Quark or asks to clarify its behavior. |
| `type:release` | Publishes a Quark PyPI version. |
| `type:invalid` | Content not related to Quark. |
| `type:duplicate` | Duplicates an existing open Issue or PR. |

Boundary between `type:enhancement` and `type:new-feature`: ask whether the feature already produces an output.

| Request | Type |
|---|---|
| Add a column to the existing summary report | `type:enhancement` |
| Make an existing CLI message clearer | `type:enhancement` |
| Support a new report format that Quark cannot export now | `type:new-feature` |
| Add a new command or API | `type:new-feature` |

When you cannot decide, use `type:enhancement`.

## area

| Group | area | Definition |
|---|---|---|
| Function | `area:analysis-logic`, `area:core-library`, `area:rule-generation` | The problem is in Quark's analysis logic, in the APK-parsing core libraries (Androguard, Rizin, ...), or in the rule-generation feature. |
| Rules | `area:rules` | The problem is in the content of a detection rule (the `quark-rules` repo), not in the rule-generation feature. |
| Performance | `area:perf-memory`, `area:perf-cpu`, `area:perf-speed` | The problem is resource use or run time. |
| Interface | `area:cli`, `area:quark-api`, `area:quark-report`, `area:quark-script`, `area:quark-agent`, `area:ai-plugin` | The problem is in a way to operate Quark. |
| Package | `area:pypi`, `area:docker`, `area:kali` | The problem is in the package users obtain. |
| Documentation | `area:readme`, `area:docs` | The problem is in documentation. |
| Operation | `area:github-workflow`, `area:tests`, `area:dependencies` | The problem is in the infrastructure for Quark development and release. |
| Other | `area:other` | None of the above. |

## status

| status | Definition |
|---|---|
| none | Not triaged yet, or triaged with a `type:*`. |
| `status:needs-info` | Triage cannot decide. The author must add the missing information. |

An item is **unprocessed** when it is open, it is not a draft PR, it has no `type:*`, and either of these holds:

- It has no `status:needs-info`.
- It has `status:needs-info` and the author commented after the latest triage comment.

Everything else is skipped.

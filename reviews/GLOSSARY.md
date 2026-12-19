# Glossary

Vocabulary for reviewing Quark malware analysis reports. For terms not listed, follow the official Quark documentation and MITRE ATT&CK.

## Report and workflow

| Term | Definition | Avoid |
|---|---|---|
| Analysis report / report | One section per malware family in `docs/source/malware_report.rst` (quark-engine repo). | |
| Identified Well-Known Threats | The section of each report that lists MITRE techniques and whether Quark confirmed them. | |
| Coverage-gap notes | The end of that section. It explains which techniques Quark did not confirm and why. Important: the heading must match the body text. | "No related behavior detected" or "Not tested" as a standalone heading |
| Gap / G1–G4 | The four fixed Coverage-gap categories. | |
| Report-generation workflow | The automated program that produces reports (currently maintained by 宇翔, internal project codename RuleForge). It has its own filters and thresholds. It is not part of Quark. | Mentioning RuleForge, threat-intelligence step or validator in the report body |
| Representative sample | The sample the report uses to draw the behavior map. | |
| Reviewer | 呂昇峰 (GitHub: `haeter525`). | |
| Author | Currently `aiden00713`, the Jacky Chung (明勳) in the chat. Treated as the same person (inference, based on matching PR reply times and chat). | |
| Xiang-ge / 宇翔 | Maintains the report-generation workflow and rule generation. He decides workflow questions such as the new-rule threshold. | |

## Quark concepts

| Term | Definition |
|---|---|
| Rule | A Quark rule describes a combination of two APIs (or keywords). A rule is based on Android framework APIs or third-party APIs. |
| Confidence | How far a rule matches. 100% means all conditions hold, including data flow. Evidence: Escobar T1429 "related rules reach at most level 4, so Quark did not confirm the full data flow". |
| Behavior map | A behavior graph that Quark builds from matched rules, including call order. Reports use it to support a technique. Whether a map is produced depends on the report-generation workflow's filters, not on a Quark limit. |
| Parent method | The method that calls both APIs of a rule. Even if the two APIs are called by different child methods, Quark detects them when those child methods share a parent method within three levels (inclusive) upward. |
| Keyword matching rule | A rule that only looks for string keywords inside the method that directly calls a given API. |
| Related rule | A rule the report-generation workflow considers to correspond to a technique. The mapping can be too broad (BrasDex 10/31). |
| Detection rate | The share of samples Quark rates High Risk. |

## MITRE concepts

| Term | Definition |
|---|---|
| Technique | A MITRE ATT&CK Mobile technique ID, for example T1430. |
| Software entry | MITRE's entry for a malware family, for example S0305 SpyNote. For a family with no entry, see CHECKLIST B1.1 for the source of the technique list. |
| Technique list | The set of techniques the report tests. It needs a traceable source (CHECKLIST A3.2, B1.1). |

## Internal terms (must not appear in the report body)

Terms that appeared in merged reports and that a reviewer or author called tool-internal:

| Term | Change to | Case |
|---|---|---|
| alignment check / MITRE alignment check | "We think the evidence is insufficient" or "The evidence Quark collected does not demonstrate the technique" | CapraRAT 11/10; FurBall 11/13 |
| this run / this run's records | Delete, or rewrite as a statement the report itself can verify | Escobar 11/19 |
| RuleForge | Delete, or rewrite as a description the report's reader can follow | FurBall 11/12 |
| threat-intelligence step / detection alias | Describe what was actually done | FurBall 11/13 |
| behavior-map step / behavior-map cluster / cluster | Describe the code behavior actually seen | BrasDex 10/31; Escobar |
| validator | "we" | WyrmSpy 11/28 |
| renamed (workflow leftover) | Delete, and give the real reason | WyrmSpy 11/28 |
| rule pool | Quark built-in rule set (or built-in rule set) | FurBall, Escobar; confirmed by the reviewer 12/19 |
| RULE_HIT / per-sample check | Delete | BTMOB, BrasDex |

For the detailed list and counts, see `reviews/OPEN-ITEMS.md`.

# Quark Engine Mechanism (for agents reviewing reports)

## 0. Getting the source and version

```bash
git clone https://github.com/ev-flow/quark-engine
cd quark-engine
git checkout 739874f962e9d50cca7076c46610e5dcf1fde184
```

- Commit read: `739874f962e9d50cca7076c46610e5dcf1fde184` (`git log -1 --format=%cd`: 2026-12-17).
- The clone's `origin` is `https://github.com/ev-flow/quark-engine`. The README and the headers of `quark/core/*.py` still say `quark-engine/quark-engine` (`README.md:14`).
- Every `path:line` in this document is relative to the repo root and refers to the commit above. "(inference)" = derived from the code, not read directly. "(unconfirmed)" = could not be confirmed from this repo.
- Scope: reads only `quark-engine`. How rules are generated is covered in `quark-rule-generate`, not here. The report (`docs/source/malware_report.rst`) is written by hand or semi-automatically. No code in this repo produces it (see §5).

## 1. Overview and how to run

- Quark is a static analysis tool for Android malware. Its core is the "five-stage detection theory". It matches rules (a combination of two APIs) against Dalvik bytecode and gives a confidence level (`CLAUDE.md` "What is Quark Engine" and "Core analysis pipeline"; implemented in `quark/core/quark.py:615` `Quark.run`).
- Input: APK or DEX (`quark/core/apkinfo.py:39`; `quark/core/quark.py:626-629` tells `APK` from `DEX` by `ret_type`). It analyzes only the DEX bytecode and manifest permissions in the file. No code path downloads or runs an external payload (static). Exception: the optional `--dynamic-resolve` runs methods with DexTrace to resolve encrypted strings (`quark/cli.py:163-167`, `quark/core/quark.py:187-192, 556-567`). It is off by default and is used only when static keyword matching finds nothing.
- CLI entry `quark/cli.py`:
  - `-a/--apk` (repeatable, `cli.py:60-66`), `-r/--rule` rule directory (default `config.DIR_PATH` = `~/.quark-engine/quark-rules/rules`, `quark/config.py:7-9`; `cli.py:67-74`).
  - `-s` summary, `-d` detail, `-o` JSON, `-t/--threshold` (shows only rows with confidence ≥ threshold; values 100/80/60/40/20, `cli.py:93-98`), `-g/--graph` (`png`/`json`, `cli.py:76-83`), `-c/--classification` (`cli.py:84-90`), `-l/--label`, `-C/--comparison`, `--generate-rule <dir>` (`cli.py:127-132`), `--core-library` (`cli.py:135-143`), `--multi-process`, `--dynamic-resolve`.
  - `freshquark` downloads the latest rules (`CLAUDE.md` Commands; `quark/freshquark.py`; rule repo source `config.SOURCE = https://github.com/quark-engine/quark-rules`, `config.py:8`).
  - `quark/rules/` in the repo holds only the example rule `sendLocation_SMS.json` (`CLAUDE.md` "Rules").
- Examples: `quark -a sample.apk -s` (summary), `quark -a sample.apk -d`, `quark -a sample.apk -r rules/ -o out.json`, `quark -a sample.apk -s -c -g png` (`CLAUDE.md` Commands).

## 2. Rule JSON format

Example: `quark/rules/sendLocation_SMS.json`

```json
{ "crime": "Send Location via SMS",
  "permission": ["android.permission.SEND_SMS", "...ACCESS_COARSE_LOCATION", "...ACCESS_FINE_LOCATION"],
  "api": [
    {"class": "Landroid/telephony/TelephonyManager", "method": "getCellLocation", "descriptor": "()Landroid/telephony/CellLocation;"},
    {"class": "Landroid/telephony/SmsManager", "method": "sendTextMessage", "descriptor": "(Ljava/lang/String; ... )V"} ],
  "score": 4, "label": ["location", "collection"] }
```

`quark/core/struct/ruleobject.py` reads the fields (`ruleobject.py:34-49`):

| Field | Meaning | Source |
|---|---|---|
| `crime` | Behavior description; one source of the "Behaviors detected" text in reports | `ruleobject.py:34` |
| `permission` | List of required permissions (stage 1) | `ruleobject.py:35`, `quark.py:625-629` |
| `api` | Two APIs, in order: first, then second; each has `class`/`method`/`descriptor` | `ruleobject.py:37-44` |
| `score` | Rule severity score, used for the risk level (see §4) | `ruleobject.py:46`, `ruleobject.py:124` `get_score` |
| `label` | List of behavior labels, used by the `-l` label report | `ruleobject.py:49`, `cli.py:339-347` |
| `api[i].match_keywords` (optional) | Keyword rule: matches the argument strings of that API call | `ruleobject.py:93-112` |

- If `descriptor` contains no whitespace, loading converts it to the androguard format with spaces between parameters (`ruleobject.py:39-44`, `quark/utils/tools.py:48`).
- A rule must have exactly `api[0]` and `api[1]`. `Quark.run` reads `rule_obj.api[0]` and `api[1]` directly (`quark.py:632-641`). On "a rule = two APIs or one keyword": a keyword rule still has two APIs. It only adds `match_keywords` to an API (`ruleobject.py:93-112`). **No rule type in the code relies on a single keyword alone** (inference: `run()` always requires two APIs).
- Regex keyword support: `_match_keywords(values, keywords, regex)` has a `regex` parameter (`quark.py:163-178`). But `Quark.run` does not pass `regex` when it calls `check_parameter` (`quark.py:710-716`). So the CLI rule flow uses substring matching (`kw in v`, `quark.py:165`). Regex is only for the script API and other callers (inference).

## 3. Analysis flow

### 3.1 Loading the APK (apkinfo backend)

- `Quark.__init__` picks the backend by `core_library` (`quark.py:187-217`): `dextrace` (default, `quark.py:187`, `default="dextrace"` at `cli.py:135-143`), `shuriken`, `rizin`, `radare2`, `androguard`.
- Backend interface `BaseApkinfo` (`quark/core/interface/baseapkinfo.py`). DexTrace backend: `quark/core/dextraceapkinfo.py:56-`. Permissions come from `parse_manifest` (`dextraceapkinfo.py:99-107`). The call graph comes from `extract_api_calls` (comment at `dextraceapkinfo.py:62-64`). The reverse and forward call tables are `_callers_by_callee`/`_calls_by_caller` (`dextraceapkinfo.py:113-115`).
- Note: at this commit the default backend is `dextrace`, not androguard as older documents often say. If a report says "analyzed with androguard", check it against the version used (unconfirmed: the version and backend used when the report was generated).
- Backend-related xref: `upperfunc(m)` = the set of methods that call `m` directly; `lowerfunc(m)` = the methods `m` calls directly, with their order/offset (`dextraceapkinfo.py:199-205`, `apkinfo.py:264-277`).

### 3.2 Terms

- **parent method (mutual parent)**: the method that calls both APIs (directly or indirectly). It is also where stages 4 and 5 are decided (`quark.py:684-705`; the parameter name `mutual_parent` of `check_sequence`, `quark.py:307-313`).
- **child method / wrapper**: a method between the parent and the target API. The parent calls it directly, and it eventually calls the API. The code calls it `wrapper` (`first_wrapper`/`second_wrapper`, `quark.py:697-705`; `find_previous_method`, `quark.py:222-252`). If the parent calls the API directly, the wrapper is the API itself.
- "child" is not a formal identifier in the code. It is the wording of Quark documents and reports (inference).

### 3.3 Five stages and confidence (`Quark.run`, `quark.py:615-736`)

Confidence = number of True values in `check_item` × 20% (`quark.py:769-772`; `check_item` has 5 entries, `ruleobject.py:33`). Stages run in order. A failed stage stops the run (`return`):

| Stage | Confidence | What it checks | Code |
|---|---|---|---|
| 1 Permission | 20% | Whether `rule.permission` is a subset of the APK permissions. **If the input is DEX (not APK), it counts as passed** | `quark.py:625-629` |
| 2 Single API | 40% | **Either** the first or the second API exists in the APK method table | `quark.py:630-651` |
| 3 Both APIs | 60% | **Both** APIs exist | `quark.py:653-662` |
| 4 Sequence | 80% | A common parent exists, and in the parent the call to first (through its wrapper) comes before the call to second | `quark.py:664-707`, `check_sequence` `quark.py:307-355` |
| 5 Data flow | 100% | Inside that parent, the `PyEval` emulator tracks registers. The first and second calls share the same value (argument flow). With a keyword, the keyword must also match | `quark.py:708-725`, `check_parameter` `quark.py:451-530` |

Details:

- **"API exists" is not "API is called"**: stages 2 and 3 only check whether `find_api_usage` can find the method (`quark.py:571-613`). Only after that does stage 4 use `upperfunc` to find callers. If it finds no caller, it prints a warning and does `continue` (`quark.py:674-683`).
- **API matching fields**: `class`, `method`, and `descriptor`. The DexTrace backend's `find_method` looks up the normalized class exactly, then checks `m.name == method_name` and `m.descriptor == descriptor` (`dextraceapkinfo.py:181-196`). The androguard backend uses the class after `re.escape` (no `$` anchor, so a prefix match), the method wrapped in `^…$`, and the descriptor (`apkinfo.py:225-262`).
- **Subclass extension**: if no exact match exists, `find_api_usage` looks for a method with the same name and descriptor, no bytecode (an external/framework method), and a class whose inheritance chain contains the rule class (`quark.py:581-611`). So an app subclass calling a framework method can also hit, not only an override.
- **Effect of obfuscation** (inference, from the matching logic above): rules match the class/method/descriptor of Android framework APIs. These names are not obfuscated (the framework is not obfuscated). What gets obfuscated is the app's own method names. That only changes the display names of parent/child. It does not affect detection. But when strings are encrypted, keyword rules fail (`match_keywords` matches static constant strings, `quark.py:532-569`), unless `--dynamic-resolve` is on. Reflective calls and dynamic loading (external DEX loaded by `DexClassLoader`) do not appear in the static call graph (inference; the code does not handle external payloads).
- **Depth limit (3 layers)**: `MAX_SEARCH_LAYER = 3` (`quark.py:181`). `find_intersection(first_set, second_set, depth=1)` (`quark.py:254-275`): the two sets start as the direct callers of the two APIs (`upperfunc`, `quark.py:676-677`). If they intersect, the intersection is the parent. Otherwise `method_recursive_search` sets `depth += 1`. If `depth > 3` it returns `None` (`quark.py:277-305`). Otherwise it expands each set up one more layer (sets accumulate; the previous layer is kept). Result:
  - depth=1: one method calls both APIs **directly** (same method).
  - depth=2: one more layer up. depth=3: two more layers up (the maximum).
  - So between the parent and an API there are at most **3 call levels** (API ← child ← child' ← parent; that is, a child chain of at most 2 methods plus the parent). The claim "a common parent within 3 layers" **matches the code**. You can cite `MAX_SEARCH_LAYER=3`. The specific number "12/19" that the reviewer claimed is **unconfirmed** in this repo (it cannot be derived from `quark.py` alone; check it against that report's sample).
- **Finding the wrapper has no depth limit**: after a parent is chosen, `find_previous_method` recurses upward until the parent is in the caller set. Only `visited_methods` prevents cycles (`quark.py:222-252`). In practice the 3-layer limit above bounds it (inference).
- **Same method vs common parent**: when both APIs are in the same method, that method is the parent and the wrapper is the API itself (depth=1). Only when they are not in the same method does it go to the common-parent search (depth 2~3). Both cases enter the stage 4 sequence check.
- **Stage 4 sequence**: `check_sequence` takes the parent's `lowerfunc` (sorted by offset), keeps the calls of the first/second wrappers, and checks whether the sequence contains `[first, second]` as a contiguous subsequence (`quark.py:307-355`; `contains` in `quark/utils/tools.py:35-45`). Note the order: `api[0]` first, `api[1]` second.
- **Stage 5 data flow**:
  - `_evaluate_method` uses `PyEval` to emulate the parent's bytecode line by line. It handles only the instructions in the `PyEval.eval` table: `invoke-*`, `move-result*`, `const*`, `iget/iput`, `array-*`, cast, and so on (`quark.py:357-381`, `quark/evaluator/pyeval.py:37-`, the PyEval section of `CLAUDE.md`).
  - `findMethodCallPairs` finds a second call whose argument value node has a first call among its "prior calls" (`quark.py:1018-1052`; `iteratePriorCalls` in `quark/core/struct/valuenode.py:231-240`). That is, the return value of first, or a register it affects, flows into an argument of second.
  - Rules match **method calls** (`invoke-*`). Field reads (`iget/sget`) and XOR/arithmetic instructions are not matched by rules. `PyEval` can track a value passed through `iget/iput`, `move`, and `const`, but the `api` of a rule can only describe methods (`ruleobject.py:37-44`). So "Quark rules match method calls, not field reads or XOR instructions" holds (`findMethodCallPairs` compares only `call.method == pattern`, `quark.py:1033-1049`).
  - The data flow is evaluated **inside the parent method**, at the call sites of the wrappers (`check_parameter(parent_function, first_wrapper, second_wrapper, ...)`, `quark.py:710-716`). It is not a full taint analysis across the whole child chain (inference: `_evaluate_method` emulates the bytecode of the parent method only).
- **Keyword rules**: `match_keywords` sits on `api[i]` (`ruleobject.py:93-112`). In stage 5, for each (first, second) call pair already found, it takes the **prior Primitive constants of that call's arguments** (`iteratePriorPrimitives`) and does substring matching (`quark.py:532-569`, `quark.py:425-449`). It passes if at least one keyword hits (`quark.py:447-449`). If neither API gives a keyword, it uses the normal data-flow check (`quark.py:421-424`).
  - Search scope: the constants **in the parent method** that are passed as arguments to the wrapper call (the parent is what gets evaluated, `quark.py:480-499`). The checklist statement "keyword searches only the strings in the method that directly calls the API" is **slightly off from the code**. In fact it searches the constants inside the parent (the common parent method) that flow into the arguments of that call. The two are the same when the parent calls the API directly. If a wrapper builds the string deeper in a child, the keyword cannot see it (inference: the bytecode of the child is not evaluated).
  - String constants only: `const-string` and similar are handled by `PyEval` (`pyeval.py:61-63`). A string that passed through an operation (such as XOR decryption) cannot be matched.
- **Other general limits**: every `check_item` lives on the rule object. `run` calls `clean_result()` first (`quark.py:620`, `analysis.py:75-80`), but the caller is responsible for resetting the rule object's own `check_item` (unconfirmed).

## 4. Risk level and score

- Single rule: `weight = (2^(confidence_stages-1) × score) / 2^4`; `confidence_stages=0` gives 0 (`ruleobject.py:124-133`, `get_score`). For example score=4: 20%→0.25, 40%→0.5, 60%→1, 80%→2, 100%→4.
- Whole APK: `score_sum` = the sum of `score` over all rules, **including rules that did not hit** (`generate_json_report`/`show_summary_report` add `score` for every rule, `quark.py:839-841, 878-880`). `weight_sum` = the sum of `weight` over all rules.
- Levels (`quark/utils/weight.py:19-49`, based on `score_sum`):
  - `weight_sum ≤ score_sum/2^3`: Low Risk (`weight.py:37-40`; the first two branches both return Low)
  - `score_sum/2^3 < weight_sum ≤ score_sum/2^1`: Moderate Risk (`weight.py:43-46`)
  - `weight_sum > score_sum/2`: High Risk (`weight.py:49`)
  - So High means "the weighted sum exceeds half of the full-score sum of all rules".
- `total_score` = `int(score_sum + 0.5)` (`quark.py:760`). JSON fields: `md5`, `apk_filename`, `size_bytes`, `threat_level`, `total_score`, `crimes[]` (`rule`, `crime`, `label`, `score`, `weight`, `confidence`, `permissions`, `native_api`, `combination`, `sequence`, `register`, `quark.py:823-835`).
- **"Rules Classification"** (`-c`, "rule classification" in reports) is **not the same thing** as the risk level. It groups rules by parent method and draws the call references between parents (see §5).

## 5. Report output and Behavior Map

- `-s` summary table columns: `Filename, Rule, Confidence, Score, Weight` (`analysis.py:13-16`; `quark.py:843-853`). `-s` prints `Total Score` and the risk level (`cli.py:376-381`).
- `-d` detail: lists, in order, "1.Permission Request / 2.Native API Usage / 3.Native API Combination / 4.Native API Sequence / 5.Native API Use Same Parameter". Stages 4 and 5 show the parent methods that passed (`quark.py:952-996`).
- `-g/--graph`: for each entry of `call_graph_analysis_list` (only entries that pass stage 5 are added, `quark.py:514`) it calls `call_graph` (`quark/utils/graph.py:35-`) and draws with graphviz. Title `Potential Malicious Activity: <crime>`, subgraphs `Mutual Parent Function` (parent) and `Wrapped Functions` (wrapper), output file name `{parent}_{first_call}_{second_call}` (`graph.py:45-72`). For the `json` option of `--graph` see `cli.py:76-83`; the content of the `json` output was not read closely (unconfirmed).
- `-c/--classification` (`quark.py:1006-1016`, `quark/utils/output.py`): aggregates `crime` keyed by parent (`output.py:44-51`). Then it checks whether a parent calls another parent within 3 layers of `lowerfunc` (`_search_cross_references`, `output.py:54-81`; the depth is also `MAX_SEARCH_LAYER`). It outputs a table, `rules_classification.json`, and `rules_classification.png` (`output.py:106-170`). The graph title is `Reference Tree of Rule Classification` (`output.py:12-27`).
- **"Behavior Map" and "Behaviors detected by Quark" are not output terms in the Quark code**: in the whole repo they appear only in `docs/source/malware_report.rst` (for example around lines 20-60 of that file: a figure + "Behaviors detected by Quark: * Run shell script (#00069)"). The content is the `crime` description plus the rule number (`#00069` is the number in the rule file name; inference). No code produces that text format or the "behavior map" figure (grep `Behaviors detected|behavior map` finds nothing under `quark/`). The figure may be derived from the `-g` call graph or the `-c` classification graph, but this repo does not confirm that.
- **Quark itself has no filter that outputs only inside the app's own package**: `Quark.run`, `check_parameter`, `call_graph`, and rules classification do not filter parents by the app package name (`quark.py:615-736`, `graph.py:35-`, `output.py:38-81`). `grep -rniE "package_name|packageName"` finds hits only in manifest/agent/forensic/frida and apkpatcher code, unrelated to analyzing parents (not traced one by one; inference). So if the checklist statement "a behavior map is produced only when at least one parent is in the app's own package" is true, it must be a filter in the **report-generation flow** (`quark-rule-generate` or manual work), **not a Quark limit**. This is consistent with the checklist.

## 6. Handling of SDK / third-party / library code

- The engine **does not distinguish** third-party SDKs from the app's own code. The classes of all DEX in the APK enter the call graph. A parent can be an ad SDK, the Support library, and so on (`all_methods` and `custom_methods` separate only "external (framework/stdlib)" from "not external", `dextraceapkinfo.py:170-178`).
- The only boundary is "is it an Android API": the DexTrace backend treats names starting with `Landroid/`, `Ljava/`, `Ljavax/`, `Lkotlin/` as framework (`dextraceapkinfo.py:686-694`). In other backends `MethodObject.is_android_api()` has a longer prefix list, including `Lcom/google/android/`, `Lorg/apache/`, `Lorg/json/` (`quark/core/struct/methodobject.py:23-35-`). This only affects whether `wrapper_lookup` expands further (`graph.py:14-32`) and lists such as `custom_methods`. It is not a rule detection filter.
- Note: different backends use different framework prefix sets (inference: for the same APK, `custom_methods` and wrapper drawing may differ slightly between backends).
- So the judgment "the SDK causes a false positive / it is not the app's own behavior" belongs to the **manual/report flow**. Quark only gives the full name of the parent method (`class` + `method`). The reviewer judges from the class path.

## 7. Mapping to the review checklist

- **A4 Quark mechanism**:
  - Five stages and confidence 20/40/60/80/100 → §3.3. 100% means stage 5 (data flow) holds, not just "both APIs appear".
  - "At most 3 layers" → `MAX_SEARCH_LAYER = 3` (`quark.py:181`); API→parent has at most 3 call levels (§3.3).
  - Matches method calls, not field reads or XOR instructions → holds (§3.3).
  - Static analysis; does not run or download a payload; only `--dynamic-resolve` is an exception (§1).
  - The default backend is DexTrace, not androguard (§3.1).
- **A5 Behavior map reading**: Quark's "Behaviors detected" and "behavior map" are not engine output terms (§5). In the figure, parent=`Mutual Parent Function` and wrapper=`Wrapped Functions`. One figure = one (parent, first_call, second_call) that passed stage 5 (100%). Rule classification ≠ risk level (§4, §5).
- **A6 New-rule generation mechanism**: this repo has only `quark/rulegeneration.py` and the CLI `--generate-rule` (`cli.py:127-132`, `cli.py:416-424`). It is not the flow the checklist describes ("hit rate over the family samples, re-scoring the whole corpus"). That flow should be in `quark-rule-generate` (not read here; **unconfirmed**).
- **B3/B4 gap reasons**:
  - Why a technique has no map: a rule with confidence < 100% does not enter `call_graph_analysis_list` (only stage-5 passes do, `quark.py:514`).
  - Why an API exists but does not hit: stages 2/3 only check "exists". Stage 4 needs a common parent within 3 layers and the right order. Stage 5 needs the data flow to connect (§3.3).
  - String encryption, reflection, dynamic loading, and XOR make keyword or call-graph detection miss (§3.3 "Effect of obfuscation").
  - Separating SDK from app package: Quark does not do it (§6).
- **C1 Internal terms**: `crime` (rule description), `label`, `score`, `weight` (weighted value of a single rule), `parent`/`wrapper` (code terms; child method in reports = wrapper), `rule classification` (§4/§5), `confidence` (§3.3).

## 8. Known differences from common report claims

| Claim | Verdict | Basis |
|---|---|---|
| Rule = two APIs (or with a keyword); confidence 20/40/60/80/100% | **Correct** (the keyword is added to an API, not a separate rule type) | `quark.py:632-641`, `ruleobject.py:93-112`, `quark.py:769` |
| 100% = all conditions hold, including data flow | **Correct** (includes stage 1 permission; permission is skipped for DEX input) | `quark.py:625-629, 708-722` |
| When two APIs are called by different child methods, detection needs a common parent within 3 layers | **Correct** (`MAX_SEARCH_LAYER=3`; depth counts from 1, gives up at `>3`) | `quark.py:181, 254-305` |
| "12/19" (claimed by the reviewer) | **Unconfirmed** (no such number in the code; check the report) | — |
| Rules match method calls, not field reads or XOR | **Correct** | `quark.py:1033-1049` |
| Keyword rules search only the strings in "the method that directly calls the API" | **Mostly correct but imprecise**: in fact it searches the constant strings inside the parent method that flow into the call's arguments, with substring matching only (no regex in the CLI) | `quark.py:480-499, 532-569, 163-178, 710-716` |
| A behavior map is produced only when at least one parent is in the app's own package | **Not a Quark limit** (the engine has no package filter); whether it is a filter in the report-generation flow is **unconfirmed** in this repo | `quark.py:615-736`, `graph.py:35-`, `output.py:38-81` |
| "Quark uses androguard by default" | **Wrong (this commit)**: the default is `dextrace` | `cli.py:135-143`, `quark.py:187` |
| "High Risk = many rules hit" | **Imprecise**: it is `weight_sum > score_sum/2`, and `score_sum` includes all rules (including those not hit) | `weight.py:19-49`, `quark.py:839-841` |
| "Rules Classification = risk grading" | **Wrong**: it is the grouping of parent methods and the call-reference graph between parents | `output.py:38-81, 106-170` |
| "Quark downloads/runs dynamically loaded payloads" | **Wrong**: purely static; only `--dynamic-resolve` runs methods with DexTrace to resolve strings, off by default | `cli.py:163-167`, `quark.py:556-567` |
| "Obfuscation makes API matching fail" | **Mostly wrong**: it matches framework API names; only the app's internal method names are obfuscated, which does not affect detection. String encryption does affect keywords | `quark.py:571-611` (matches framework class/method/descriptor) |
| New-rule flow (at least half of the family samples hit, whole-corpus re-scoring, negative scores not adopted…) | **Unconfirmed in this repo**; belongs to `quark-rule-generate` | — |

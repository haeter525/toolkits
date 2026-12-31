#!/usr/bin/env bash
# Create or update the triage labels on a repository. Idempotent.
# Usage: triage/labels.sh [owner/repo]   (default: ev-flow/quark-engine)
# This WRITES to GitHub. Run it only after the maintainer agrees.
set -euo pipefail

REPO="${1:-ev-flow/quark-engine}"

create() { gh label create "$1" -R "$REPO" --color "$2" --description "$3" --force; }

# type: what is it
create "type:bug"         d73a4a "Existing feature gives unexpected output"
create "type:performance" fbca04 "Existing feature uses unexpected memory, CPU or time"
create "type:enhancement" a2eeef "Adjust the output of an existing feature"
create "type:new-feature" 0e8a16 "Add a feature that does not exist yet"
create "type:question"    d876e3 "Ask how to use Quark or clarify its behavior"
create "type:release"     5319e7 "Publish a Quark PyPI version"
create "type:invalid"     e4e669 "Not related to Quark"
create "type:duplicate"   cfd3d7 "Duplicates an existing Issue or PR"

# area: where is it
for a in analysis-logic core-library rule-generation rules; do
  create "area:$a" 1d76db "Analysis logic, core library, rules"
done
for a in perf-memory perf-cpu perf-speed; do
  create "area:$a" fbca04 "Resource usage or run time"
done
for a in cli quark-api quark-report quark-script quark-agent ai-plugin; do
  create "area:$a" 0075ca "Interface to operate Quark"
done
for a in pypi docker kali; do
  create "area:$a" 5319e7 "Package users obtain"
done
for a in readme docs; do
  create "area:$a" c5def5 "Documentation"
done
for a in github-workflow tests dependencies; do
  create "area:$a" bfd4f2 "Development and release infrastructure"
done
create "area:other" ededed "None of the other areas"

# status: where is it in triage
create "status:needs-info" fef2c0 "Triage is blocked until the author adds information"

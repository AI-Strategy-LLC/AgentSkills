#!/usr/bin/env bash
# Render an agent for goose.
#   Usage: goose.sh <agent-base-dir>
#   Emits the final <name>.md file to stdout.
#
# goose reads only `name`, `description` and `model` from agent frontmatter.
# `model` is omitted: our canonical aliases (opus/sonnet/haiku) are not goose
# model IDs, and an absent value inherits the session model. There is no
# per-agent tool allowlist. References are inlined because goose loads only
# the *.md files in the agents directory itself.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=./_lib.sh
. "$here/_lib.sh"

base="${1:?usage: goose.sh <agent-base-dir>}"
meta="$base/metadata.yaml"
body="$base/agent.md"

[ -f "$meta" ] || { echo "goose.sh: no metadata.yaml in $base" >&2; exit 1; }
[ -f "$body" ] || { echo "goose.sh: no agent.md in $base" >&2; exit 1; }

name=$(meta_top_unquoted "$meta" name)
description=$(meta_top "$meta" description)

[ -n "$name" ] || { echo "goose.sh: metadata.yaml in $base has no name" >&2; exit 1; }
[ -n "$description" ] || { echo "goose.sh: metadata.yaml in $base has no description" >&2; exit 1; }

printf -- '---\nname: %s\ndescription: %s\n---\n\n' "$name" "$description"
cat "$body"
# goose refuses a delegation made from inside a subagent.
printf '\n\n## Running under goose\n\nYou cannot delegate from inside a subagent. Where these instructions hand work to another agent, do that work yourself, in this context.\n'
inline_references "$base"

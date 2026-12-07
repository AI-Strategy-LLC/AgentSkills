# Goose CLI Support Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add goose as a full install target (skills and subagents).

**Architecture:** A `goose.sh` renderer plus a `goose` case in each per-CLI helper of both installers. Skills share `~/.agents/skills/`.

**Tech Stack:** bash, awk.

**Spec:** `docs/superpowers/specs/2026-12-07-goose-support-design.md`

## Global Constraints
- CLI id: `goose`. Agents: `~/.agents/agents/<name>.md`, flat. Skills: `~/.agents/skills/`.
- Frontmatter: `name` and `description` only. No `model`, no `tools`.
- No recipes, no `.goosehints`, no edits to goose `config.yaml`.
- Edit renderers in `agents/renderers/` only, then run `bin/sync-ato.sh`.

## Review Focus
- `--uninstall --for goose` removes only manifest-listed files in `~/.agents/`, never user-authored agents (Task 2).
- `--uninstall --for goose` while another CLI uses `~/.agents/skills/` keeps the shared skills (Task 2).
- Same agent also in `~/.claude/agents/`: goose runs our copy (Task 4).
- Same skill in `~/.agents/skills/` and `~/.claude/skills/`: listed once (Task 4).
- Existing hand-written `~/.agents/agents/<other>.md` survives reinstall (Task 2).

---

### Task 1: Renderer
**Files:** Create `agents/renderers/goose.sh` (mode 755), mirror `ato/agents/renderers/goose.sh`. Modify `bin/sync-ato.sh` (PAIRS), `agents/renderers/tests/smoke.sh`.
**Produces:** `goose.sh <agent-base-dir>` writes the agent to stdout.

- [ ] Add to smoke.sh, before the codex block:
```bash
out=$("$renderers/goose.sh" "$base")
grep -q '^name: branch-review$' <<<"$out" || fail "goose: missing name"
grep -q '^description: "' <<<"$out" || fail "goose: missing description"
! grep -q '^model:' <<<"$out" || fail "goose: must not emit model"
! grep -q '^tools:' <<<"$out" || fail "goose: must not emit tools"
grep -q '^## Step 1 — Gather' <<<"$out" || fail "goose: body missing"
out=$("$renderers/goose.sh" "$renderers/../base/global-scope/deep-review")
grep -q '^## Bundled references (inlined)$' <<<"$out" || fail "goose: references not inlined"
```
- [ ] Run `bash agents/renderers/tests/smoke.sh`; expect failure (goose.sh missing).
- [ ] Write `goose.sh` on the model of `pi.sh` (same helpers, same required-field errors, `inline_references`), without the tools line.
- [ ] Add `"agents/renderers/goose.sh:ato/agents/renderers/goose.sh"` to PAIRS; run `bin/sync-ato.sh`.
- [ ] Smoke test passes; `bin/sync-ato.sh --check` exits 0. Commit.

### Task 2: Installers
**Files:** Modify `install.sh`, `ato/install.sh`, `install.ps1`, `ato/install.ps1` (help only).
**Consumes:** `goose.sh`.

- [ ] Run `bash install.sh --from . --dest "$T" --for goose -y` (T = fresh temp dir); expect "not a supported CLI".
- [ ] In both installers add `goose` to: `SUPPORTED_CLIS`, `FOR_LIST` comment, usage, `cli_root` (`$HOME/.agents`), the `.agents/skills` bucket, `cli_uses_flat_only`, and the TTY menu (next free number, names pattern). `cli_has_agents`, `cli_agent_ext`, `cli_agents_subdir` need no change.
- [ ] Verify for both installers: `$T/goose/agents/*.md` count equals the source agent count; `$T/.agents/skills/` is populated.
- [ ] Add `$T/goose/agents/mine.md`, reinstall, then `--uninstall --for goose`: `mine.md` survives, installed agents are gone.
- [ ] Install `--for goose,codex`, then `--uninstall --for goose`: shared skills must remain. If they are removed, check whether `--for codex,pi` behaves the same on `main`; fix in `uninstall()` by skipping a `skills_root` still recorded for a remaining CLI.
- [ ] Commit.

### Task 3: skill-sync, skill-interview, CLAUDE.md
**Files:** Modify `skills/global-scope/skill-sync/SKILL.md`, `skills/global-scope/skill-interview/SKILL.md`, `CLAUDE.md`.

- [ ] skill-sync: add goose to the description, target table (`<repo>/.goose/agents/`, skills `<repo>/.agents/skills/`), CLI lists, and the `case` (`goose) root="<repo>/.goose"`); install skills like the `pi` branch but fall through to agent rendering.
- [ ] skill-interview: add goose to the description, the CLI multi-select and the per-repo directory list.
- [ ] CLAUDE.md: add goose to the intro list, CLI table, renderer list, skill bucket list and flat-only note; add a paragraph with the three known limits from the spec.
- [ ] `grep -n goose` shows each file updated. Commit.

### Task 4: Verify against real goose
- [ ] Ask before writing to the real home directory.
- [ ] `bash install.sh --from . --for goose`, then `goose skills list`: each skill appears once.
- [ ] `GOOSE_MODE=auto goose run -t "Call load with no arguments and print each source with its path"`: our agents resolve from `~/.agents/agents/`, not `~/.claude/agents/`. This makes a model call.
- [ ] Delegate to `branch-review` on this repo and confirm it starts. Record results in the PR description.

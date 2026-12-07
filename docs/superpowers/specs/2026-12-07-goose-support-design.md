# Goose CLI support (short design)

**Intent:** add goose as a full install target (skills and subagents).

**Approaches:** (A) full support with a goose renderer; (B) skills only, which leaves goose
loading Claude agents with `model:` aliases; (C) recipe YAML, a second format that still
cannot nest. **Picked: A.**

## Design
- CLI id `goose` in `install.sh`, `ato/install.sh` (including menus) and `install.ps1` help.
- Skills: existing `~/.agents/skills/` bucket.
- Agents: new `agents/renderers/goose.sh`, mirrored to `ato/` via `bin/sync-ato.sh`.
  Flat `<name>.md` in `~/.agents/agents/` (goose's documented global location, same path on
  every OS; the config dir differs on Windows), frontmatter
  `name` + `description` only, references inlined (goose joins `cli_uses_flat_only`).
- Per repo: `skill-sync` writes agents to `.goose/agents/` and skills to `.agents/skills/`.
  `skill-interview` lists goose.
- Docs: CLAUDE.md CLI table and a goose note.
- Tests: extend `agents/renderers/tests/smoke.sh` for goose.

## Non-goals
Recipes, `.goosehints`, editing goose `config.yaml`.

## Known limits (documented, not worked around)
- Subagents cannot nest: `deep-review` must do its axes inline when run as a subagent.
- No per-agent tool restriction: read-only is by prompt only.
- Goose docs say subagents are disabled in manual and smart approval modes.

## Verify against the installed goose (1.62.0)
- A goose-rendered agent takes precedence over the same name in `~/.claude/agents/`.
- Skills present in both `~/.agents/skills/` and `~/.claude/skills/` appear once.

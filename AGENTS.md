# AGENTS.md — dotfiles

## Apply changes

This repo is the `dotfiles` input of `~/Projects/nix-config`. `home/home.nix` there decides what each file becomes, so read the file's entry first:

- `mkDotfileSource`: on macOS, a live link into this checkout. An edit applies at once.
- `"${dotfiles}/…"`: a copy of the pinned input. An edit applies after a ship and a switch.
- No entry: nothing links the file. A new script needs an entry before it is on `PATH`.

To ship or switch, follow "Dotfiles" and "Deploy" in `~/Projects/nix-config/AGENTS.md`.

## Check

`./check.sh` lints the shell scripts and runs `tests/`, and the pre-commit hook runs it. Its header has the hook install command for a new clone.

## Scripts

- `local/bin/` holds personal scripts.
- `repo-check` — sweep repos for uncommitted + unpushed changes (default list at top of script; override via args). The `repo-check` alias in `.config/zsh/.zshrc.personal` runs it from this checkout, so it needs no entry in `home.nix`.

## Agent skills

### Issue tracker

Issues live in this repo's GitHub Issues. See `docs/agents/issue-tracker.md`.

### Triage labels

Default triage label vocabulary. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context layout. See `docs/agents/domain.md`.

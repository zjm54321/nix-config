# 136kf NixOS-WSL

A minimal, terminal-only NixOS-WSL configuration. The flake exports exactly one
NixOS configuration: `136kf`.

## Included

- NixOS-WSL with systemd, Windows interop and PATH, `/mnt` automounting, and
  Windows GPU driver support
- User account `ming`
- Bash login shell, with Nushell and its Starship integration available
- Git, Helix (the default editor), Just, and OpenCode
- Windows GnuPG/OpenSSH agent relays through `npiperelay`

No desktop/WSLg stack, local Tailscale daemon, local GPG agent, or local SSH
agent is configured. OpenCode provider authentication is intentionally left to
the user environment/configuration. Git commits are signed by the Windows GPG
agent with signing subkey `143CA697734657CE`.

The relay expects the verified `albertony/npiperelay` executable at
`C:\Users\Zhang\AppData\Local\npiperelay\npiperelay.exe`. Public keys remain in
the WSL GnuPG keyring; private-key and smartcard operations stay on Windows.

## Use

```sh
just switch
just fmt
just check
just upgrade
just system-update
```

These recipes use `path:.`, which includes uncommitted and newly created files.

Packages follow `nixos-unstable` and Home Manager `master` through `flake.lock`.
The system and home state versions are compatibility baselines, last reviewed
for 27.05 on this WSL host. Do not bump them as part of routine input updates.

`just upgrade` aggregates the existing Just recipes in this order:
`clean -> update -> fmt -> check -> switch -> commit -> push`. A failed step
stops the remaining recipes, so Git commit and push only run after a successful
update, check, and deployment. If there are no changes, `commit` reports that
there is nothing to commit.

Run `direnv allow` once at the repository root. Thereafter, entering the
directory automatically loads the flake devShell through the root `.envrc` and
Home Manager direnv setup. Launch OpenCode from this activated directory; it
needs no direnv-specific plugin.

`just upgrade` requires a clean worktree. For an already modified worktree,
run `just fmt`, `just check`, and `just switch` first, then commit and push the
verified result.

### Repository-only system update

Run `just system-update` at this repository's root for the complete local
update flow: `clean -> update -> fmt -> check -> switch -> health -> commit ->
cleanup`. It operates only on this checkout (`path:.`) and does **not** push.
After deployment, `health` verifies `/run/current-system`, runs
`nixos-version`, and requires `systemctl is-system-running` to succeed.

The final cleanup keeps the current system generation and the two immediately
preceding ones by default. Use `just cleanup 5` to keep a different positive
number of recent system generations; cleanup always runs garbage collection.

## Layout

```text
host/136kf/       Host composition and Home Manager entry point
module/core/      Shared Nix and user configuration
module/wsl/       NixOS-WSL integration
home/core/program/ Terminal program configuration
home/core/agent-relay.nix Windows GPG/OpenSSH agent relays
home/core/ai/agent/opencode/ Main OpenCode QOL settings and patches
home/core/ai/agent/opencode1/ Isolated OpenCode profile from nixpkgs
```

The main `opencode` command uses the pinned QOL package's plugin, skill and MCP
defaults with local overrides. Both profiles use the gateway models and image
settings in `home/core/ai/agent/opencode/opencode.json` and QOL's model
assignments for shared roles. `opencode1` loads the same model filter as a
server plugin, with its own permissions, plugins and XDG directories under
`oc1`. Its terminal settings and plugins live in `opencode1/cli.json`.

`flake.lock` is updated separately when input revisions change.

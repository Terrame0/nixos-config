# Repository structure

## Layout

Modules live in one tree, grouped by **domain** (what a feature *is*), not by privilege level. Whether a module is system- or user-level is a **tag** (`[m:sys]` / `[m:usr]`), not which root it sits in.

```
nixos-config/
├── flake.nix          — entry point; wires inputs, delegates host/module assembly to meta/system-assembly/
├── src/               — feature modules, grouped by domain
│   ├── nixos/         — OS foundation: nix, nixpkgs, nixos-cli, nix-output-monitor, home-manager, locale, manual, state-version, users (sys); manual, state-version (user)
│   ├── hardware/      — bootloader, graphics, kernel, sysctl, zram, zfs, tmp, oomd, ananicy, bluetooth, sound (sys); hardware-config per host: desktop, laptop, lenovo
│   ├── security/      — sops, keyring, sudo-config (sys)
│   ├── network/       — sing-box (VPN, see sing-box.md), throne, ssh-daemon, networking (sys); searx[x] (present, switched off)
│   ├── applications/  — docker, libvirt, nix-ld, piper, steam, thunar (sys); foot, lutris, mpv, opencode, prismlauncher, qbittorrent, vscode, yt-dlp, zen-browser (user)
│   ├── desktop-environment/ — hyprland (+uwsm), dbus, fonts (sys); waybar, wofi, rofi, gtk-theme, cliphist, hyprpaper, hyprpolkitagent, recoll, cursor, font-fix, xdg-dirs, mime-apps (user)
│   ├── shell/         — zsh, starship, git, ssh, direnv, nushell, nix-your-shell (user)
│   └── dotfile-symlinking/ — the dotfile pipeline, as a user module (see dotfile-symlinking.md)
└── meta/    — foundation for modules, but not itself a module
    ├── system-assembly/ — host table and tag-based module discovery, wired by flake.nix
    └── design-system/   — typed tokens and consumer-native partials (see design-system.md)
```

## What `meta/` is — and the two kinds inside it

`meta/` holds everything that is **foundation for modules but not itself a module** — it declares no NixOS/HM option, so module discovery skips it. It spans two different kinds:

| Kind | Example | Nature |
|---|---|---|
| Machinery that **runs** | [system-assembly/](../meta/system-assembly/) | host table plus tag-based module discovery, invoked by `flake.nix` |
| Data that is **read** | [`design-system/`](../meta/design-system/) | cross-domain typed tokens and generated consumer renderings |

The design system is **cross-domain** — `applications/` and `desktop-environment/` ingest the same tokens — so it belongs to no single `src/` domain; it sits above them in `meta/`. See [design-system.md](design-system.md).

Dotfiles live inline next to the module they belong to, tagged `[dot:PATH]` — a feature's module and its dotfiles share one folder. The pipeline that emits them is itself a user module at `src/dotfile-symlinking[m:usr]/`. See [dotfile-symlinking.md](dotfile-symlinking.md).

## The `[m:…]` level tag

A module's level is declared by an `[m:sys]` or `[m:usr]` tag in its path. The tag is placed at the **coarsest** point that is unambiguous, and inherited by everything below it:

- **Mono-level domain** — the whole domain is one level, so the tag sits on the domain directory itself: `hardware[m:sys]/`, `shell[m:usr]/`, `security[m:sys]/`, `network[m:sys]/`.
- **Mixed-level domain** — the domain has both system and user sides, so its directory is left **untagged** and the level is set on two sub-folders: `desktop-environment/system[m:sys]/` + `desktop-environment/user[m:usr]/`. Same for `applications/` and `nixos/`.

This asymmetry (tag-on-domain vs tag-on-subfolder) is deliberate: mono-domains never need subfolders, mixed ones do. Both patterns resolve to the same thing — every `.nix` inherits exactly one `[m:…]` value from its nearest such tag.

### Deepest tag wins

`[m:…]` is a mutually-exclusive noun tag — a file is exactly one level. When tags nest (an `[m:sys]` file inside an `[m:usr]` domain, e.g. co-locating a compositor-enable module with its user dotfiles), the **deepest** tag in the path wins, not the union. `filter-modules` in [glob-modules.nix](../meta/system-assembly/glob-modules.nix) queries this with the `deepest-tag` operand; the outer presence-check (`tag {m = [];}` — "is this a module at all") stays plain `tag`. See [gotchas.md](gotchas.md).

## Module discovery

`flake.nix` delegates to [`meta/system-assembly/glob-modules.nix`](../meta/system-assembly/glob-modules.nix), which scans the resolved VFS tree `flake-file-tree.src` and keeps a `.nix` file as a module when it:

1. carries an `[m:…]` tag somewhere in its path (presence check), **and**
2. is not `[m:-]` (private source-only helper) or `[x]` (a module kept in the tree but switched off), and is not `[dot]` (a dotfile, not a module), **and**
3. passes the host gate: the **deepest** `[h:name]` tag matches the current host, or there is no `[h]` tag at all.

`filter-modules "sys"` / `filter-modules "usr"` then split the survivors by their deepest `[m]` value into the NixOS module list and the Home Manager `imports`. Home Manager runs as a NixOS module, not standalone — apply all changes with `nixos switch` (nixos-cli, see [nixos-cli.nix](../src/nixos/system%5Bm:sys%5D/nixos-cli.nix)).

## Multi-host setup

Three hosts are declared in [`meta/system-assembly/hosts.nix`](../meta/system-assembly/hosts.nix): `legion-y520`, `desktop`, and `tuf-f17`. They build from the same tree; host-specific files are gated with `[h:name]` in their path, and discovery selects only the matching host's files.

## Special args available in every module

| Arg | Value |
|---|---|
| `host` | host record from `meta/system-assembly/hosts.nix`: `{ name, username, system, system-state-version, cores }` |
| `flake-file-tree` | the repo's one resolved and loaded VFS tree: `{src, meta.design-system, partials, …}` |
| `design-tokens` | the design system's native token values, e.g. `palette.blue`, `font.family.mono` |
| `sundry` | library functions from the `sundry-flake` input |
| `inputs` | the flake's inputs |
| `root` | the repo as a Nix path (`./.`), the anchor for `sundry.vfs.tree.get-relative-to` |
| `pkgs-unstable` | nixpkgs-unstable for the host's system |

`pkgs` and `lib` are **not** special args: [`glob-modules.nix`](../meta/system-assembly/glob-modules.nix) strips them from `meta-args` before handing them to the module system, which provides its own `pkgs`/`lib`.

`root` exists because [`sundry.vfs.tree.get-relative-to`](https://github.com/Terrame0/sundry) needs the root the tree was built from to turn a module-relative path literal into VFS segments. It also feeds the repo's single `sundry.vfs.tree.from-src`. `each-host.nix` builds the tree once — `from-src`, then `load-nix`, then `resolve-tags` produce a local `flake-file-tree`; the design system is evaluated from `flake-file-tree.meta.design-system`; and `design-system.partials-file-tree` is merged in to form the `flake-file-tree` that modules receive.

`load-nix` attaches a lazy `expr = import <origin>` to every `.nix` leaf, so a module reads a Nix expression by forcing `.expr` with its args. A module reaches its own subtree with `sundry.vfs.tree.get-relative-to root <path> flake-file-tree`, passing the shared `root` and a **path literal relative to the module file** (e.g. `sundry.vfs.tree.get-relative-to root ./config flake-file-tree` from `src/shell[m:usr]/nushell/program.nix`), then `file.expr args` per leaf. The tree is already tag-resolved, so `./config` matches the cleaned node whose on-disk name is `config[m:-]`; the lookup strips the configured `[…]` delimiters from the literal's segments before matching. Modules never build their own trees or paths; they navigate the shared `flake-file-tree`. Assembly code does the same (e.g. `sundry.vfs.tree.get-relative-to root ../../src flake-file-tree` in [glob-modules.nix](../meta/system-assembly/glob-modules.nix)).

The username appears only as `host.username` — there is no top-level `username` arg.

## Inputs

| Input | Pinned to |
|---|---|
| `nixpkgs` | `nixos-26.05` |
| `nixpkgs-unstable` | `nixos-unstable` |
| `home-manager` | `release-26.05` (nixpkgs follows `nixpkgs`) |
| `sundry-flake` | private repo `Terrame0/sundry` |
| `determinate-nix` | `flakehub.com/f/DeterminateSystems/determinate/*` (imported by [nix.nix](../src/nixos/system%5Bm:sys%5D/nix.nix)) |
| `nixos-cli` | latest (nixpkgs follows `nixpkgs`); the package is overridden to use the system `nix` |
| `sops-nix` | latest (nixpkgs follows `nixpkgs`) |
| `clanker-skill-index` | repo `Terrame0/clanker-skill-index` (nixpkgs follows `nixpkgs`); provides opencode skills and their packages |
| `nix4vscode` | latest (nixpkgs follows `nixpkgs`) |
| `hyprland` | latest; **keeps its own nixpkgs pin** (see [gotchas.md](gotchas.md)) |
| `zen-browser` | latest (nixpkgs follows `nixpkgs-unstable`, home-manager follows `home-manager`) |
| `nuenv` | latest (nixpkgs follows `nixpkgs`) |
| `microsoft-fonts` | latest (nixpkgs follows `nixpkgs-unstable`) |
| `nix-cachyos-kernel` | `release` branch (no nixpkgs override — per its README) |
| `vscode-nix-injection` | pinned commit `f367ed0` (`flake = false`); source tree for the VS Code nix-injection extension decorator |

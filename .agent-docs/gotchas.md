# Gotchas

Counter-intuitive traps that already bit someone and would bite again. Each entry: the rule, one line of why, and how to avoid it. Not a FAQ — if something is just "how the system works", it belongs in the topic doc that owns it.

## Home Manager activation mounts a dead `~/.gvfs` at boot

The `dconfSettings` activation step runs `dconf` under `dbus-run-session`, where `XDG_RUNTIME_DIR` is unset (the service starts before login). GIO then D-Bus-activates `gvfsd` on that private bus, gvfsd-fuse falls back to its legacy mount point `~/.gvfs`, the private bus dies when `dconf` exits, and gvfsd-fuse segfaults on the first FUSE request (`vfs_init` ← `g_mount_tracker_set_property`). The mount outlives the crash as a dead connection: every program that walks `$HOME` gets `Connection refused`, and file managers refuse to open the home directory at all.

**Why:** the mount is a kernel-side FUSE supervisor that nothing owns anymore; the crash is only the trigger. Reproduced in nix-community/home-manager#10203 (comment there shows the identical SEGV).

**Avoid:** keep `GIO_USE_VFS = "local"` on the activation unit — it belongs to the system-level HM service, so it lives in [home-manager.nix](../src/nixos/system%5Bm:sys%5D/home-manager.nix), applied to `home-manager-${host.username}.service`. An already-stuck mount is cleared with `fusermount3 -u ~/.gvfs`, then `rmdir ~/.gvfs`; no reboot required.

## `nix eval --raw` returns a store path but does not realise it

`nix eval --raw .#...serviceConfig.ExecStartPre` prints a `/nix/store/...` path, but the derivation is **not built** — the path often does not exist on disk, so a follow-up `head`/`grep`/`cat` fails with "No such file or directory".

**Why:** `eval` computes the string; only `nix build` / `nix-store --realise` actually builds the output.

**Avoid:** to inspect a built artifact, get the `.drv` from the string's context and realise it:

```bash
DRV=$(nix eval --raw --impure --expr '
  let f = builtins.getFlake (toString ./.);
  in builtins.head (builtins.attrNames (builtins.getContext
       (toString f.nixosConfigurations.desktop.config.systemd.services.sing-box.serviceConfig.ExecStartPre)))')
nix-store -r "$DRV"   # now the out path exists
```

Do not chain `nix build --no-link` then read the path — with `--no-link` the GC can remove it before the next command runs.

## `builtins.getFlake` on a plain path fails on this repo

`builtins.getFlake "/abs/path/to/nixos-config"` fails with `the contents of the file '/nix/store/…/.git/index' cannot be represented as a Nix string`. The `git+file://` form succeeds, as do ordinary `nix build .#…` and the default `nixos option` cache.

**Why:** a plain path makes `getFlake` copy the working tree including `.git`, and evaluating the config then touches the git index. A `git+file://` ref and flake commands evaluate the git-tracked tree, which omits `.git`.

**Avoid:** call `getFlake` with a `git+file://` ref, not a plain path. `nixos option --no-cache` fails for this reason — it rebuilds the option list with a plain-path `getFlake` — so keep nixos-cli's default option cache.

## A flake only sees git-tracked files

`builtins.readFile ./foo.sh` and path interpolation `${./foo.jq}` fail at build time if the referenced file is new and untracked — the flake copies the git tree into the store, and untracked files are absent.

**Why:** flakes evaluate against the git tree, not the working directory.

**Avoid:** `git add` a newly created file before `nixos switch`/`nix build`, even without committing. The error message spells it out: *"To make it visible to Nix, run: git add …"*.

## A directory with `default.nix` wins over a same-named `.nix` file

`import ./sing-box-config` resolves to `sing-box-config/default.nix` when both `sing-box-config.nix` (a file) and `sing-box-config/` (a directory) sit side by side. The file becomes dead weight that still imports fine on its own but is never used.

**Why:** Nix prefers a directory's `default.nix` over a sibling file of the same stem.

**Avoid:** after splitting a monolithic `.nix` into a directory, delete the old file in the same change.

## `sing-box check` rejects a `urltest`/`selector` with an empty `outbounds`

A bare config whose `urltest` has `outbounds = []` fails `sing-box check` with `FATAL: initialize outbound[…]: missing tags` — **before** it validates the rest of the schema.

**Why:** an empty selector/urltest is itself a schema error, and `check` stops at the first one.

**Avoid:** two consequences. (1) You cannot validate a bare skeleton for *other* schema bugs while a selector is empty — the empty-selector error masks them. The sing-box skeleton solves this with a `dummy` placeholder node the updater strips at merge time (see [sing-box.md](sing-box.md)). (2) When a `check` failure looks puzzling, remember it reports only the **first** error — fix it and re-run; there may be more behind it.

## `lib.splitString sep ""` returns `[""]`, not `[]`

Splitting an empty string yields a one-element list holding the empty string, not an empty list. In path work this is a bug: a path segment list `[""]` is "one empty segment" (→ stray `/`, `a//b`), not "no segments".

**Why:** `splitString` is "delimiter count + 1 elements"; zero delimiters → one element, which for `""` is `""` itself.

**Avoid:** in the dotfile pipeline, segment splits go through [`sundry.str.to-segments`](https://github.com/Terrame0/sundry/blob/main/src/str/to-segments.nix) (`"" → []`), not raw `lib.splitString`. `vfs.path.from-str` uses it too. Reach for `to-segments` whenever a string becomes path segments; keep `lib.splitString` only for genuine string ops (`str.after`/`before`) where an empty element is meaningful.

## A VFS node's `path` and `tag-list` desync if you rewrite `path` mid-pipeline

`sass-load-flags` computes `lib.take tag-pos path`, where `tag-pos = get-tag-pos …` is an index into the node's **`tag-list`**. This only lands on the right prefix while `tag-list` and `path` share coordinates. Rewriting `path` (e.g. the `[dot]` home-relative rebase) **without** rewriting `tag-list` breaks that: `tag-pos` stays large, the rebased `path` is short, and `take` overshoots — putting **file** paths into `--load-path` instead of include **dirs**, so Sass can't resolve `@use`.

**Why:** `take tag-pos path` silently assumes `tag-pos` indexes the *current* `path`. The old positional model kept them equal-length; home-relative rebasing drops the left prefix from `path` only.

**Avoid:** keep the node's `path` in source-file-tree coordinates through every stage that reads `tag-pos`/`tag-list`. The home-relative rewrite happens **last**, inline in `home-files` (`target-path` in `result.nix`), applied only to the emitted `home.file` key — never to the node in the tree. See [dotfile-symlinking.md](dotfile-symlinking.md).

The deeper lesson: **rewriting a directory node's `path` mid-pipeline is suspect on principle** — any later stage that correlates `path` with `tag-list` (via `tag-pos`) will misread it, because the rewrite moves one and not the other. The safe pattern is to derive the final path from `path` + `tag-list` **at the point of use** (as `target-path` does), leaving the tree in one coordinate system end to end. Treat "reform a directory's path early" as a smell, not a tool.

## `select-by-tag` drops non-matches; `reform-within-tag` keeps them

Swapping one for the other is not refactor-neutral. `reform-within-tag pred f` transforms only the matched branches and **passes everything else through untouched**. `select-by-tag pred` **discards** every branch that doesn't match.

**Why:** they answer different questions — "transform these, keep the rest" vs "keep only these".

**Avoid:** `imports` filters the module tree by `[dot]` so dotfiles are told apart from real modules — but the filter matches at the **subtree root** (`[dot:…]` dir) and keeps that whole subtree, including untagged children. That's what lets `[i:sass]` dirs survive: they carry no `[dot]`/home tag of their own but sit *inside* a `[dot]` subtree, so they're kept and Sass `@use "includes/…"` still resolves. Reaching for a per-node `[dot]` filter (instead of subtree selection) would drop those include dirs and break the Sass `--load-path`.

## `[m]` value queries need `deepest-tag`, not `tag`

`tag {m = "sys"}` matches if `sys` appears **anywhere** in the path's tag chain (union). But `[m]` is mutually exclusive — a co-located file like `desktop-environment/system[m:sys]/…` sitting under an (untagged) domain, or a lone `[m:sys]` file nested inside an `[m:usr]` domain, has **one** true level. Union would match *both* `filter-modules "sys"` and `filter-modules "usr"`, importing the same file into the NixOS list **and** the HM `imports` — a double-import that throws (e.g. `programs.hyprland` has no HM option).

**Why:** the deepest `[m]` in the path is the real level; shallower ones are overridden, not additive.

**Avoid:** query the *value* with `deepest-tag {m = …}` (nearest-in-chain wins), which [`glob-modules.nix`](../meta/system-assembly/glob-modules.nix)'s `filter-modules` does. Keep the plain `tag {m = [];}` only for the **presence** check ("is this a module at all") — presence is the same under both operands; only value discrimination differs. `[h]` is queried the same way: its host gate uses `deepest-tag` too, so an inner host tag overrides an outer one. See [structure.md](structure.md).

## Hyprland must keep its own nixpkgs pin

Setting `hyprland.inputs.nixpkgs.follows = "nixpkgs-unstable"` breaks the build. The Hyprland flake's `hyprland-packages` overlay provides `hyprutils` from its own flake input (at the time of writing, 0.14.1), while `hyprtoolkit` is **not** overlaid and comes from the followed nixpkgs. A newer nixpkgs ships `hyprtoolkit 0.6.0`, whose `CMakeLists.txt` requires `hyprutils >= 0.14.2`, so configuration dies with:

```
Requested 'hyprutils >= 0.14.2' but version of hyprutils is 0.14.1
```

**Why:** the Hyprland overlay and the nixpkgs package set must move together; following the shared nixpkgs decouples them.

**Avoid:** leave `hyprland` without an `inputs.nixpkgs.follows` so it uses the nixpkgs snapshot from its own `flake.lock` (rev `2c423e03` pairs `hyprtoolkit 0.5.4` with `hyprutils 0.14.1`). If you do override it, pin a nixpkgs whose `hyprtoolkit` accepts the flake's `hyprutils` — do not point it at a moving branch.

## sing-box 1.13.x has no `cache_file.store_selected`

Setting `experimental.cache_file.store_selected = true` makes `sing-box check` fail with `unknown field "store_selected"`. The field exists in newer sing-box schemas but not 1.13.x.

**Why:** it's a schema-version mismatch, not a runtime condition.

**Avoid:** don't add it to persist the manual selector choice — it doesn't exist here. Worse, if the updater's fallback swallows the `check` output, this bug is invisible: the service silently runs the last stored config forever while the new one is rejected on every restart. The updater now prints the `check` output on failure and validates the skeleton up front precisely so this class of bug fails loud (see [sing-box.md](sing-box.md)).

## Keep a tagged path a path — never hand it to a string builtin

A path whose final segment carries a tag — for example `config[dot:.config\Code\User]` — must stay a Nix path. Do not interpolate it, and do not pass it to `lib.hasSuffix` / `hasPrefix` / `hasInfix`, `lib.concatStrings*`, `builtins.toJSON`, `builtins.stringLength`, or `lib.substring`.

**Why:** Nix coerces a path to a string by copying it into the store **under its basename**. When that basename carries a tag — `config[dot:…]`, `settings[m:-]` — the copy aborts:

```
error: path '…-config[dot:.config\Code\User]' is not a valid store path:
       name 'config[dot:.config\Code\User]' contains illegal character '['
```

`builtins.toString path` is the one path→string conversion that does not copy; interpolation `"${path}"` does.

**Avoid:** extend a path with `+`, which keeps it a path:

```nix
lib.pipe (dirOf file.origin + "/settings[m:-]") [ … ]   # safe — still a path
lib.pipe "${dirOf file.origin}/settings[m:-]" [ … ]     # copies, aborts
```

`sundry.vfs.file.from-src` stores each file's raw `fs-path` as `origin`, so `dirOf file.origin` is a **path** whose basename can carry a `[…]` tag. Extending it with `+` keeps it a path; interpolating it copies and aborts.

A `[` written directly in a path literal is a separate grammar error: write `./${"config[m:-]"}`, never `./config[m:-]`.

**sundry note.** A file `origin` may be a path, a string, or a derivation; `is-file` accepts all three, and `file.from-src` keeps the raw `fs-path` you pass. `sundry.path.to-store-sanitize` copies a path through `builtins.path` under a sanitized name and returns a context-carrying store-path string; a derivation becomes its output path via `toString`, which does not force the build; any other value — including a store-path string — throws. The flake source is copied to the store as one hash-named object, so a tagged segment inside it is never itself a store-object name; only a path whose basename carries a tag triggers the abort above, which is why the name is sanitized here.

## A fabricated store context fails under lazy trees: `isValidPath` asks the database

`builtins.appendContext` on a store-path string is unsafe whenever the path may be lazily mounted. Only a real copy (`builtins.path`) can be trusted, so `sundry.path.to-store-sanitize` rejects store-path strings instead of claiming a context for them.

**Why** — the failure, step by step:

1. `mountInput` mounts a flake input under `StorePath::random(name)`, a path that exists in neither the database nor `/nix/store`, and registers it only in the evaluator's `storeFS` ([paths.cc:84](https://github.com/NixOS/nix/blob/master/src/libexpr/paths.cc)).
2. Reading through that path works — `readFile`, `import`, `pathExists` all go through `storeFS`.
3. `toString origin` yields a store-path string **without** context, so a derivation would not reference it.
4. `appendContext` calls `ensurePath` on the key ([context.cc:295](https://github.com/NixOS/nix/blob/master/src/libexpr/primops/context.cc)), `ensurePath` calls `isValidPath` — a SQL query against the store database ([local-store.cc:900](https://github.com/NixOS/nix/blob/master/src/libstore/local-store.cc)) — and the mount was never registered there.
5. The path is therefore substituted, there is no substituter for it, and eval dies inside `derivationStrict`:

```
error: path '/nix/store/<random>-source' is required, but there is no substituter that can build it
```

The path never becomes valid: `realiseContext` → `devirtualize` copies the tree with `fetchToStore(Copy, path.name())` to a **different** content-addressed path and rewrites the hash part in the string. `appendContext` is the only one of the three places that skips this and inspects the database directly; `realiseContext` and `builtins.storePath` both test `storeFS->getMount(...)` first and treat a mount as valid. That asymmetry looks like an upstream bug.

Two calibration points. Not every flake input is virtual — only one mounted through the lazy branch in *that* eval gets a random path, so `(builtins.getFlake …).outPath` can be a real store path while paths captured *inside* the eval are random. And upstream master has switched to always mounting at a real content-addressed path (computed with `FetchMode::DryRun`), so there `devirtualize` copies to the same path; this repo runs Determinate 3.24.1, where `lazy-trees = true` and the path is random.

**Avoid:** never fabricate context for a store-path string — copy instead, which is what `sundry.path.to-store-sanitize` does. To diagnose, compare the two views:

```bash
nix eval --raw --expr '(builtins.getFlake "git+file://…").outPath'   # path under evaluation
nix path-info /nix/store/<that>-source    # VALID, or "is not valid" when lazily mounted
```

A path that `pathExists` accepts but `nix path-info` calls invalid is a lazy mount. `nix build` and `nixos apply` behave the same here: [nixos-cli.nix](../src/nixos/system%5Bm:sys%5D/nixos-cli.nix) overrides nixos-cli's `nix` with `config.nix.package`, so both evaluate with the same lazy-trees setting. Before that override nixos-cli shipped upstream `nix` without lazy trees, and the same expression could fail in one and pass in the other.

## `resolve-tags` is not idempotent — run it exactly once per subtree

`sundry.vfs.tree.resolve-tags` derives each node's `tag-list` from the `[…]` syntax in its `path`, then strips the brackets from `path` (the separators come from sundry's `config.vfs.tags.lsep`/`rsep`, set to `[`/`]` in [`meta/system-assembly/each-host.nix`](../meta/system-assembly/each-host.nix)). Running it a second time over an already-resolved tree throws: every node already carries a `tag-list`, and `resolve-tags` refuses to overwrite it.

**Why:** it is a one-way resolution pass, not a normalisation pass — the tags live in the very path syntax that resolution deletes, so a second run has nothing meaningful to read.

**Avoid:** resolve each raw tree exactly once, then merge the resolved trees with `sundry.vfs.tree.merge`. Assembly does two independent passes in [`meta/system-assembly/each-host.nix`](../meta/system-assembly/each-host.nix) — the repo tree (`from-src` → `load-nix` → `resolve-tags`) and the partials wrapper — then merges the results into the `flake-file-tree` passed to modules. Never call `resolve-tags` on `flake-file-tree` or on any other merged/already-resolved tree. See [design-system.md](design-system.md).

## Global `load-nix` attaches a lazy `expr` to every `.nix` leaf

`each-host.nix` pipes the whole repo tree through `sundry.vfs.tree.load-nix`, which sets `expr = import <origin>` on every `.nix` leaf. That `import` is a thunk — it does not run until `expr` is forced. Forcing `expr` on a **non-`.nix`** leaf fails: it has no valid import (the attribute is absent, or points at `import <non-nix>`).

**Why:** `load-nix` is applied uniformly to the resolved tree, so the attribute lands on `.nix` leaves whether or not anyone reads them; only Nix's laziness keeps hundreds of unattached module imports unevaluated.

**Avoid:** force `.expr` only on `.nix` leaves; read `.md`, `.yaml`, and tag-only leaves through `origin` or `text`, not `.expr`. The laziness is also the benefit — attaching `expr` to every module is free, and only forcing a leaf pays for its `import`.

## An MTU of 1500 on a 1492-byte path is a silent black hole

An interface announces 1500, but a PPPoE WAN carries only 1492. Full-size packets vanish, and the ICMP "fragmentation needed" that would repair it never comes back, so PMTUD never kicks in.

**Why:** TCP completes the handshake on small packets, then stalls on the first full-size segment — typically the certificate in a TLS handshake or the first data burst. From the outside it looks exactly like a dead server, while the connect itself succeeds.

**Avoid:** measure before trusting an MTU. `ping -M do -s 1472 <host>` fails and `-s 1464` passes when the path is really 1492. Then set the default in [networking.nix](../src/network%5Bm:sys%5D/networking.nix) through the `[connection-ethernet]` section (`"ethernet.mtu" = 1492`, quoted — an unquoted `ethernet.mtu` becomes a nested attrset that the INI generator rejects), matched by `type:ethernet` rather than an interface name that changes per machine. Keep the sing-box TUN lower (1400) for encapsulation headroom; see [sing-box.md](sing-box.md).

## `vfs.tree.get-relative-to` takes the untagged segment name

`sundry.vfs.tree.get-relative-to root ./config flake-file-tree` resolves a path literal to the node whose **cleaned** path matches. The literal is resolved relative to the importing file, so its ancestors carry the on-disk tags — from `src/shell[m:usr]/nushell/program.nix`, `./config` names `.../src/shell[m:usr]/nushell/config`.

**Why:** the tree has already been through `resolve-tags`, so its keys are the tag-stripped segments. `get-relative-to` strips the configured delimiters (`config.vfs.tags.lsep`/`rsep`, `[`/`]` here) from each of the literal's segments before the lookup — that is why `./config` finds the node filed as `config`, whose on-disk name is `config[m:-]`.

**Avoid:** keep calling it on the **untagged** name — `./config`, not `./config[m:-]`, which is not even a legal Nix path literal — and use it rather than spelling the full `flake-file-tree.src...` chain, which would have to encode the on-disk tag (`flake-file-tree.src.shell.nushell."config[m:-]"`) and breaks when the tag changes. The lookup needs `sundry` and `root` in scope, so add them to the module's arguments when they are not already there.

## Cloudflare hands out a throttled edge for this subnet, stalling `*.cachix.org`

`*.cachix.org` lives behind Cloudflare, and Cloudflare answers with different anycast addresses depending on EDNS Client Subnet. For the Rostelecom subnet here (`77.82.103.0/24`) it returns `8.6.112.5` and `8.47.69.5`; for European subnets it returns `104.26.12.82` / `172.67.74.194`. All of them are genuinely Cloudflare — `8.x` is Cloudflare's leased Level 3 space, so it is absent from the 14 ranges at <https://www.cloudflare.com/ips-v4>.

One of those edges, `8.6.112.5`, is throttled on this line: the TCP and TLS handshakes succeed and about 1380 bytes arrive, then transfer stops at roughly 90 B/s. It is deterministic (same byte count every attempt) and independent of SNI, so it is path-level shaping of that IP, not a server fault — `8.47.69.5` from the same range moves 300 KB/s.

**Why it stalls rebuilds:** nix opens a HTTP/2 connection, gets the first headers, then waits. With `download-attempts = 5` and `stalled-download-timeout = 300` that is 25 minutes per narinfo, which reads as "the update hangs forever". `curl` shows the same thing as `Less than 1 bytes/sec transferred the last 300 seconds`.

**Avoid:** do not treat it as DNS poisoning — every answer is a real Cloudflare address, and hardcoding one is fragile. Point the resolver at one that does not forward the local subnet, so Cloudflare returns a different (unthrottled) edge. Quad9 answers `104.26.12.82` here, which is why [networking.nix](../src/network%5Bm:sys%5D/networking.nix) lists `9.9.9.9` first. To diagnose, compare `dig +short @9.9.9.9 host A` with `@1.1.1.1`, then measure throughput against each returned IP with `curl --resolve host:443:<ip>`. Do not "fix" it by dropping the cachix substituters: that turns ~700 cached derivations into source builds.

## A dead substituter is only a warning, and its response body is never shown

When a binary cache is gone, nix logs `warning: unable to download …` and silently falls back to building from source. The HTTP response body — which is where caches usually announce a migration — never reaches the log. A rotated cache therefore looks like a normal, slow build.

**Why:** substituters are advisory. Losing one is a valid state, so it cannot be fatal, and nix discards the body once the status is not 200.

**Avoid:** probe a cache by hand before believing it is merely slow — `curl -sS <cache>/nix-cache-info`. The `cachyos` cache answered `400` with `Binary cache migrated: <issue link>` while every build quietly compiled the kernel. Migration usually rotates the public key too, so re-enabling the old URL is not enough: take the new key from the notice and verify it against a real narinfo instead of trusting the text. The nix fingerprint is `1;<store-path>;<narHash as sha256:<base32>>;<narSize>;<refs,>` and the signature is Ed25519 over it, so any narinfo's `Sig` can be checked with the published key. Currently `cache.lantian.pub/lantian` is the live one.

## `pwmN_enable` on `asus_custom_fan_curve` is an EC power write, not a fan knob

On the TUF FX507 chassis, `echo 1 > .../pwmN_enable` does not just hand the eight `pwmN_auto_point*` values to a PWM register. The kernel packs temperatures and percentages into one WMI `DEVS` call ([`fan_curve_write`](https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git/tree/drivers/platform/x86/asus-wmi.c)), the EC switches to manual fan mode (`FANM=4`), and on these boards the CPU can end up pinned at 400 MHz until the curve is disabled. Upstream reproduced it on an FX507ZR: enabling the CPU curve locked every core to 400 MHz, disabling it restored normal operation, and enabling only the GPU curve did not trigger it ([#478](https://gitlab.com/asus-linux/asusctl/-/issues/478)). The same write path caps the dGPU at ~28–40 W on an FX507ZM with kernel 7.1 ([#204](https://github.com/OpenGamingCollective/asusctl/issues/204), still open). On the exact FX507ZC4, merely starting `asusd` throttled the system while the platform profile was Performance ([#60](https://github.com/OpenGamingCollective/asusctl/issues/60)).

The host config had this baked in: the removed `apply-fan-curves.nix` from commit `7eaf40e` ran `asusctl fan-curve --enable-fan-curves true` for balanced, performance and quiet on every boot. asusctl 6.3.7, which the pinned nixpkgs snapshot carried, wrote each profile's curve to the EC without checking the active profile, so the last one (quiet) stayed active even when the platform profile said Performance.

`pwmN_enable=3` fails differently on the same path: it asks the EC to re-read factory defaults, can block for ~30 s, freezes input and times out `asusd`'s 10 s start ([#171](https://github.com/OpenGamingCollective/asusctl/pull/171)). asusctl's `fan-curve --default` maps to that write.

**Why:** the EC owns fan mode and power limits together, and ASUS documents neither. asusctl only notes that PPT can be written while the EC is in manual fan mode, which is why fan curves and power limits move as one. Whether the 400 MHz comes from a reset PPT table, an EPP override or another EC branch is not public. What is reproducible is that the trigger is the enable write, not the point values. Writing `pwmN_auto_point*` by itself is harmless: it edits only the driver's cache and clears `enabled`, and the cached numbers are a per-profile snapshot read at probe, not a live curve.

**Avoid:** on `tuf-f17` do not set `services.asusd.enable`, and do not enable curves from `rog-control-center`. To test a curve, write the points, set one fan to `1`, check `scaling_cur_freq` under load, and set it back to `2` in the same script. Never write `3` and never call `asusctl fan-curve --default`. Find the node by `name` (`asus_custom_fan_curve`), not by `hwmonN`: the indices move between boots, and `pwm1_enable` on the `asus` node is only the old full-speed/auto switch.

## `nixos apply` leaves changed services running with the old config

With the default `systemd.services.<name>.stopIfChanged = true`, a rebuild is supposed to stop the changed service in the old generation and then start it in the new one. The Go activate implementation in nixos-cli 0.16.1 only adds a changed service to its start list and never to its stop list, so the start is a no-op on an already active unit and the old process keeps running with the old configuration.

**Why:** `ClassifyModifiedUnit` in `cmd/activate/unit.go` inserts the unit into `Start` for the stop-then-start branch without the matching `Stop` insert, unlike switch-to-configuration-ng which records both. `systemctl start` on an active unit does not restart it, so the unit file change never takes effect until someone restarts the service by hand.

**Avoid:** for a service that must pick up new configuration on `nixos apply`, set `stopIfChanged = false;` in its definition. This adds `X-StopIfChanged=false` to the unit and sends it through the restart path instead. [sing-box](sing-box.md) does this.

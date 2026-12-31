# Design system

The active design system lives in [`meta/design-system/`](../meta/design-system/). It provides typed design tokens and renders every token for each supported consumer. It exports the generated partials as a resolved VFS subtree tagged `[dot:.design-system]`, which the assembly merges into the repo's shared `flake-file-tree`.

## Data flow

[`default.nix`](../meta/design-system/default.nix) loads three classes of parts:

| Class | Purpose |
| --- | --- |
| `types/` | Validate source values and render them for every consumer. |
| `tokens/` | Define named colors, dimensions, fonts, and other design values. |
| `partials/` | Flatten the token tree and generate consumer-native files. |

[`default.nix`](../meta/design-system/default.nix) reads its own subtree from the already-loaded `flake-file-tree` (`flake-file-tree.meta.design-system`) and forces each part's lazy `.expr` — e.g. `ds-file-tree."mk-type.nix".expr args`. `load-parts` collapses a subtree and evaluates each leaf as `file.expr args`; it does not build a tree with `from-src`.

A token has a type name and two representations produced from one source value by [`mk-type.nix`](../meta/design-system/mk-type.nix):

| Field | Produced by | Consumer |
| --- | --- | --- |
| `native` | `native-repr` | Nix code, via `native-tokens` |
| `to` | `consumer-repr` | partial generators |

The source value is validated by `value-check` and is **not** stored on the token — a type that never renders a consumer does not exist. For a non-composite type `native-repr` defaults to `lib.id`; a composite overrides it to project its parts. `consumer-repr` must return an attrset of strings covering every registered consumer; a missing key, an unexpected key, or a non-string value throws.

The registered consumers are `css`, `lua`, `qml`, `rasi`, and `scss`, declared once as `consumers` in [`default.nix`](../meta/design-system/default.nix) and passed to both `mk-type` and `mk-partial`. A partial whose `consumer` is not in that list throws before it can look up a nonexistent rendering.

## Export: `partials-file-tree` and `native-tokens`

[`default.nix`](../meta/design-system/default.nix) exports `partials-file-tree` and `native-tokens`.

`partials-file-tree` is the generated VFS subtree produced by `load-parts "partials"`. It is **not** tagged inside `default.nix`: assembly wraps it as `{"partials[dot:.design-system]" = design-system.partials-file-tree;}` in [`meta/system-assembly/each-host.nix`](../meta/system-assembly/each-host.nix), resolves tags there, and merges the result into `flake-file-tree`.

`native-tokens` is the token tree flattened to native values. The flattener reads each token's `native`; nothing recurses into a `value` because the token no longer carries one:

```nix
native-tokens =
  sundry.attrs.walk-until is-token
  (path: attrs: attrs.native)
  tokens;
```

A composite contributes its own `native` — `native-tokens.font.body` is `{ family = "JetBrainsMono NFP"; size = 16; }`. Its `native-repr` projects each part's `native`, so no generic token-walking is needed:

```nix
native-repr = value: {
  family = value.family.native;
  size = value.size.native;
};
```

A color's native value is an attrset of named hex representations: every 3- and 4-channel permutation of the `rr`/`gg`/`bb`/`aa` channel pairs, with and without a leading `#`. For example, `native-tokens.palette.blue."#rrggbb"` is `"#7aa6da"`, `native-tokens.palette.blue.rrggbbaa` is `"7aa6daff"`, and QML's ARGB ordering is available as `#aarrggbb`. Consumers pick the representation they need instead of slicing strings.

The tag makes the partials indistinguishable from any other `[dot]` subtree downstream. [`meta/system-assembly/each-host.nix`](../meta/system-assembly/each-host.nix) merges `partials-file-tree` into `flake-file-tree`, so the dotfile pipeline picks them up without special-casing them. `resolve-tags` runs on the partials tree exactly once, in the assembly — see [gotchas.md](gotchas.md).

## Generated partials

| Consumer | Generated file | Use |
| --- | --- | --- |
| CSS | `~/.design-system/partial.css` | Load the stylesheet, then reference a token as `var(--palette-blue)`. |
| Lua | `~/.design-system/partial.lua` | `dofile(os.getenv("HOME") .. "/.design-system/partial.lua")` returns a table; reference a token as `ds["palette-blue"]`. |
| QML | `~/.design-system/DesignTokens/DesignTokens.qml` + `qmldir` | `import DesignTokens`, then reference a token as `DesignTokens.ds_palette_blue`. The `DesignTokens` directory must be on the QML import path. |
| SCSS | `partial[i:sass].scss` | `@use "partial" as *;` in a `[mk:css]` entry point. |
| Rasi | `~/.design-system/partial.rasi` | `@import "~/.design-system/partial"`, then reference a token as `@ds-palette-blue`. |

All generators flatten nested token paths with hyphens. For example, `tokens.palette.blue` becomes `--palette-blue` in CSS, `$palette-blue` in SCSS, `ds-palette-blue` in Rasi, `["palette-blue"]` in Lua, and `ds_palette_blue` in QML (hyphens are not valid in QML property names, so they become underscores).

## Rasi rendering

Rasi values must remain valid even when a token is not used by the current Rofi theme:

| Token type | Rasi representation |
| --- | --- |
| color | `#rrggbbaa` |
| pixel dimension | `<number>px` |
| point dimension | unitless number |
| duration | integer milliseconds |
| cubic Bézier | list of four numbers |
| font family | quoted string |
| number, opacity, font weight | number |

Rasi global properties can be referenced only as complete values; they cannot be interpolated into part of another value. Define a composite token when a consumer needs a combined value.

## Composite tokens

Composite types validate their input token types and render the combined value according to each consumer's grammar. The font type combines a font-family token with a point-dimension token:

```nix
font.body = types.font font.family.propo font.size.body;
```

Its Rasi representation is `"JetBrainsMono NFP 16"`, while its SCSS representation is `16pt "JetBrainsMono NFP"`. Compose source tokens through a composite type instead of concatenating their rendered strings: quoting and value order differ between consumers.

## Extending the system

- Add a token in `tokens/` by constructing it through an existing type.
- Add a type in `types/` with a `value-check` and a `consumer-repr` covering every consumer registered in `consumers` in [`default.nix`](../meta/design-system/default.nix). `native-repr` defaults to `lib.id`; override it only for a composite.
- Add a composite type when one logical consumer value is assembled from multiple tokens; its `native-repr` projects the parts' `native`.
- Add a consumer by adding its name to `consumers` in [`default.nix`](../meta/design-system/default.nix), extending every type's `consumer-repr`, and adding a partial generator when the consumer needs an emitted file. The partial's `consumer` must match the registered name.

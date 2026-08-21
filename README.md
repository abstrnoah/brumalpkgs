# brumalpkgs

My personal ~~fork~~overlay of nixpkgs.

# Drop-in replacement of nixpkgs

This repository may used as a drop-in replacement of nixpkgs via the following officially-supported mechanisms:

1. As a flake: `brumalpkgs#legacyPackages`
2. As an import: `import inputs.brumalpkgs { /* nixpkgs configuration */ }`

In (2) above, `nixpkgs configuration` is merged with (overriding) brumalpkgs' configuration.
Any overlays in `nixpkgs configuration` are added *after* brumalpkgs' overlays.

Notably, since this is *not* a fork, you shouldn't expect to get nixpkgs source code from this repository.

Moreover, we make no real effort to replicate nixpkgs' flake interface, so don't expect to find things like `nixosSystem` or `htmlDocs`.

All packages provided by this flake are created by `callPackage` and thus are overridable.

# How to set upstream nixpkgs

The unique way of changing the upstream nixpkgs is by setting `inputs.brumalpkgs.inputs.nixpkgs`.

# Flake-parts module

Although you can use brumalpkgs just as you would nixpkgs as described above, if you plan to use brumalpkgs in flake-parts, then you'll probably prefer to use the shipped module.

The `.#flakeModules.default` module provides two essential features:
1. Configure brumalpkgs via flake-parts options, subsuming the `import inputs.brumalpkgs { /* nixpkgs configuration */ }` pattern.
2. Automatically set flake-parts `pkgs` module argument to an instance of brumalpkgs which is configured via (1).

The provided options are listed below, in the format `brumalpkgs.OPT = DEFAULT : TYPE` or `brumalpkgs.OPT : TYPE` if there is no default.

Notice. "Flake brumalpkgs" refers to the instance of brumalpkgs which is passed `config.brumalpkgs.config // { inherit system; }` for each `system`, where `config.brumalpkgs.config` is the option described below. Note this instance will *probably diverge* from `inputs.brumalpkgs`. Thus, if you want to avoid mixing versions of nixpkgs, then you **must not** access `inputs.brumalpkgs` when `brumalpkgs.SET_FLAKE_PKGS = true`.

What if you want multiple versions of nixpkgs/brumalpkgs in the same flake but with the same config? I recommend passing `brumalpkgs.config` to the other versions like `import inputs.nixpkgs-nonstandard-version brumalpkgs.config`.

- `brumalpkgs.SET_FLAKE_PKGS = false : bool`
    - Implements (2) above.
    - Set the flake-parts `perSystem` argument `pkgs` to the "flake brumalpkgs".
    - When this option is `false`, the other options have no effect.
- `brumalpkgs.config = { inherit (config.brumalpkgs) overlays allowUnfreePredicate; } : attrsOf any`
    - Implements (1) above.
    - The config verbatim which is passed to the flake instance brumalpkgs
- `brumalpkgs.overlays = inputs.brumalpkgs.overlaysList.


# Flake outputs

This flake provides the following outputs:

- `.#legacyPackages` - Equal to brumalpkgs' `pkgs` attribute set, which is obtained by passing `.#overlays` to upstream nixpkgs.
- `.#packages` - Packages which are added or overridden by us. Note this is always flattened and thus may not be in 1-1 correspondence with new packages appearing in brumalpkgs, in the case of package sets (e.g. `vimPlugins`).
- `.#overlays` - Exactly the overlays which produce our `pkgs`.
- `.#overlays` - Exactly the overlays which produce our `pkgs`.
- `.#lib` - Small library of Nix utilities (for us, library means *not* dependent on `system`). Most notably: `mkPkgs` (see below).
- `.#flakeModules` - TODO

The `mkPkgs { ... }` function is supposed to emulate the behaviour of `import <nixpkgs> { ... }`, merging `overlays` argument appropriately.
It is the unique way of producing an instance of brumalpkgs.
To access it, you can either `import inputs.brumalpkgs { ... }` or `inputs.brumalpkgs.lib.mkPkgs { ... }` (they are synonyms modulo `getFlake`).
Note that we recommend using this instead of `pkgs.extend` for performance reasons (nixpkgs manual says the latter is expensive).

# Nixpkgs use

I have found it sometimes difficult to reason about *which* nixpkgs one is using, because everything in the ecosystem uses nixpkgs, and sometimes in ways which are not synced.

To avoid such confusion, here is a trace of how brumalpkgs uses nixpkgs:

The flake input `nixpkgs` is invoked via `import inputs.nixpkgs { system, overlays, ... }` (see `mkPkgs` above).

The value of this `import` is assigned to the top-level flake-parts attribute `_module.args.pkgs`. This is the **only** place in the entire flake where upstream nixpkgs is accessed.

At this time, our version of nixpkgs is configured **solely** by adding to the `overlays` argument in the `import` above.

We **never** access the flake outputs of `inputs.nixpkgs`.

# Implementation details

Packages are generally defined in flake-parts modules under `packages/${name}.nix` or `packages/${name}/main.nix`.

These are put into top-level modules (instead of `callPackage`able files) to give access to scope like `inputs`.
That said, as many arguments as possible are put under `callPackage` scope so as to be overridable.

Most overlays are produced by a bespoke option `brumalpkgs.overlayAttrs`[^1].
These are like overlays, but may only alter one package at a time.

A package named `name` is added first as an overlay attribute `brmalpkgs.overlayAttrs.${name}` (or, in special cases, via a nontrival overlay), then put into `.#overlays.${name}`.

Then all the overlays are passed to nixpkgs as described above.

Finally, `.#packages` is computed by looking for the attribute names of `brumalpkgs.overlayAttrs` in `pkgs`.

[^1]: Not to be confused with flake-parts' overlayAttrs.

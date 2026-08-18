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

# Flake outputs

This flake provides the following outputs:

- `.#legacyPackages` - Equal to brumalpkgs' `pkgs` attribute set, which is obtained by passing `.#overlays` to upstream nixpkgs.
- `.#packages` - Packages which are added or overridden by us. Note this is always flattened and thus may not be in 1-1 correspondence with new packages appearing in brumalpkgs, in the case of package sets (e.g. `vimPlugins`).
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

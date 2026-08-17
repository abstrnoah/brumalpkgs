# brumalpkgs

My personal ~~fork~~override of nixpkgs.

# Drop-in replacement of nixpkgs

This repository may used as a drop-in replacement of nixpkgs via the following officially-supported mechanisms:

1. As a flake: `brumalpkgs#legacyPackages`
2. As an import: `import inputs.brumalpkgs { /* your configuration */ }`

In (2) above, `your configuration` is merged with (overriding) brumalpkgs' configuration.

Notably, since this is *not* a fork, you shouldn't expect to get nixpkgs source code from this repository.

Moreover, we make no real effort to replicate nixpkgs' flake interface, so don't expect to find things like `nixosSystem` or `htmlDocs`.

All packages provided by this flake are created by `callPackage` and thus are overridable.

# Flake outputs

This flake provides the following outputs:

- `.#legacyPackages` - The same package set as upstream's `nixpkgs#legacyPackages`, minus `.#packages`.
- `.#packages` - Packages which are added or overridden by us.
- `.#overlays` - Exactly the overlays which produce `.#packages`.
- `.#flakeModules` - TODO

# Nixpkgs use

I have found it sometimes reason about *which* nixpkgs one is using, because everything in the ecosystem uses nixpkgs, and sometimes in ways which are not synced.

To avoid such confusion, here is a trace of how brumalpkgs uses nixpkgs:

The flake input `nixpkgs` is invoked via `import inputs.nixpkgs { overlays, ... }`.

The value of this `import` is assigned to the top-level flake-parts attribute `_module.args.pkgs`. This is the **only** place in the entire flake where upstream nixpkgs is accessed.

At this time, our version of nixpkgs is configured **solely** by adding to the `overlay` attribute in the `import` above.

We **never** access the flake outputs of `inputs.nixpkgs`.

# Implementation details

All packages are defined in `callPackage`-compatible files under `packages/${name}/package.nix`.

Packages which need to be merged into nixpkgs in a nontrivial way get an overlay in `overlays/{name}.nix`.
Although this is impossible to enforce internally, by convention the overlay `overlays/{name}.nix` should only set `pkgs.name`.

The `.#overlays` output is a merge of trivial overlays from `packages/` plus those from `overlays/`, with the latter taking precedence.

The overlays in `.#overlays` are passed to the `import nixpkgs.nixpkgs` invocation described above.

The output `.#packages` is computed by looking for the attribute names of `.#overlays` in `pkgs`.

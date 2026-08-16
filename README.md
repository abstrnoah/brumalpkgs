# brumalpkgs

My personal ~~fork~~override of nixpkgs.

# Drop-in replacement of nixpkgs

This repository may used as a drop-in replacement of nixpkgs via the following officially-supported mechanisms:

1. As a flake: `brumalpkgs#legacyPackages`
2. As an import: `import inputs.brumalpkgs { /* your configuration */ }`

In (2) above, `your configuration` is merged with (overriding) brumalpkgs' configuration.

Notably, since this is *not* a fork, you shouldn't expect to get nixpkgs source code from this repository.

Moreover, we make no real effort to replicate nixpkgs' flake interface, so don't expect to find things like `nixosSystem` or `htmlDocs`.

# Flake outputs

This flake provides the following outputs:

- `legacyPackages` - The same package set as upstream's `nixpkgs#legacyPackages`, with some packages possibly overridden.
- `packages` - Union of `newPackages` and `overriddenPackages`.
- `newPackages` - Just the packages which this repository *adds* to nixpkgs.
- `overriddenPackages` - Just the packages which were already in nixpkgs but I've altered in some way.
- `flakeModules` - TODO

# brumalpkgs

My personal ~~fork~~overlay of nixpkgs.

Actually, this repository provides two distinct features:
1. An extended version of nixpkgs with my own modified or added packages.
2. A general-purpose flake module for handling flake-wide nixpkgs configuration.

# 1. Nixpkgs extension

This repository may be used as a drop-in replacement of nixpkgs via the following officially-supported mechanisms:

1. As a flake: `brumalpkgs#legacyPackages`
2. As an import: `import inputs.brumalpkgs { /* nixpkgs configuration */ }`

In (2), `nixpkgs configuration` is merged with (overriding) brumalpkgs' configuration.
Any overlays in `nixpkgs configuration` are added *after* brumalpkgs' overlays.

We make no real effort to replicate nixpkgs' flake interface, so don't expect to find things like `nixosSystem` or `htmlDocs`.

We try to make sure all packages provided by this flake overridable.

The unique way of changing the upstream nixpkgs is by setting `inputs.brumalpkgs.inputs.nixpkgs`.

# 2. Flake module for pkgs

The output `flakeModules.default` provides the `config.brumalpkgs` flake module.
The module's goal is to supply options for configuring the flake-level nixpkgs instance and make it available as the `pkgs` module argument.

Am I reinventing the wheel? Perhaps. I admit I didn't try very hard to find an existing implementation. I've been unsatisfied with flake-parts' easyOverlays module for lack of ability to reason about its behaviour. Generally I've found that nixpkgs is baked deeply into the Nix ecosystem, in ways which are often difficult to keep in sync or reason about. So I thought it would be easier to just create my own solution which I fully understand.

Note that we do not make an effort to support multiple versions of the same nixpkgs in the same flake. (Although I do personally have two instances in my own dotfiles, for packages which must be "held back".) We do provide the `brumalpkgs.pkgsWithBrumalpkgsOptions factory args` attribute, which may be useful for this purpose; see source code for now.

See the source code of `modules/brumalpkgs.nix` for the module options.

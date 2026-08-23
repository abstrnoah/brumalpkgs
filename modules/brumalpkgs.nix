{ lib, self, ... }:

let

  inherit (lib)
    mkOption
    mkEnableOption
    mkIf
    types
    mkAfter
    mkForce
    mapAttrs
    concatMap
    makeOverridable
    ;
  inherit (self.lib) overlayAttrsToOverlays;

  module =
    {

      inputs,
      config,
      ...
    }:
    let

      cfg = config.brumalpkgs;

      # NOTE TO SELF:
      # I tried going down the path of "what if pkgs were overridable :clown:".
      # My conclusion was no.

      /**
        This function is supposed to emulate the behaviour of the function `import <nixpkgs>`.

        This turns out to be nontrivial, and it is not entirely obvious how best to do it.
        Considering the tradeoffs, we've settled on the following philosophy:

        Overlays are appended, but config options are overridden.
        The idea is that someone should use overlays *and only overlays* to create their own version of nix.
        Therefore, any overlays passed to the new factory should append, not replace, brumalpkgs.overlays.
        In contrast, we view brumalpkgs.config as setting new *default* config. So it doesn't make sense to deeply merge.
      */
      brumalpkgsPkgsFactory =
        args@{
          system,
          overlays ? [ ],
          config ? { },
          ...
        }:
        import inputs.nixpkgs (
          args
          // {
            config = cfg.config // config;
            overlays = cfg.overlays ++ overlays;
          }
        );

    in
    {
      options.brumalpkgs = {
        enable = mkOption {
          default = false;
          example = true;
          description = ''
            Whether to override `pkgs` argument to `perSystem` modules with the instance of nixpkgs managed by this module.
            When set, the `pkgs` argument to `perSystem` should be the only instance of nixpkgs you use, unless you really know what you're doing.
          '';
          type = types.bool;
        };
        pkgsFactory = mkOption {
          type = types.raw;
          description = ''
            This is a function which is supposed to emulate `import <nixpkgs>`,
            but where `<nixpkgs>` is replaced with the instance managed by this
            module. Overlays passed as `overlays` are *appended* to
            brumalpkgs.overlays. An option passed as `config.$${name}`
            *overrides* brumalpkgs.config.$${name}.

            This read-only option is provided as a convenient way of
            re-exporting your configured nixpkgs in a way that can be used as a
            drop-in replacement of nixpkgs. For example, you could put this
            into a flake output `myflake#myNixpkgsFactory`, and then a consumer
            of your flake could replace their `import <nixpkgs>` with your
            `inputs.myflake.myNixpkgsFactory`.
          '';
          readOnly = true;
          default = brumalpkgsPkgsFactory;
        };
        config = mkOption {
          type = types.submodule {
            freeformType = types.lazyAttrsOf (
              types.unique {
                message = ''
                  No option has yet been declared for this nixpkgs config attribute,
                  so cannot be merged.
                '';
              } types.raw
            );
            options = {
              allowUnfreePackages = mkOption {
                type = types.listOf types.str;
              };
            };
          };
        };
        overlays = mkOption {
          type = types.listOf (types.functionTo (types.functionTo (types.lazyAttrsOf types.raw)));
          default = [ ];
        };
        overlayPackages = mkOption {
          type = types.lazyAttrsOf (types.functionTo (types.functionTo types.package));
          default = { };
        };
        overlayPackageSets = mkOption {
          type = types.lazyAttrsOf (types.functionTo (types.functionTo (types.lazyAttrsOf types.package)));
          default = { };
        };
      };
      config.brumalpkgs = {
        overlays = concatMap overlayAttrsToOverlays [
          cfg.overlayPackages
          cfg.overlayPackageSets
        ];
      };
      config.perSystem = (
        { system, ... }:
        {
          _module.args.pkgs = mkIf cfg.enable (mkForce (cfg.pkgsFactory { inherit system; }));
        }
      );
    };

in
{
  config.flake.flakeModules.brumalpkgs = module;
  config.flake.flakeModules.default = self.flakeModules.brumalpkgs;
  imports = [ module ];
}

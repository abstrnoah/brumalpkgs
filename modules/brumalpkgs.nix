{ self, ... }:

let

  inherit (self.lib) overlayAttrsToOverlays;

  module =
    {
      lib,
      inputs,
      config,
      ...
    }:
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
        ;
      cfg = config.brumalpkgs;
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
        config = mkOption {
          type = types.attrsOf types.anything;
          example = {
            allowUnfree = false;
          };
          description = ''
            The nixpkgs config managed by the brumalpkgs module.
            The other brumalpkgs options (e.g. brumalpkgs.overlays, etc.) will be merged into here *after*.
            Use those other options whenever possible; they're all the author has needed so far.
          '';
        };
        overlays = mkOption {
          type = types.listOf (types.functionTo (types.functionTo (types.attrsOf types.anything)));
          default = [ ];
          description = "Passed as config.overlays.";
        };
        overlayPackages = mkOption {
          type = types.attrsOf (types.functionTo (types.functionTo types.package));
          default = { };
          example = {
            dmenu = final: prev: final.rofi.override { symlink-dmenu = true; };
          };
          description = ''
            Named overlays which may only modify one package of pkgs at a time.
            For example, `overlayPackages.p = fn` gets transformed into the overlay `final: prev: { p = fn final prev; }`.
          '';
        };
        overlayPackageSets = mkOption {
          type = types.attrsOf (types.functionTo (types.functionTo (types.attrsOf types.package)));
          default = { };
          description = "Just like overlayPackages but for sets of packages like pkgs.vimPlugins.";
        };
        allowUnfreePackages = mkOption {
          type = types.listOf types.str;
        };
        mkPkgs = mkOption {
          type = types.unique { message = "This is a read-only function, see description."; } (
            types.functionTo types.pkgs
          );
          description = ''
            This read-only function exposes the pkgs factory as a function of the same type as `import <nixpkgs>`.
            It is meant to allow a repository, which has customised their nixpkgs via brumalpkgs, to expose their customisation via the same interface that legacy nixpkgs uses.
            It accepts the same sort of config attribute set as nixpkgs and merges it after the flake options are merged.
          '';
        };
      };
      config.brumalpkgs = {
        mkPkgs =
          c@{ system, ... }:
          import inputs.nixpkgs (
            cfg.config
            // c
            // {
              # TODO Improve?
              allowUnfreePackages = cfg.allowUnfreePackages ++ (c.allowUnfreePackages or [ ]);
              overlays = cfg.overlays ++ (c.overlays or [ ]);
            }
          );
        overlays = concatMap overlayAttrsToOverlays [
          cfg.overlayPackages
          cfg.overlayPackageSets
        ];
        config = mkAfter {
          inherit (cfg) overlays allowUnfreePackages;
        };
      };
      config.perSystem = mkIf cfg.enable (
        { system, ... }:
        {
          _module.args.pkgs = mkForce (cfg.mkPkgs { inherit system; });
        }
      );
    };

in
{
  config.flake.flakeModules.brumalpkgs = module;
  config.flake.flakeModules.default = self.flakeModules.brumalpkgs;
  imports = [ module ];
}

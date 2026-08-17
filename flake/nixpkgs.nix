{
  self,
  config,
  lib,
  inputs,
  ...
}:
let
  inherit (lib) mkOption types;
  inherit (self.lib) overlayType;
in
{
  options.brumalpkgs.overlays = mkOption {
    type = types.listOf overlayType;
    default = [ ];
  };

  config.perSystem =
    { system, ... }:
    {
      # NOTICE: This is the unique origin of flake-level `pkgs`.
      _module.args.pkgs = lib.mkForce (
        import inputs.nixpkgs {
          inherit system;
          inherit (config.brumalpkgs) overlays;
        }
      );
    };
}

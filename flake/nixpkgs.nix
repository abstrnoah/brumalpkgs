{
  self,
  lib,
  inputs,
  ...
}:
let
  inherit (lib) mkForce mapAttrsToList;
in
{
  config.perSystem =
    { system, ... }:
    {
      # NOTICE: This is the unique origin of flake-level `pkgs`.
      _module.args.pkgs = mkForce (
        import inputs.nixpkgs {
          inherit system;
          overlays = mapAttrsToList (_: v: v) self.overlays;
        }
      );
    };
}

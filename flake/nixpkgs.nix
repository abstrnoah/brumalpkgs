{
  self,
  lib,
  inputs,
  ...
}:
let
  inherit (lib) mkForce mapAttrsToList;
  inherit (self.lib) mkPkgs;
in
{
  config.perSystem =
    { system, ... }:
    {
      # NOTICE: This is the unique origin of flake-level `pkgs`.
      _module.args.pkgs = mkForce (mkPkgs {
        inherit system;
      });
    };
}

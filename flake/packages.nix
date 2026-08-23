{
  lib,
  self,
  config,
  ...
}:
let
  inherit (lib) getAttrs attrNames concatMapAttrs;
  inherit (self.lib) bogusArgForAttrNames;
in
{
  perSystem =
    { pkgs, ... }:
    let

      packagesFromOverlayPackages = getAttrs (attrNames config.brumalpkgs.overlayPackages) pkgs;

      packagesFromOverlayPackageSets = concatMapAttrs (
        setName: value:
        getAttrs (attrNames (value (bogusArgForAttrNames { }) (bogusArgForAttrNames { }))) pkgs.${setName}
      ) config.brumalpkgs.overlayPackageSets;

    in
    {
      legacyPackages = pkgs;
      # packages = packagesFromOverlayPackages // packagesFromOverlayPackageSets;
    };
}

{
  lib,
  self,
  config,
  ...
}:
let
  inherit (lib) mergeAttrsList;
  inherit (self.lib) overlayAttrsToNamedOverlays;
in
{
  flake.overlays = mergeAttrsList (
    map overlayAttrsToNamedOverlays [
      config.brumalpkgs.overlayPackages
      config.brumalpkgs.overlayPackageSets
    ]
  );
}

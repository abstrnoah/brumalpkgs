{
  lib,
  self,
  config,
  ...
}:
let
  inherit (lib) mergeAttrsList;
  inherit (self.lib) overlayPackagesToNamedOverlays overlayPackageSetsToNamedOverlays;
in
{
  flake.overlays =
    (overlayPackagesToNamedOverlays config.brumalpkgs.overlayPackages)
    // (overlayPackagesToNamedOverlays config.brumalpkgs.overlayPackageSets);
}

{ config, lib, ... }:
let
  inherit (lib) getAttrs attrNames removeAttrs;
in
{
  perSystem =
    { pkgs, self', ... }:
    {
      # NOTE: This automatically adds any overlayAttrs-modified packages to the packages output. However, if there are any overlays added outside of overlayAttrs, then their packages must be manually added to packages output.
      packages = getAttrs (attrNames config.brumalpkgs.overlayAttrs) pkgs;
      legacyPackages = pkgs;
    };
}

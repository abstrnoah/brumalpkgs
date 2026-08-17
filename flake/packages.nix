{ self, lib, ... }:
let
  inherit (lib) getAttrs attrNames removeAttrs;
in
{
  perSystem =
    { pkgs, self', ... }:
    {
      packages = getAttrs (attrNames self.overlays) pkgs;
      legacyPackages = removeAttrs pkgs (attrNames self'.packages);
    };
}

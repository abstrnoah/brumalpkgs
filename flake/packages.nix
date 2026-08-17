{ self, lib, ... }:
let

  inherit (lib)
    getAttrs
    attrNames
    mapAttrs
    mapAttrs'
    readDir
    mapAttrsToList
    nameValuePair
    ;

  inherit (self.lib) isRegularNixFile removeNixSuffix;

  packagesDir = ../packages;

  packagePaths = mapAttrs (
    name: type:
    if type != "directory" then
      throw "Packages must be regular files named like packages/$${name}/package.nix: ${name}"
    else
      packagesDir + "/${name}/package.nix"
  ) (readDir packagesDir);

  packageToDefaultOverlay = name: path: final: prev: { ${name} = final.callPackage path { }; };

  defaultOverlays = mapAttrsToList packageToDefaultOverlay packagePaths;

  overlaysDir = ../overlays;

  overlayPaths = mapAttrs' (
    name: type:
    if !(isRegularNixFile name type) then
      throw "Overlays must be regular files named like overlays/$${name}.nix: ${name}"
    else
      nameValuePair (removeNixSuffix name) (overlaysDir + "/${name}")
  ) (readDir overlaysDir);

  customOverlays = mapAttrs (_: path: import path) overlayPaths;

in
{
  flake.brumalpkgs.overlays = defaultOverlays // customOverlays;

  perSystem =
    { pkgs, self', ... }:
    {
      packages = getAttrs (attrNames self.overlays) pkgs;
      legacyPackages = removeAttrs pkgs (attrNames self'.packages);
    };
}

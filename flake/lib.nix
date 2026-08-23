{
  inputs,
  lib,
  self,
  ...
}:
let
  inherit (lib)
    mkOptionType
    isFunction
    mergeOneOption
    hasSuffix
    removeSuffix
    attrValues
    mapAttrs
    mapAttrsToList
    ;
in
{
  flake.lib = rec {

    bogusArgForAttrNames =
      { }: throw "This argument is bogus and was only passed to compute attribute names.";

    overlayPackagesToNamedOverlays =
      overlayPackages:
      mapAttrs (name: value: (final: prev: { ${name} = (value final prev); })) overlayPackages;

    overlayPackagesToOverlays =
      overlayPackages: attrValues (overlayPackagesToNamedOverlays overlayPackages);

    overlayPackageSetsToNamedOverlays =
      overlayPackageSets:
      mapAttrs (
        name: value: (final: prev: { ${name} = prev.${name} // (value final prev); })
      ) overlayPackageSets;

    overlayPackageSetsToOverlays =
      overlayPackageSets: attrValues (overlayPackageSetsToNamedOverlays overlayPackageSets);

  };
}

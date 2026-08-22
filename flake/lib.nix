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
  inherit (self.lib)
    overlayAttrsToNamedOverlays
    ;
in
{
  flake.lib = {

    bogusArgForAttrNames =
      { }: throw "This argument is bogus and was only passed to compute attribute names.";

    overlayAttrsToNamedOverlays =
      overlayAttrs: mapAttrs (name: value: (final: prev: { ${name} = (value final prev); })) overlayAttrs;

    overlayAttrsToOverlays = overlayAttrs: attrValues (overlayAttrsToNamedOverlays overlayAttrs);

  };
}

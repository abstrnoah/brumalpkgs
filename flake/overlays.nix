{
  self,
  lib,
  config,
  ...
}:
let
  inherit (lib)
    mkOption
    mkOptionType
    isFunction
    mergeOneOption
    types
    mapAttrs
    ;

  overlayAttrType = mkOptionType {
    name = "overlay attribute value";
    description = "A function like `final: prev: package` (this is NOT an overlay).";
    check = isFunction;
    merge = mergeOneOption;
  };
in
{
  options.brumalpkgs.overlayAttrs = mkOption {
    type = types.attrsOf overlayAttrType;
    default = { };
  };

  config.flake.overlays = mapAttrs (
    name: value: (final: prev: { ${name} = (value final prev); })
  ) config.brumalpkgs.overlayAttrs;
}

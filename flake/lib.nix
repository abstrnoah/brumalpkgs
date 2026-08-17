{ lib, ... }:
let
  inherit (lib)
    mkOptionType
    isFunction
    mergeOneOption
    hasSuffix
    removeSuffix
    ;
in
{
  flake.lib = {

    # From nixpkgs/nixos/modules/misc/nixpkgs.nix
    overlayType = mkOptionType {
      name = "nixpkgs-overlay";
      description = "nixpkgs overlay";
      check = isFunction;
      merge = mergeOneOption;
    };

    isRegularNixFile = name: type: type == "regular" && hasSuffix ".nix";
    removeNixSuffix = removeSuffix ".nix";

  };
}

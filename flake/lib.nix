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
    ;
in
{
  flake.lib = {

    mkPkgs =
      cfg@{ system, ... }:
      import inputs.nixpkgs (
        cfg
        // {
          overlays = (attrValues self.overlays) ++ (cfg.overlays or [ ]);
        }
      );

    # From nixpkgs/nixos/modules/misc/nixpkgs.nix
    overlayType = mkOptionType {
      name = "nixpkgs-overlay";
      description = "nixpkgs overlay";
      check = isFunction;
      merge = mergeOneOption;
    };

    isRegularNixFile = name: type: type == "regular" && hasSuffix ".nix";
    removeNixSuffix = removeSuffix ".nix";

    bogusArgForAttrNames = throw "This argument is bogus and was only passed to compute attribute names.";

    overlayAttrsToOverlay =
      overlayAttrs: mapAttrs (name: value: (final: prev: { ${name} = (value final prev); })) overlayAttrs;

  };
}

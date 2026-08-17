{ inputs, ... }:
{
  brumalpkgs.overlayAttrs.agenix =
    final: prev: inputs.agenix.packages.${final.stdenv.hostPlatform.system}.default;
}

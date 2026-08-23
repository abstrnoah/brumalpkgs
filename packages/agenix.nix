{ inputs, ... }:
{
  brumalpkgs.overlayPackages.agenix =
    final: prev: inputs.agenix.packages.${final.stdenv.hostPlatform.system}.default;
}

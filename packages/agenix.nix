{ inputs, ... }:
{
  brumalpkgs.overlays = [
    (final: prev: { agenix = inputs.agenix.packages.${final.stdenv.hostPlatform.system}.default; })
  ];
}

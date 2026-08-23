{ inputs, ... }: {
  brumalpkgs.overlayPackages.emplacetree =
    final: prev: inputs.emplacetree.packages.${final.stdenv.hostPlatform.system}.default;
}

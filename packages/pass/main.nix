{
  brumalpkgs.overlayPackages.pass =
    final: prev:
    prev.pass.overrideAttrs (final: prev: { patches = prev.patches ++ [ ./set-prompt.patch ]; });
}

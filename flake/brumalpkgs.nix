{ self, config, ... }:
{
  brumalpkgs.enable = true;
  flake.lib = { inherit (config.brumalpkgs) pkgsFactory; };
}

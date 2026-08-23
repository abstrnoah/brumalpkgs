let

  module =
    { lib, ... }:
    let
      inherit (lib) mkOption types;
    in
    {
      options.flake.lib = mkOption {
        # NOTICE: The type `attrsOf anything` causes infinite recursion.
        type = types.attrsOf types.raw;
        default = { };
        example = {
          myIdentityFunction = x: x;
        };
        description = "The flake's .#lib output.";
      };
    };

in
{
  config.flake.flakeModules.lib = module;
  imports = [ module ];
}

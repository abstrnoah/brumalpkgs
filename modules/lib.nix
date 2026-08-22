let

  module =
    { lib, ... }:
    let
      inherit (lib) mkOption types;
    in
    {
      options.flake.lib = mkOption {
        type = types.attrsOf types.anything;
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

{ lib, ... }:
let

  inherit (lib)
    mkOption
    types
    mkIf
    mkForce
    ;

  nixosModule = {
    flake.nixosModules.brumalpkgs =
      { config, ... }:
      let
        cfg = config.brumalpkgs;
      in
      {
        options = {
          enable = mkOption {
            default = false;
            example = true;
            description = ''
              Whether to set the nixos module `pkgs` argument to the instance of nixpkgs managed by the flake-level brumalpkgs module.

              In detail, we mkForce the nixpkgs.pkgs nixos option. See the nixos manual for the documentation of that option (hint: you shouldn't use nixpkgs.config).
            '';
            type = types.bool;
          };
          withSystem =
            let
              msg = ''
                In order to access the flake-level instance of pkgs, we need *your* instance of flake-parts' `withSystem` module argument.

                You must set the brumalpkgs.withSystem option yourself, using a configuration like the following:

                ```
                { inputs, withSystem, ... }:
                flake.nixosModules.myNixosModule = {
                  imports = [ inputs.brumalpkgs.nixosModules.default ];
                  config.brumalpkgs = {
                    enable = true;
                    inherit withSystem;
                  };
                };
                ```
              '';
            in
            mkOption {
              description = msg;
              default = throw msg;
              type = types.uniq types.raw;
            };
        };
        config.nixpkgs.pkgs = mkIf cfg.enable (
          mkForce (cfg.withSystem config.nixpkgs.hostPlatform.system ({ pkgs, ... }: pkgs))
        );
      };
  };

in
{
  config.flake.nixosModules.default = nixosModule;
}

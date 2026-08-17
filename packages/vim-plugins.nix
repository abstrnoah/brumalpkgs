{
  self,
  inputs,
  lib,
  ...
}:

let
  inherit (lib) mapAttrs getAttrs attrNames;
  inherit (self.lib) bogusArgForAttrNames;

  overlayAttrs = {

  };

  vimPluginOverlays = mapAttrs (name: _: final: prev: {
    vimPlugins.${name} = final.${name};
  }) overlayAttrs;

in
{
  flake.overlays.vimPlugins = final: prev: {
    vimPlugins = {

      "wiki-vim" = final.vimUtils.buildVimPlugin {
        name = "wiki.vim";
        src = inputs.wiki-vim;
      };

      "lists-vim" = final.vimUtils.buildVimPlugin {
        name = "lists.vim";
        src = inputs.lists-vim;
      };

      "telescope-egrepify-nvim" = final.pkgs.vimUtils.buildVimPlugin {
        name = "telescope-egrepify.nvim";
        src = inputs.telescope-egrepify-nvim;
      };

    };
  };

  perSystem = { pkgs, ... }: {
    packages = getAttrs (attrNames (self.overlays.vimPlugins bogusArgForAttrNames bogusArgForAttrNames).vimPlugins) pkgs.vimPlugins;
  };
}

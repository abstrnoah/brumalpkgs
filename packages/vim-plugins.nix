{
  self,
  inputs,
  ...
}:
{
  brumalpkgs.overlayPackageSets.vimPlugins = final: prev: {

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
}

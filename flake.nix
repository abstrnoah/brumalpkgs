{
  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    i3-new-workspace.url = "github:mivort/i3-new-workspace";
    i3-new-workspace.flake = false;

    emplacetree.url = "github:abstrnoah/emplacetree";
    emplacetree.inputs.nixpkgs.follows = "nixpkgs";

    agenix.url = "github:ryantm/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";
    agenix.inputs.darwin.follows = "";

    wiki-vim.url = "github:abstrnoah/wiki.vim/1f82f8a2fee6686e80386689b3ec67e97b0a8768";
    wiki-vim.flake = false;

    lists-vim.url = "github:abstrnoah/lists.vim/1483c87b878cc4ef8684d83f76997deae5989437";
    lists-vim.flake = false;

    telescope-egrepify-nvim.url = "github:fdschmidt93/telescope-egrepify.nvim";
    telescope-egrepify-nvim.flake = false;
  };

  outputs =
    inputs@{
      flake-parts,
      import-tree,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } (import-tree [
      ./flake/systems.nix
      ./flake/flakeModules.nix
      ./flake/formatter.nix
      ./flake/packages.nix
      ./modules
      ./packages/agenix.nix
      ./packages/vim-plugins.nix
      ./flake/lib.nix
      ./flake/brumalpkgs.nix
      ./flake/overlays.nix
    ]);
}

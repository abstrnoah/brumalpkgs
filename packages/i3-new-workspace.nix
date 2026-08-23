{ inputs, lib, ... }:
let

  inherit (lib) readFile;

  name = "i3-new-workspace";

  package =
    {
      writeShellApplication,
      i3,
    }:
    writeShellApplication {
      inherit name;
      text = readFile "${inputs.i3-new-workspace}/i3-new-workspace";
      runtimeInputs = [ i3 ];
    };

in
{
  brumalpkgs.overlayPackages.${name} = final: prev: final.callPackage package { };
}

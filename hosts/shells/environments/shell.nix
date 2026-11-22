{ pkgs, ... }:
let
  # Load common settings
  baseShell = import ../../shell.nix { inherit pkgs; };
in
pkgs.mkShell {
  # Inherit settings from base shell
  inherit (baseShell) pure;

  # Inherit buildInputs from base shell
  nativeBuildInputs = (baseShell.nativeBuildInputs or []) ++ (with pkgs; [
  ]);

  # Inherit buildInputs from base shell
  buildInputs = (baseShell.buildInputs or []) ++ (with pkgs; [
  ]);

  shellHook = ''
    ${baseShell.shellHook}
  '';
}

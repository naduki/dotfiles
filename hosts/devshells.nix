{ inputs, ... }: {
  # nix devshells
  perSystem = { system, ... }:
    let
      pkgs = import inputs.package {
        inherit system;
      };
      # pkgsCuda = import inputs.package {
      #   inherit system;
      #   config = {
      #     allowUnfree = true;
      #     cudaSupport = true;
      #     # CUDA キャッシュ利用時は設定しない
      #     cudaCapabilities = [ "8.9" ];  # for 4000
      #   };
      # };
    in {
      # nix develop <flakeDir>#<name>
      devShells = {
        default = import ./shells/shell.nix { inherit pkgs; };
      };
    };
}

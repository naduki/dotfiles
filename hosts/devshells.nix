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
      #     # Do not set this when using the CUDA cache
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

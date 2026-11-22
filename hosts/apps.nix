{ inputs, ... }: {
  # nix run <flakeDir>#<name>
  perSystem = { system, lib, ... }:
    let
      # pkgs = import inputs.package {
      #   inherit system;
      # };
      pkgsCuda = import inputs.package {
        inherit system;
        config = {
          allowUnfree = true;
          cudaSupport = true;
          # Do not set this when using the CUDA cache
          # cudaCapabilities = [ "8.9" ];  # for 4000
        };
      };
      # Wrapper with a fixed --base-directory (extra arguments can be passed via "$@")
      comfyui = pkgsCuda.writeShellApplication {
        name = "comfyui";
        text = ''
          exec ${lib.getExe pkgsCuda.comfyui} --base-directory /home/share/comfyui-data "$@"
        '';
      };
    in
    # comfyui (CUDA) is only available for x86_64-linux
    lib.optionalAttrs (system == "x86_64-linux") {
      apps.comfyui = {
        type = "app";
        program = lib.getExe comfyui;
        meta.description = "ComfyUI with CUDA";
      };
    };
}

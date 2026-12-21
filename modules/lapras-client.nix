{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.lapras-client;
in
{
  options.programs.lapras-client = {
    enable = lib.mkEnableOption "lapras-client";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../packages/lapras-client.nix { };
      defaultText = lib.literalExpression "pkgs.callPackage ../packages/lapras-client.nix { }";
      example = lib.literalExpression ''
        pkgs.lapras-client.override {
          extraEnv = {
            MANGOHUD = true;
          };
        }
      '';
      apply =
        lapras:
        lapras.override (prev: {
          extraPkgs = p: (cfg.extraPackages ++ lib.optionals (prev ? extraPkgs) (prev.extraPkgs p));
          extraLibraries =
            p:
            let
              prevLibs = if prev ? extraLibraries then prev.extraLibraries p else [ ];
              additionalLibs =
                with config.hardware.graphics;
                if p.stdenv.hostPlatform.is64bit then
                  [ package ] ++ extraPackages
                else
                  [ package32 ] ++ extraPackages32;
            in
            prevLibs ++ additionalLibs;
        });
      description = ''
        The Lapras client package to use. Additional libraries are added from the
        system configuration to ensure graphics work properly.
      '';
    };

    extraPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      example = lib.literalExpression ''
        with pkgs; [
          mangohud
        ]
      '';
      description = "Additional packages to add to the Lapras client environment.";
    };
  };

  config = lib.mkIf cfg.enable {
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };

    hardware.steam-hardware.enable = true;

    services.pulseaudio.support32Bit = config.services.pulseaudio.enable;
    services.pipewire.alsa.support32Bit = config.services.pipewire.alsa.enable;

    environment.systemPackages = [ cfg.package ];
  };
}

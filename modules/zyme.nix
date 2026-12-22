{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.zyme;
in
{
  options.programs.zyme = {
    enable = lib.mkEnableOption "zyme";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../packages/zyme.nix { };
      defaultText = lib.literalExpression "pkgs.callPackage ../packages/zyme.nix { }";
      example = lib.literalExpression ''
        pkgs.zyme.override {
          extraEnv = {
            MANGOHUD = true;
          };
        }
      '';
      apply =
        zyme:
        zyme.override (prev: {
          extraPkgs = p: (cfg.extraPackages ++ lib.optionals (prev ? extraPkgs) (prev.extraPkgs p));
          extraCompatPackages = (prev.extraCompatPackages or [ ]) ++ cfg.extraCompatPackages;
          extraEnv = (prev.extraEnv or { }) // cfg.extraEnv;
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
        The Zyme client package to use. Additional libraries are added from the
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
      description = "Additional packages to add to the Zyme client environment.";
    };

    extraCompatPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      example = lib.literalExpression ''
        with pkgs; [
          proton-ge-bin
        ]
      '';
      description = ''
        Extra packages to be used as compatibility tools for the Zyme client.
        Packages must have a `steamcompattool` output, such as `proton-ge-bin`.
        They are added to `STEAM_EXTRA_COMPAT_TOOLS_PATHS`.
      '';
    };

    extraEnv = lib.mkOption {
      type = lib.types.attrsOf (lib.types.either lib.types.str lib.types.bool);
      default = { };
      example = lib.literalExpression ''
        {
          MANGOHUD = "1";
        }
      '';
      description = "Environment variables passed to the Zyme client.";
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

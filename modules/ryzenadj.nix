{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.ryzenadj;

  mkProfile = defaults: {
    options = {
      fastLimit = lib.mkOption {
        type = lib.types.ints.positive;
        default = defaults.fastLimit;
        description = "PPT fast limit in milliwatts (`--fast-limit`).";
      };

      slowLimit = lib.mkOption {
        type = lib.types.ints.positive;
        default = defaults.slowLimit;
        description = "PPT slow limit in milliwatts (`--slow-limit`).";
      };

      tctlTemp = lib.mkOption {
        type = lib.types.ints.between 1 110;
        default = defaults.tctlTemp;
        description = "Tctl temperature limit in degrees Celsius (`--tctl-temp`).";
      };

      apuSkinTemp = lib.mkOption {
        type = lib.types.ints.between 1 100;
        default = defaults.apuSkinTemp;
        description = "APU skin temperature limit in degrees Celsius (`--apu-skin-temp`).";
      };

      skinTempLimit = lib.mkOption {
        type = lib.types.nullOr lib.types.ints.positive;
        default = defaults.skinTempLimit;
        description = ''
          Power limit in milliwatts applied when the skin temperature limit is
          exceeded (`--skin-temp-limit`). `null` leaves the firmware default.
        '';
      };
    };
  };

  profileArgs =
    profile:
    lib.concatStringsSep " " (
      [
        "--fast-limit=${toString profile.fastLimit}"
        "--slow-limit=${toString profile.slowLimit}"
        "--tctl-temp=${toString profile.tctlTemp}"
        "--apu-skin-temp=${toString profile.apuSkinTemp}"
      ]
      ++ lib.optional (
        profile.skinTempLimit != null
      ) "--skin-temp-limit=${toString profile.skinTempLimit}"
    );

  applyScript = pkgs.writeShellScript "ryzenadj-apply" ''
    set -eu

    ac_online=0
    for online in /sys/class/power_supply/*/online; do
      [ -e "$online" ] || continue
      supply="''${online%/online}"
      if [ "$(cat "$supply/type")" = "Mains" ] && [ "$(cat "$online")" = "1" ]; then
        ac_online=1
        break
      fi
    done

    if [ "$ac_online" = "1" ]; then
      exec ${lib.getExe pkgs.ryzenadj} ${profileArgs cfg.ac}
    else
      exec ${lib.getExe pkgs.ryzenadj} ${profileArgs cfg.battery}
    fi
  '';
in
{
  options.services.ryzenadj = {
    enable = lib.mkEnableOption "RyzenAdj power limit profiles for AMD Ryzen laptops";

    ac = lib.mkOption {
      type = lib.types.submodule (mkProfile {
        fastLimit = 25000;
        slowLimit = 15000;
        tctlTemp = 90;
        apuSkinTemp = 48;
        skinTempLimit = null;
      });
      default = { };
      description = "Profile applied while AC power is connected.";
    };

    battery = lib.mkOption {
      type = lib.types.submodule (mkProfile {
        fastLimit = 18000;
        slowLimit = 12000;
        tctlTemp = 85;
        apuSkinTemp = 45;
        skinTempLimit = 10000;
      });
      default = { };
      description = "Profile applied while running on battery.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.ac.slowLimit <= cfg.ac.fastLimit;
        message = "services.ryzenadj.ac.slowLimit must not exceed ac.fastLimit.";
      }
      {
        assertion = cfg.battery.slowLimit <= cfg.battery.fastLimit;
        message = "services.ryzenadj.battery.slowLimit must not exceed battery.fastLimit.";
      }
      {
        assertion = cfg.ac.skinTempLimit == null || cfg.ac.skinTempLimit <= cfg.ac.slowLimit;
        message = "services.ryzenadj.ac.skinTempLimit must not exceed ac.slowLimit.";
      }
      {
        assertion = cfg.battery.skinTempLimit == null || cfg.battery.skinTempLimit <= cfg.battery.slowLimit;
        message = "services.ryzenadj.battery.skinTempLimit must not exceed battery.slowLimit.";
      }
    ];

    hardware.cpu.amd.ryzen-smu.enable = true;
    environment.systemPackages = [ pkgs.ryzenadj ];

    systemd.services.ryzenadj = {
      description = "Apply RyzenAdj power limit profile";
      wantedBy = [ "multi-user.target" ];
      after = [ "systemd-modules-load.service" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = applyScript;
        ProtectSystem = "full";
        ProtectHome = true;
        PrivateTmp = true;
        NoNewPrivileges = true;
      };
    };

    services.udev.extraRules = ''
      SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ACTION=="change", TAG+="systemd", ENV{SYSTEMD_WANTS}+="ryzenadj.service"
    '';

    powerManagement.resumeCommands = lib.mkAfter ''
      systemctl restart ryzenadj.service
    '';
  };
}

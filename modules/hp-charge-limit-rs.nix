{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.hp-charge-limit-rs;
in
{
  options.services.hp-charge-limit-rs = {
    enable = lib.mkEnableOption "HP laptop battery charge limiter";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../packages/hp-charge-limit-rs.nix { };
      defaultText = lib.literalExpression "pkgs.callPackage ../packages/hp-charge-limit-rs.nix { }";
      description = "The hp-charge-limit-rs package to use.";
    };

    stopThreshold = lib.mkOption {
      type = lib.types.ints.between 1 100;
      default = 80;
      example = 90;
      description = "Battery percentage at or above which charging stops.";
    };

    startThreshold = lib.mkOption {
      type = lib.types.ints.between 0 99;
      default = 75;
      example = 80;
      description = "Battery percentage at or below which charging resumes.";
    };

    interval = lib.mkOption {
      type = lib.types.ints.unsigned;
      default = 30;
      example = 60;
      description = "Seconds between battery polls. Must be at least 5.";
    };

    runMode = lib.mkOption {
      type = lib.types.enum [
        "inhibit"
        "hold"
        "auto"
      ];
      default = "inhibit";
      description = ''
        Firmware mode requested while running at or above `stopThreshold`.
        `inhibit` stops charging (white LED), `hold` uses firmware hold
        (orange LED) and `auto` leaves normal charging.
      '';
    };

    offMode = lib.mkOption {
      type = lib.types.enum [
        "hold"
        "inhibit"
        "auto"
        "keep"
      ];
      default = "hold";
      description = ''
        Firmware mode set at shutdown or reboot. At or below `offMin` percent,
        `auto` is used instead unless this is `keep`.
      '';
    };

    offMin = lib.mkOption {
      type = lib.types.ints.between 0 100;
      default = 40;
      description = "Battery percentage at or below which shutdown uses `auto` mode.";
    };

    stopMode = lib.mkOption {
      type = lib.types.enum [
        "auto"
        "inhibit"
        "hold"
        "keep"
      ];
      default = "auto";
      description = "Firmware mode set when only the service is stopped.";
    };

    notify = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Broadcast D-Bus signals and autostart desktop notifications.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.startThreshold < cfg.stopThreshold;
        message = "services.hp-charge-limit-rs.startThreshold must be lower than stopThreshold.";
      }
      {
        assertion = cfg.interval >= 5;
        message = "services.hp-charge-limit-rs.interval must be at least 5 seconds.";
      }
    ];

    boot.kernelModules = [ "acpi_call" ];
    boot.extraModulePackages = [ config.boot.kernelPackages.acpi_call ];

    environment.systemPackages = [ cfg.package ];

    services.dbus.packages = lib.mkIf cfg.notify [
      (pkgs.writeTextDir "share/dbus-1/system.d/io.github.kralonur.HpChargeLimit.conf" ''
        <!DOCTYPE busconfig PUBLIC "-//freedesktop//DTD D-Bus Bus Configuration 1.0//EN"
         "http://www.freedesktop.org/standards/dbus/1.0/busconfig.dtd">
        <busconfig>
          <policy user="root">
            <allow own="io.github.kralonur.HpChargeLimit"/>
          </policy>
        </busconfig>
      '')
    ];

    environment.etc = lib.mkIf cfg.notify {
      "xdg/autostart/io.github.kralonur.HpChargeLimit.Notify.desktop".text = ''
        [Desktop Entry]
        Type=Application
        Name=HP Charge Limit Notifications
        Comment=Desktop notifications from the hp-charge-limit-rs daemon
        Icon=battery
        TryExec=${lib.getExe cfg.package}
        Exec=${lib.getExe cfg.package} notify
        Terminal=false
        NoDisplay=true
        X-GNOME-Autostart-enabled=true
      '';
    };

    systemd.services.hp-charge-limit-rs = {
      description = "Battery charge limiter via ACPI WMI";
      documentation = [ "https://github.com/kralonur/hp-charge-limit-rs" ];
      wantedBy = [ "multi-user.target" ];
      after = [ "systemd-modules-load.service" ];
      path = [ pkgs.acpica-tools ];

      environment = {
        HP_CHARGE_LIMIT_RS_STOP = toString cfg.stopThreshold;
        HP_CHARGE_LIMIT_RS_START = toString cfg.startThreshold;
        HP_CHARGE_LIMIT_RS_INTERVAL = toString cfg.interval;
        HP_CHARGE_LIMIT_RS_RUN_MODE = cfg.runMode;
        HP_CHARGE_LIMIT_RS_OFF_MODE = cfg.offMode;
        HP_CHARGE_LIMIT_RS_OFF_MIN = toString cfg.offMin;
        HP_CHARGE_LIMIT_RS_STOP_MODE = cfg.stopMode;
        HP_CHARGE_LIMIT_RS_NOTIFY = lib.boolToString cfg.notify;
      };

      serviceConfig = {
        Type = "simple";
        ExecStart = "${lib.getExe cfg.package} daemon";
        Restart = "on-failure";
        RestartSec = 5;
        TimeoutStopSec = 135;
        StateDirectory = "hp-charge-limit-rs";
        ProtectSystem = "full";
        ProtectHome = true;
        PrivateTmp = true;
        NoNewPrivileges = true;
      };
    };
  };
}

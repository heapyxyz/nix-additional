# `hp-charge-limit-rs`

This repo provides [hp-charge-limit-rs](https://github.com/kralonur/hp-charge-limit-rs) as a Nix package and a NixOS module.

It only works on `x86_64-linux`. Check the [tested models list](https://github.com/kralonur/hp-charge-limit-rs#tested-models) and run `sudo hp-charge-limit-rs diagnose` after installation.

## Add the module

Add this repo as a flake input:

```nix
{
  inputs.nix-additional.url = "github:heapyxyz/nix-additional";
}
```

Then enable the module in your NixOS configuration:

```nix
{ inputs, ... }:

{
  imports = [ inputs.nix-additional.nixosModules.hp-charge-limit-rs ];

  services.hp-charge-limit-rs = {
    enable = true;
    stopThreshold = 80;
    startThreshold = 75;
    interval = 30;
    runMode = "inhibit";
    offMode = "hold";
    offMin = 40;
    stopMode = "auto";
    notify = true;
  };
}
```

The service stops charging at 80% and resumes at 75%. Use `hp-charge-limit-rs bypass on` to allow a full charge temporarily and `bypass off` to resume limiting. `status`, `diagnose` and `set` are also available.

## Options

| Option           | Default                                                   | Meaning                                                                                 |
| ---------------- | --------------------------------------------------------- | --------------------------------------------------------------------------------------- |
| `enable`         | `false`                                                   | Enable the charge limiter service.                                                      |
| `package`        | `pkgs.callPackage ../packages/hp-charge-limit-rs.nix { }` | The package to use.                                                                     |
| `stopThreshold`  | `80`                                                      | Stop charging at or above this battery percentage.                                      |
| `startThreshold` | `75`                                                      | Resume charging at or below this battery percentage. Must be below `stopThreshold`.     |
| `interval`       | `30`                                                      | Seconds between battery polls (minimum 5).                                              |
| `runMode`        | `"inhibit"`                                               | Mode used at `stopThreshold` while running: `"inhibit"`, `"hold"` or `"auto"`.          |
| `offMode`        | `"hold"`                                                  | Mode set at shutdown/reboot: `"hold"`, `"inhibit"`, `"auto"` or `"keep"`.               |
| `offMin`         | `40`                                                      | At or below this percentage, shutdown uses `auto` instead (unless `offMode = "keep"`).  |
| `stopMode`       | `"auto"`                                                  | Mode set when only the service is stopped: `"auto"`, `"inhibit"`, `"hold"` or `"keep"`. |
| `notify`         | `true`                                                    | Broadcast D-Bus signals and install the desktop notification autostart entry.           |

## Package

Build the package directly:

```bash
nix build .#hp-charge-limit-rs
```

To use the package from the overlay:

```nix
nixpkgs.overlays = [ inputs.nix-additional.overlays.hp-charge-limit-rs ];
# pkgs.hp-charge-limit-rs
```

# nix-additional

This repository contains Nix packages and NixOS modules.

## Packages and modules

| Name                                                 | Description                                                                                                  |
| ---------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| [`apple-cursor`](docs/apple-cursor.md)               | Nix package for the macOS cursor theme that works on GNOME 51.                                               |
| [`blur-my-shell`](docs/blur-my-shell.md)             | Nix package for the GNOME extension blur-my-shell, newer than the version in nixpkgs.                        |
| [`hp-charge-limit-rs`](docs/hp-charge-limit-rs.md)   | Nix package and NixOS module for the HP laptop battery charge limiter.                                       |
| [`lapras-client`](docs/lapras-client.md)             | Nix package and NixOS module for a custom old Steam client (for Houndstrike, a CS:GO/Steam revival project). |
| [`mactahoe-icon-theme`](docs/mactahoe-icon-theme.md) | Nix package for the MacTahoe icon theme.                                                                     |
| [`mssql-server`](docs/mssql-server.md)               | Nix package and NixOS module for Microsoft SQL Server 2025.                                                  |
| [`ryzenadj`](docs/ryzenadj.md)                       | NixOS module for RyzenAdj power limit profiles on AC power and battery.                                      |
| [`zyme`](docs/zyme.md)                               | Nix package and NixOS module for a custom old Steam client (for CS:OG, a CS:GO/Steam revival project).       |

## Flake outputs

- `packages.x86_64-linux.apple-cursor`
- `packages.x86_64-linux.blur-my-shell`
- `packages.x86_64-linux.hp-charge-limit-rs`
- `packages.x86_64-linux.lapras-client`
- `packages.x86_64-linux.mactahoe-icon-theme`
- `packages.x86_64-linux.mssql-server`
- `packages.x86_64-linux.zyme`
- `nixosModules.default`
- `nixosModules.hp-charge-limit-rs`
- `nixosModules.lapras-client`
- `nixosModules.mssql-server`
- `nixosModules.ryzenadj`
- `nixosModules.zyme`
- `overlays.apple-cursor`
- `overlays.blur-my-shell`
- `overlays.hp-charge-limit-rs`
- `overlays.lapras-client`
- `overlays.mactahoe-icon-theme`
- `overlays.mssql-server`
- `overlays.zyme`
